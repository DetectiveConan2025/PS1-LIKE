# Santa Brigida (titolo provvisorio) – Istruzioni per Claude Code

Survival horror in stile PS1 rimasterizzato, ispirato ai primi Resident Evil.
Ottobre 1996: il traghetto notturno M/N Santa Brigida si ferma in mezzo all'Adriatico,
una setta (la Confraternita del Fondale) ne prende il controllo. La protagonista,
Elena Ferri, fotoreporter, deve sopravvivere, svelare il rituale e fuggire mentre la nave affonda.

Obiettivo: gioco completo di 3–4 ore, pubblicato su Steam (Windows).
Il documento di design completo è in `docs/GDD.md`: leggilo prima di iniziare una nuova milestone.
Questo file ne riassume le regole operative. I concept visivi sono in `docs/concept/`.

## Ruoli

- Michael è il game designer e direttore: decide, prova il gioco, approva.
- Claude scrive codice, crea scene, avvia il gioco e controlla gli errori.
- In caso di dubbio su una scelta di design, chiedi a Michael invece di inventare.

## Stack tecnico

- Motore: Godot 4, linguaggio GDScript con tipi espliciti (`var hp: int = 100`).
- Renderer: Forward+. Risoluzione interna 640x480 (4:3), scalata senza filtro.
- Versionamento: Git. Un commit per ogni funzionalità che funziona, con messaggio in italiano.
- MCP di Godot: Beckett (plugin dell'editor, `http://127.0.0.1:8770/mcp`), installato solo in locale.
  Se c'è, usalo per avviare il gioco, fare screenshot e leggere gli errori; se manca, usa
  `scripts/autoload/debug_tools.gd` (vedi `docs/pipeline_asset.md`). Dettagli in "Skill e strumenti".

## Struttura delle cartelle

- `scenes/rooms/` una scena per stanza (es. `p4_corridoio_cabine.tscn`)
- `scenes/actors/` giocatore, nemici, NPC
- `scenes/ui/` inventario, menu, schermate
- `scripts/` logica di gioco (autoload in `scripts/autoload/`)
- `assets/models/`, `assets/textures/`, `assets/audio/`, `assets/shaders/`
- `data/` oggetti, documenti, dialoghi in file di testo o JSON, modificabili da Michael

Nomi di file e cartelle: minuscolo, parole separate da trattino basso.
Nomi delle stanze: prefisso del ponte (`p1_` ... `p7_`).

## Regole di gameplay (non cambiarle senza chiedere)

- Telecamere fisse: ogni stanza ha una o più Camera3D fisse, attivate da Area3D trigger.
- Controlli moderni: movimento relativo alla telecamera attiva. Al cambio di camera la direzione
  di input resta bloccata finché il giocatore non rilascia lo stick o i tasti.
- Shooting: la camera non si muove mai durante la mira. Mira libera con stick destro o mouse,
  mirino laser visibile, danni localizzati (gambe = rallenta, testa = critico).
  Aggancio morbido opzionale per il pad.
- Giro rapido di 180 gradi.
- Cambio stanza con animazione della porta, che nasconde anche il caricamento.
- Inventario a 8 slot (espandibile a 12), baule condiviso nelle stanze sicure.
- Salvataggio al registratore a cassette, consumando una cassetta.
- Nemici base: Fedele (umano, mischia), Affogato (si rialza se il corpo non viene bruciato).

## Style bible (budget per gli asset)

| Tipo | Triangoli | Texture |
| --- | --- | --- |
| Protagonista | 2.500–4.000 | 256x256 |
| Nemici e personaggi | 1.500–3.000 | 256x256 |
| Oggetti raccoglibili | 200–800 | 64x64 o 128x128 |
| Arredi | 50–1.500 | 128x128 |
| Stanza intera | 10.000–30.000 | atlas 512x512 |

- Filtro texture: nearest. Niente anti-aliasing.
- Shader PSX: leggero vertex snapping, dithering, nebbia in profondità.
- Luci soprattutto precalcolate, poche luci dinamiche (allarmi, lampeggianti).
- Palette: ruggine, verde mare, bianco sporco; neon giallo nei corridoi di servizio;
  rosso cupo solo per la setta.

## Skill e strumenti

Per ogni compito di sviluppo del gioco, carica prima la skill `router` e segui la skill che indica.
Le skill sono in `.claude/skills/` (selezione di 28 da awesome-gamedev-agent-skills, Apache 2.0).
Sono riferimento tecnico: **questo file e `docs/GDD.md` vincono sempre** sulle skill
(regole di gameplay, style bible, flusso "una funzionalità alla volta", approvazione di Michael).
Le guide di Beckett si leggono con il suo strumento `load_skill`, quando l'editor è aperto.

| Compito | Skill in `.claude/skills/` | Guide Beckett |
| --- | --- | --- |
| Codice GDScript, scene, autoload, segnali | `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-resources` | `gdscript`, `signals`, `scene-management` |
| Telecamere fisse, controlli, mira | `camera-systems`, `input-systems`, `game-feel` | `viewport-camera`, `input`, `input-devices`, `raycast` |
| Fedele, Affogato, inseguimento | `game-ai`, `godot-physics` | `navigation`, `physics3d` |
| Look PS1, luci, nebbia, shader | `godot-shaders`, `shader-programming`, `game-visuals`, `godot-3d-essentials` | `pixel-art-3d`, `renderer-tuning`, `shaders`, `water-3d`, `particles3d` |
| Modelli e animazioni | `godot-animation` | `import-3d`, `skeleton3d`, `animationtree`, `tween` |
| Audio | `audio-design`, `godot-audio` | `audio` |
| Inventario, HUD, menu | `game-ui-ux`, `godot-ui-control` | `ui`, `theme`, `settings-menu` |
| Salvataggio a cassette | `save-systems` | `save-load` |
| Mappa, porte, chiavi, ritmo | `level-design` | |
| Documenti e dialoghi in `data/` | `dialogue-systems` | `localization` |
| Asset generati con IA | `create-game-assets` (anche dichiarazione IA per Steam) | |
| Caricamenti e prestazioni | `performance-optimization` | `threading-async-resource-loading`, `occlusion-visibility-performance`, `profiling` |
| Test e verifica | `godot-gdscript-headless-testing` | `playtest`, `qa-report` |
| Build e pubblicazione | `godot-export`, `steam-publish` | `export-presets` |
| Aggiornare il GDD | `game-docs` (modifiche piccole, nel formato esistente) | |

Non usare procedure che costruiscono o modificano il gioco in autonomia
(`game-loop`, `game-oneshot`, `scene-3d-oneshot`): qui si lavora una funzionalità alla volta.

**Beckett** (licenza commerciale): non va **mai** committato, il repo è pubblico.
Si installa in locale con `python tools/beckett_locale.py <zip>`. Lo script esclude da Git
`addons/beckett/`, `.beckett/` e `.mcp.json`, e registra un filtro che toglie le righe di Beckett
da `project.godot` prima dei commit. Prima di ogni commit controlla che nessun file di Beckett sia in stage.
Quando l'editor grafico è aperto, non deve convertire le texture in VRAM: il default del progetto
`detect_3d/compress_to=0` lo impedisce. Se compaiono `.import` con `compress/mode=2`, ripristinali.

**Connettori**: Higgsfield (concept, texture, modelli 3D, rigging e animazioni),
ElevenLabs (effetti sonori), GitHub (milestone e issue). Pipeline in `docs/pipeline_asset.md`.

## Come lavorare

1. Una funzionalità alla volta. Prima di scrivere codice, descrivi in breve cosa farai.
2. Dopo ogni modifica, avvia il gioco tramite MCP e controlla che non ci siano errori.
3. Usa asset segnaposto (cubi, capsule, colori piatti) finché il gameplay di un'area non funziona.
4. Parametri di gameplay (velocità, danni, munizioni) in variabili `@export` o in `data/`,
   così Michael può regolarli senza toccare il codice.
5. Alla fine di ogni funzionalità: riassumi cosa hai fatto, cosa deve provare Michael, poi proponi il commit.
6. Non aggiungere plugin o librerie esterne senza chiedere.
7. Rispondi sempre in italiano.
