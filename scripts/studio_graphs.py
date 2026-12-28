"""Faz os grafos ONNX das redes do Studio, SEM os pesos: cada peso aponta para o lugar dele no arquivo original.

    PYTHON_COM_TORCH scripts/studio_graphs.py PASTA_DO_HUGGING_FACE crates/koq-hear/graphs

Assim o programa baixa do Hugging Face o arquivo que os autores publicaram, confere o SHA-256 e usa os pesos dali, sem
que ninguém precise hospedar uma cópia convertida. Também grava as listas de símbolos (vocabulários).

  wav2vec2  áudio [1, amostras] -> log-probabilidade [1, quadros, símbolos]; pytorch_model.bin (zip sem compressão)
  Whisper   encoder: mel [1, 128, 3000] -> chaves e valores da atenção cruzada de cada camada do decoder
            decoder: símbolos novos e o que já passou -> notas do próximo símbolo; model.safetensors (fp16)
"""
import base64
import glob
import gzip
import hashlib
import io
import json
import os
import struct
import sys
import zipfile

import numpy as np
import onnx
import torch
from onnx import TensorProto, helper, numpy_helper

SMALL = 1024                     # bytes: constantes menores ficam no próprio grafo
OPSET = 17


def spans_bin(path):
    """{nome: (início, tamanho em bytes, tipo, forma)} de um pytorch_model.bin."""
    state = torch.load(path, map_location="cpu", mmap=True, weights_only=True)
    raw, out, files = np.memmap(path, np.uint8, "r"), {}, {}
    with zipfile.ZipFile(path) as z:
        for i in z.infolist():
            assert i.compress_type == zipfile.ZIP_STORED
            n, extra = struct.unpack("<HH", raw[i.header_offset + 26:i.header_offset + 30].tobytes())
            start = i.header_offset + 30 + n + extra
            files[hashlib.sha256(raw[start:start + i.file_size]).digest()] = start, i.file_size
    for name, t in state.items():
        data = t.contiguous().numpy()
        start, size = files[hashlib.sha256(data).digest()]
        out[name] = (start, size, data.dtype, data.shape)
    return out


def spans_safe(path):
    kinds = {"F16": np.float16, "F32": np.float32}
    with open(path, "rb") as f:
        n = struct.unpack("<Q", f.read(8))[0]
        head = json.loads(f.read(n))
    return {k: (8 + n + v["data_offsets"][0], v["data_offsets"][1] - v["data_offsets"][0], kinds[v["dtype"]],
                tuple(v["shape"])) for k, v in head.items() if k != "__metadata__"}


def relink(model, path, spans):
    """Troca cada peso grande pelo lugar dele em `path`."""
    raw = np.memmap(path, np.uint8, "r")
    where = {}
    for name, (start, size, dtype, shape) in spans.items():
        digest = hashlib.sha256(raw[start:start + size]).digest()
        where.setdefault(digest, (start, size, dtype, shape))
    inside = 0
    for t in list(model.graph.initializer):
        a = numpy_helper.to_array(t)
        if a.nbytes < SMALL:
            continue
        got = where.get(hashlib.sha256(np.ascontiguousarray(a).tobytes()).digest())
        if got is None:
            inside += a.nbytes
            print(f"    {t.name} {a.shape} {a.dtype}: fica no grafo")
            continue
        start, size, dtype, _ = got
        assert a.dtype == dtype and a.nbytes == size
        new = TensorProto(name=t.name, data_type=t.data_type, dims=t.dims, data_location=TensorProto.EXTERNAL)
        for k, v in (("location", os.path.basename(path)), ("offset", start), ("length", size)):
            new.external_data.add(key=k, value=str(v))
        t.CopyFrom(new)
    print(f"  {os.path.basename(path)}: {inside} bytes de constantes no grafo")


def export(net, args, out, path, spans, **kw):
    buf = io.BytesIO()
    with torch.inference_mode():
        torch.onnx.export(net, args, buf, opset_version=OPSET, do_constant_folding=False, dynamo=False, **kw)
    model = onnx.load_from_string(buf.getvalue())
    relink(model, path, spans)
    del model.metadata_props[:]
    for n in model.graph.node:                      # nomes e caminhos daqui não interessam a ninguém
        n.doc_string = ""
    with gzip.GzipFile(out, "wb", 9, mtime=0) as f:
        f.write(model.SerializeToString())
    print(f"  {out}: {os.path.getsize(out)} bytes")


