"""Gera crates/koq-core/swiftf0/weights.bin a partir do model.onnx do SwiftF0 0.3.0 (pip install swift-f0 onnx).

Uso: python scripts/swiftf0_weights.py CAMINHO/swift_f0/model.onnx

Só números f32 em sequência, na ordem em que crates/koq-core/src/swiftf0.rs lê: pesos e desvios de cada
convolução e, para cada um dos três espectros, os 128 filtros (primeira raia, quantas raias, valores).
"""

import sys
from pathlib import Path

import numpy as np
import onnx
from onnx import numpy_helper

BINS = 128
OUT = Path(__file__).parent.parent / "crates/koq-core/swiftf0/weights.bin"

graph = onnx.load(sys.argv[1]).graph
values = {i.name: numpy_helper.to_array(i) for i in graph.initializer}
for node in graph.node:
    if node.op_type == "Constant":
        values[node.output[0]] = numpy_helper.to_array(node.attribute[0].t)

parts = []
for node in graph.node:
    if node.op_type == "Conv":
        parts += [values[name].ravel() for name in node.input[1:]]
for node in graph.node:
    if node.op_type != "ScatterElements":
        continue
    at, value = (values[name].ravel() for name in node.input[1:])
    order = np.argsort(at)
    for filter in range(BINS):
        mine = [i for i in order if at[i] % BINS == filter and value[i] != 0]
        rows = at[mine] // BINS
        assert len(rows) and (np.diff(rows) == 1).all(), "filtro com buraco"
        parts += [np.array([rows[0], len(rows)]), value[mine]]

data = np.concatenate([p.astype("<f4") for p in parts])
OUT.write_bytes(data.tobytes())
print(f"{len(data)} números, {OUT.stat().st_size} bytes")
