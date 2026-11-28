# SongGeneration Studio AMD

[English](README.en.md)

Adaptació independent de SongGeneration Studio a AMD ROCm. La interfície permet escriure lletres per seccions, descriure l’estil i desar el resultat a la biblioteca. Aquesta versió selecciona LeVo Base New per defecte.

## Instal·lació

Cal un Linux amb la Radeon accessible des de **PyTorch 2.10.0 per a ROCm amb Python 3.12**, i `uv`, `git`, `patch`, `ffmpeg` i `ffprobe` al PATH. Reserva com a mínim 35 GB lliures per al runtime i els models. La prova va fer servir ROCm 7.13 amb l’AMD Radeon 8060S (gfx1151).

Des de l’arrel del repositori:

```bash
./install.sh /ruta/a/entorn-rocm/bin/python
./launch.sh
```

Si ja tens ComfyUI amb el runtime compatible a `~/ai/ComfyUI/.venv`, pots executar `./install.sh` sense arguments. L’instal·lador copia les biblioteques ROCm en un entorn separat a `runtime/app/.venv`, baixa revisions concretes dels dos projectes originals i verifica els fitxers del model. Per reprendre una instal·lació interrompuda, torna a executar la mateixa ordre.

Obre [SongGeneration Studio](http://127.0.0.1:7863/). El servidor web i el procés del model escolten només a l’equip local, als ports 7863 i 42103. Les cançons i l’historial són a `runtime/app/output/`. La interfície original carrega alguns recursos del navegador des d’Internet.

Per obrir el servidor i el navegador amb una sola ordre des de l’escriptori d’Ubuntu, executa `systemd-run --user --collect --quiet "$(pwd)/scripts/open-studio.sh"` des de la carpeta del repositori.

## Validació

A Ubuntu 26.04.1 amb una Radeon 8060S i ROCm 7.13, la instal·lació de desenvolupament va generar una cançó amb una estrofa i una tornada en anglès. El FLAC resultant tenia **23,8 segons, dos canals i 48 kHz**. La generació va trigar **88 segons** en aquella prova. La generació amb àudio de referència, la separació de pistes i altres GPU o models encara queden pendents de validar amb aquesta adaptació.

## Crèdits i llicències

Adaptació preparada per a Júlia Rosell Saldaña. La interfície ve de BazedFrog i Morpheus. El motor LeVo és de Tencent AI Lab. Les llicències i els enllaços de cada component figuren al [NOTICE](NOTICE). La llicència de Tencent limita l’ús del motor i dels pesos a finalitats acadèmiques, de recerca i educatives.