class Letters(torch.nn.Module):
    def __init__(self, net):
        super().__init__()
        self.net = net

    def forward(self, audio):
        return self.net(audio).logits.log_softmax(-1)


def wav2vec(folder, out, name):
    from transformers import Wav2Vec2ForCTC
    path = glob.glob(os.path.join(folder, "snapshots", "*", "pytorch_model.bin"))[0]
    net = Wav2Vec2ForCTC.from_pretrained(os.path.dirname(path), attn_implementation="eager").eval()
    export(Letters(net), (torch.zeros(1, 48400),), os.path.join(out, name + ".onnx.gz"), path, spans_bin(path),
           input_names=["audio"], output_names=["letters"],
           dynamic_axes={"audio": {1: "samples"}, "letters": {1: "frames"}})
    with open(os.path.join(os.path.dirname(path), "vocab.json"), encoding="utf-8") as f:
        vocab = json.load(f)
    with open(os.path.join(out, name + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(vocab, f, ensure_ascii=False)
        f.write("\n")


def heads(x, n):
    return x.view(1, -1, n, 64).transpose(1, 2)


class Encoder(torch.nn.Module):
    def __init__(self, net):
        super().__init__()
        self.enc, self.layers = net.model.encoder, net.model.decoder.layers

    def forward(self, mel):
        h = self.enc(mel).last_hidden_state
        out = []
        for l in self.layers:
            a = l.encoder_attn
            out += [heads(a.k_proj(h), a.num_heads), heads(a.v_proj(h), a.num_heads)]
        return tuple(out)


class Decoder(torch.nn.Module):
    """O decoder do Whisper com a memória do que já passou, camada por camada (as contas do transformers)."""

    def __init__(self, net):
        super().__init__()
        self.d = net.model.decoder

    @staticmethod
    def attend(a, q, k, v, mask=None):
        w = q @ k.transpose(2, 3) * a.head_dim ** -0.5
        if mask is not None:
            w = w + mask
        return a.out_proj((w.softmax(-1) @ v).transpose(1, 2).reshape(1, -1, a.embed_dim))

    def forward(self, ids, past, *kv):
        # past: índices do que já passou [0..n), só para dizer quantos são.
        d, n = self.d, len(self.d.layers)
        new = torch.arange(ids.shape[1], device=ids.device) + past.shape[0]
        x = d.embed_tokens(ids) + d.embed_positions.weight[new]
        seen = torch.arange(past.shape[0] + ids.shape[1], device=ids.device)
        mask = (seen[None, :] > new[:, None]).to(x.dtype) * -60000.0      # cabe em fp16
        out = []
        for i, l in enumerate(d.layers):
            ck, cv, pk, pv = kv[i], kv[n + i], kv[2 * n + i], kv[3 * n + i]
            a, h = l.self_attn, l.self_attn_layer_norm(x)
            k = torch.cat((pk, heads(a.k_proj(h), a.num_heads)), 2)
            v = torch.cat((pv, heads(a.v_proj(h), a.num_heads)), 2)
            x = x + self.attend(a, heads(a.q_proj(h), a.num_heads), k, v, mask)
            a = l.encoder_attn
            x = x + self.attend(a, heads(a.q_proj(l.encoder_attn_layer_norm(x)), a.num_heads), ck, cv)
            x = x + l.fc2(l.activation_fn(l.fc1(l.final_layer_norm(x))))
            out += [k, v]
        logits = d.layer_norm(x)[:, -1] @ d.embed_tokens.weight.T
        return (logits.float(), *out)


def whisper(folder, out):
    from transformers import WhisperForConditionalGeneration
    path = glob.glob(os.path.join(folder, "snapshots", "*", "model.safetensors"))[0]
    here = os.path.dirname(path)
    net = WhisperForConditionalGeneration.from_pretrained(here, dtype=torch.float16, attn_implementation="eager").eval()
    dev = "cuda" if torch.cuda.is_available() else "cpu"        # fp16 no processador leva vários minutos
    net = net.to(dev)
    spans, n = spans_safe(path), net.config.decoder_layers
    cross = [f"cross_{k}{i}" for i in range(n) for k in "kv"]
    export(Encoder(net), (torch.zeros(1, 128, 3000, dtype=torch.float16, device=dev),), os.path.join(out, "whisper-encoder.onnx.gz"),
           path, spans, input_names=["mel"], output_names=cross)
    h = net.config.decoder_attention_heads
    c = torch.zeros(1, h, 1500, 64, dtype=torch.float16, device=dev)
    p = torch.zeros(1, h, 2, 64, dtype=torch.float16, device=dev)
    ks = [f"{a}_{b}{i}" for a in ("cross", "past") for b in "kv" for i in range(n)]
    new = [f"new_{k}{i}" for i in range(n) for k in "kv"]
    export(Decoder(net), (torch.zeros(1, 3, dtype=torch.int64, device=dev), torch.zeros(2, dtype=torch.int64, device=dev),
                          *([c] * (2 * n)), *([p] * (2 * n))),
           os.path.join(out, "whisper-decoder.onnx.gz"), path, spans, input_names=["ids", "past", *ks],
           output_names=["logits", *new],
           dynamic_axes={"ids": {1: "new"}, "past": {0: "past"}, **{k: {2: "past"} for k in ks if k[0] == "p"},
                         **{k: {2: "all"} for k in new}})


def readable():
    """A letra que o vocabulário do GPT-2 usa no lugar de cada byte -> o byte."""
    same = [*range(33, 127), *range(161, 173), *range(174, 256)]
    rest = [b for b in range(256) if b not in same]
    return {chr(b): b for b in same} | {chr(256 + i): b for i, b in enumerate(rest)}


def whisper_symbols(folder, out):
    from transformers import GenerationConfig, WhisperConfig, WhisperTokenizer
    here = os.path.dirname(glob.glob(os.path.join(folder, "snapshots", "*", "model.safetensors"))[0])
    g, tok, back = GenerationConfig.from_pretrained(here), WhisperTokenizer.from_pretrained(here), readable()
    first = tok.convert_tokens_to_ids("<|endoftext|>")
    words = [bytes(back[c] for c in t) for t in tok.convert_ids_to_tokens(list(range(first)))]
    langs = sorted(g.lang_to_id.items(), key=lambda x: x[1])
    ids = tok.convert_tokens_to_ids
    info = dict(end=first, start=ids("<|startoftranscript|>"), transcribe=g.task_to_id["transcribe"],
                no_times=g.no_timestamps_token_id, max_first=g.max_initial_timestamp_index,
                first_lang=langs[0][1], langs=[k.strip("<|>") for k, _ in langs], suppress=g.suppress_tokens,
                suppress_first=g.begin_suppress_tokens, size=WhisperConfig.from_pretrained(here).vocab_size)
    assert [v for _, v in langs] == list(range(langs[0][1], langs[0][1] + len(langs)))
    with gzip.GzipFile(os.path.join(out, "whisper-symbols.gz"), "wb", 9, mtime=0) as f:
        f.write(json.dumps(info).encode() + b"\n" + b"\n".join(base64.b64encode(w) for w in words))
    print(info)


if __name__ == "__main__":
    hub, out = sys.argv[1:3]
    only = sys.argv[3:]
    os.makedirs(out, exist_ok=True)
    if not only or "en" in only:
        wav2vec(os.path.join(hub, "models--facebook--wav2vec2-large-960h-lv60-self"), out, "wav2vec2-en")
    if not only or "pt" in only:
        wav2vec(os.path.join(hub, "models--jonatasgrosman--wav2vec2-large-xlsr-53-portuguese"), out, "wav2vec2-pt")
    if not only or "whisper" in only:
        whisper(os.path.join(hub, "models--openai--whisper-large-v3-turbo"), out)
    if not only or "symbols" in only:
        whisper_symbols(os.path.join(hub, "models--openai--whisper-large-v3-turbo"), out)
