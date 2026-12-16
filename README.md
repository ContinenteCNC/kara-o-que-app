# Kara-o-que?

Karaokê compatível com as músicas do UltraStar Deluxe (`.txt` + áudio) que desenha a afinação de quem
canta como **curva contínua**. É a versão nova, com núcleo em Rust e interface em Flutter, do
[Karaokê em Python](https://github.com/ContinenteCNC/Kara-oque), que continua sendo o programa de uso.

**Estado: motor de áudio em prova.** O programa abre e mostra a versão do núcleo; ainda não canta.
O motor de áudio já roda pela linha de comando: `cargo run --release -p koq-cli`.

## Compilar no Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

O script instala Rust, Flutter, Visual Studio Build Tools e o gerador da ponte. O Build Tools pede
administrador e usa alguns GB no disco do sistema, mesmo com `-Root` em outro disco.

Num terminal novo:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

O executável sai em `app\build\windows\x64\runner\Release` com `flutter build windows`.

Nenhuma música acompanha o projeto. Licença: [MIT](LICENSE).
