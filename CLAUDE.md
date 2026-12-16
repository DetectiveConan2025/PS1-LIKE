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
- Il server MCP di Godot è disponibile: usalo per creare scene, avviare il gioco e leggere gli errori.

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

## Come lavorare

1. Una funzionalità alla volta. Prima di scrivere codice, descrivi in breve cosa farai.
2. Dopo ogni modifica, avvia il gioco tramite MCP e controlla che non ci siano errori.
3. Usa asset segnaposto (cubi, capsule, colori piatti) finché il gameplay di un'area non funziona.
4. Parametri di gameplay (velocità, danni, munizioni) in variabili `@export` o in `data/`,
   così Michael può regolarli senza toccare il codice.
5. Alla fine di ogni funzionalità: riassumi cosa hai fatto, cosa deve provare Michael, poi proponi il commit.
6. Non aggiungere plugin o librerie esterne senza chiedere.
7. Rispondi sempre in italiano.
