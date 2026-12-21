# Piano das escalas de treino

Gravações do **Salamander Grand Piano V3**, de **Alexander Holm** (Yamaha C5, 48 kHz, dois AKG C414),
licença [Creative Commons Attribution 3.0](https://creativecommons.org/licenses/by/3.0/) (texto em `LICENSE.md`).
Fonte: https://archive.org/details/SalamanderGrandPianoV3, na versão FLAC de
https://github.com/sfzinstruments/SalamanderGrandPiano.

Alterações feitas aqui por `examples/piano_samples.rs`: só a camada de intensidade 10 de 16 e as notas de C1 a C8
(de 3 em 3 semitons); os dois microfones somados em mono; começo no ataque; cortadas em 5 s com 0,3 s de saída suave;
16 bits a 48 kHz. A afinação medida de cada nota está em `src/piano_table.rs`; o programa a corrige ao tocar.
