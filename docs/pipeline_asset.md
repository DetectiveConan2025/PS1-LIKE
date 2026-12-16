# Pipeline asset e strumenti

## Personaggi e oggetti 3D (stile PS1)

1. **Concept su Higgsfield**: prompt "Authentic PlayStation 1 (1997) low-poly 3D model render, like
   Resident Evil 1996…", vista frontale in A-pose su fondo grigio. I concept stanno in `docs/concept/`.
2. **Meshy (image to 3D)** da Higgsfield: `meshy_v7_image_to_3d`, `target_polycount` 1.200–1.500 per
   i personaggi, 400 per gli oggetti, `enable_rigging` per i personaggi (circa 44 crediti).
3. **Animazioni**: `3d_rigging` con `animation_action_id` (circa 8 crediti per clip). Tutti i rig Meshy
   hanno lo stesso scheletro a 24 ossa, quindi le clip si combinano.
4. **Riduzione texture**: `python3 tools/psxify_glb.py in.glb out.glb 256 64`
   (lato texture, numero di colori). Personaggi 256 px, oggetti 128 px.
5. **Libreria animazioni**: i GLB con una clip ciascuno vanno in `assets/models/characters/_anim_src/`,
   poi `godot --headless --script res://tools/build_anim_libraries.gd` crea
   `elena_animazioni.res` e `fedele_animazioni.res`.

| Asset | Triangoli | Texture | Animazioni |
| --- | --- | --- | --- |
| Elena | 1.490 | 256 px, 64 colori | idle, camminata, corsa |
| Fedele | 1.196 | 256 px, 64 colori | idle, camminata barcollante, attacco, morte |
| Registratore | 394 | 128 px, 32 colori | – |

## Texture degli ambienti

Generate su Higgsfield come texture ripetibili, poi ridotte a 64–128 px con 48 colori
(`assets/textures/env/`). Lo shader `psx_lit` le applica in triplanare sulle stanze a blocchi.

## Suoni

ElevenLabs (sound effects v3). L'autoload `Sfx` cerca `assets/audio/sfx/<nome>.mp3|ogg|wav`:
`ambiente_nave` (loop), `sparo`, `click_vuoto`, `porta_apre`, `porta_chiusa`, `colpo_carne`,
`colpo_subito`, `fedele_attacco`, `oggetto_preso`.

## Scene

`godot --headless --script res://tools/build_scenes.gd` rigenera materiali, Elena, Fedele, corridoio e
cabina. **Sovrascrive le scene**: quando Michael inizia a modificarle nell'editor, non va più lanciato.

## Screenshot e prove da riga di comando

```
godot res://scenes/rooms/p4_corridoio_cabine.tscn -- --shot=foto.png --cam=CamCentro --frames=40
```

Opzioni: `--pos=x,y,z`, `--yaw=gradi`, `--aim` (laser), `--door=Percorso/Porta` (prova il cambio stanza).

## Comandi di gioco (provvisori)

| Azione | Tastiera e mouse | Pad |
| --- | --- | --- |
| Muoversi | WASD / frecce | stick sinistro |
| Correre | Shift | B |
| Mirare | tasto destro (mouse per puntare) | grilletto sinistro (stick destro) |
| Sparare | tasto sinistro | grilletto destro |
| Interagire | E / Invio | A |
| Giro rapido | Q | Y |
| Effetto PSX on/off | F2 | – |
