# Game Design Document – Santa Brigida (titolo provvisorio)

Versione del 16/12/2026. Fonte principale: il Game Design Document su Claude (claude.ai) curato da Michael.
Se questo file e il documento online divergono, vale il documento online: chiedi a Michael.

## 1. Visione e pilastri

Survival horror in stile PS1 rimasterizzato ambientato nel 1996 su un traghetto alla deriva nell'Adriatico,
preso in ostaggio da una setta. Una civile intrappolata deve sopravvivere, svelare il rituale e fuggire
prima che la nave affondi. Durata obiettivo: 3–4 ore alla prima partita. Obiettivo finale: pubblicazione su Steam.

Pilastri di design:

1. **La nave è il personaggio principale.** Uno spazio unico, interconnesso e chiuso, come la villa di RE1:
   ogni ponte si apre un po' alla volta, con scorciatoie che ripagano l'esplorazione.
2. **La nave affonda.** L'acqua sale tra un atto e l'altro e lo scafo si inclina: aree già visitate cambiano,
   alcune si chiudono, altre si aprono. È il tratto distintivo del gioco.
3. **Scarsità e scelta.** Munizioni e cure contate, inventario limitato: il giocatore decide sempre se
   combattere, aggirare o fuggire.
4. **Una civile, non un soldato.** La protagonista è vulnerabile: combatte con quello che trova a bordo
   e vince soprattutto con l'ingegno.
5. **Orrore umano prima che mostruoso.** La setta è il cuore della minaccia. Le creature arrivano dopo,
   come conseguenza del culto.

Riferimenti: Resident Evil (1996) e REmake (2002), Resident Evil 2 (1998), Silent Hill (1999), Siren (2003),
Signalis (2022), Tormented Souls (2021).

## 2. Storia

Ottobre 1996: il traghetto notturno **M/N Santa Brigida**, in rotta da Brindisi a Patrasso, si ferma in mezzo
all'Adriatico. A bordo, i "pellegrini" della setta **Confraternita del Fondale** prendono il controllo della nave
per celebrare un rito preparato per anni.

- **Protagonista:** Elena Ferri, 31 anni, fotoreporter freelance. Indaga sulla scomparsa di alcune persone entrate
  nella Confraternita e si è imbarcata seguendo una pista. Non sa sparare, ma sa osservare: la macchina fotografica
  è uno strumento di gioco.
- **La setta:** crede che sotto l'Adriatico dorma la "Madre" e che chi beve l'**Acqua Nera** (sostanza estratta
  dai fondali) le appartenga. Leader: **il Pastore** (Augusto Rinaldi). Resta ambiguo se la Madre esista o se
  l'Acqua Nera sia solo una tossina che trasforma corpo e mente.

Personaggi di supporto:

| Personaggio | Ruolo |
| --- | --- |
| Tommaso Vitale, marinaio | Alleato via radio di bordo; conosce la nave, guida il giocatore |
| Dott.ssa Sara Conti, medico di bordo | Sopravvissuta nascosta in infermeria; informazioni sull'Acqua Nera |
| Capitano Nikos Kastrinos | Prigioniero della setta; la sua salvezza decide uno dei finali |
| Il Pastore | Antagonista principale, voce agli altoparlanti di bordo |
| Il Cappellano | Il fedele più devoto, trasformato in persecutore |

Struttura in tre atti:

1. **Atto 1 – La notte si ferma (~1 ora).** Elena si sveglia in cabina, nave immobile, passeggeri spariti.
   Esplora i ponti passeggeri, contatta Tommaso via radio, scopre il rito. Primo incontro con il Cappellano.
2. **Atto 2 – Acqua Nera (~1,5 ore).** La setta apre le falle, la nave si inclina. Ponti di servizio e garage auto,
   incontro con la dottoressa, scoperta degli effetti dell'Acqua Nera.
3. **Atto 3 – La Madre (~1 ora).** Ponti inferiori allagati, sala macchine e stiva trasformata in cappella.
   Scontro con il Pastore e scelta della fuga.

Finali: migliore (salva capitano e Tommaso, fuga in scialuppa con segnale di soccorso), intermedio
(fugge con un solo alleato), peggiore (fugge da sola; ultima inquadratura che suggerisce che la Madre esiste).

## 3. Location: la nave

Cruise-ferry di circa 200 metri su sette ponti. Ogni ponte è diviso in tre zone (prua, centro nave, poppa),
per 21 zone di base con più stanze ciascuna. Nell'Atto 1 Elena sale verso il ponte di comando; negli Atti 2 e 3
scende verso la stiva, mentre l'acqua invade i ponti inferiori (allagati a partire dall'Atto 2: ponti 1 e 2).

| Ponte | Nome | Aree principali | Atto |
| --- | --- | --- | --- |
| 7 | Comando | Plancia, sala radio, cabina del capitano | 1 |
| 6 | Prima classe | Suite, cabine di lusso, alloggio del Pastore | 1 |
| 5 | Passeggeri | Salone, ristorante, bar, sala giochi | 1 |
| 4 | Cabine | Cabina di Elena (inizio), cabine economiche, infermeria | 1–2 |
| 3 | Servizio | Cucine, lavanderia, alloggi dell'equipaggio | 2 |
| 2 | Garage | Garage auto, montacarichi, boss del Nostromo | 2 |
| 1 | Macchine | Sala macchine, stiva-cappella (finale) | 3 |

Progressione a chiavi:

1. Atto 1: chiave della prima classe (salone) apre il ponte 6; chiave della bussola (cabina del capitano)
   apre la sala radio.
2. Atto 1–2: tessera dell'equipaggio (infermeria) apre i ponti di servizio.
3. Atto 2: manovella del montacarichi per il garage; chiave dell'àncora per la sala macchine.
4. Atto 3: quattro sigilli della setta, nei ponti allagati, aprono la cappella nella stiva.

Stanze sicure: deposito bagagli (ponte 5), dispensa (ponte 3), officina (ponte 1). Ognuna con registratore
e cassa del nostromo.

La mappa dettagliata ponte per ponte è in lavorazione; quando sarà pronta verrà aggiunta in `docs/`.

## 4. Gameplay

Ciclo di base: esplorare, trovare una chiave o un oggetto, aprire una nuova area, gestire le risorse,
tornare alla stanza sicura.

Camera e controlli:

- Telecamere fisse per stanza o zona, che cambiano quando il giocatore entra in un'area trigger.
- Controlli moderni: movimento relativo alla telecamera. Al cambio di inquadratura la direzione resta bloccata
  finché il giocatore non rilascia lo stick.
- Shooting moderno a camera fissa: la camera non si sposta mai, mira libera con stick destro o mouse e mirino laser.
  Colpi localizzati: alle gambe rallentano, alla testa sono critici. Aggancio morbido opzionale per il pad.
  Giro rapido di 180°.
- Transizione tra stanze con animazione della porta (porte stagne, oblò, scale da nave), che nasconde il caricamento.

Armi:

| Arma | Dove si trova | Ruolo |
| --- | --- | --- |
| Coltello da sub | Atto 1, cabina | Difesa di emergenza |
| Revolver del capitano | Atto 1, ponte di comando | Arma base, munizioni rare |
| Pistola lanciarazzi | Atto 1, scialuppe | Brucia i corpi degli Affogati, illumina |
| Fucile a pompa della sicurezza | Atto 2 | Controllo folla |
| Fucile subacqueo | Atto 2, negozio sub | Danno alto, ricarica lenta, arpione recuperabile |

- Oggetti difensivi (come i pugnali di REmake): estintori e razzi a mano che liberano Elena da una presa.
- Macchina fotografica: fotografare simboli e documenti li salva nel diario e sblocca indizi. Il flash stordisce
  per un istante i nemici sensibili alla luce; rullini limitati.
- Inventario 8 slot, espandibile a 12. Baule condiviso (cassa del nostromo) nelle stanze sicure.
- Salvataggio al registratore a cassette consumando una cassetta; modalità facile con salvataggi illimitati.
- Cure: bende, disinfettante, kit medici, combinabili.

Puzzle: campana di bordo (rintocchi dei turni di guardia), carta nautica (cassaforte del capitano),
pompe di zavorra (allagare compartimenti per aprire/chiudere aree), simboli della setta (preghiera dalle foto),
garage auto (spostare veicoli con il montacarichi).

## 5. Nemici

| Nemico | Atto | Comportamento | Come si affronta |
| --- | --- | --- | --- |
| Fedele | 1–3 | Umano con tunica, mischia con attrezzi di bordo, a volte in coppia | Stordibile con il flash; 3–4 colpi di revolver |
| Affogato | 1–3 | Fedele trasformato, lento, afferra e morde | Se non viene bruciato si rialza più veloce |
| Strisciante | 2–3 | Si muove nei condotti e sotto l'acqua bassa | Si sente prima di vederlo; meglio evitarlo |
| Corista | 2–3 | Canta: potenzia o risveglia gli Affogati vicini | Priorità assoluta |
| Groviglio | 3 | Escrescenza fissa nella stiva, attacca chi passa | Si brucia o si aggira |
| Il Cappellano | 1–3 | Persecutore: segue il giocatore tra le stanze | Non si uccide fino al finale |
| Il Nostromo trasformato | Fine Atto 2 | Boss nel garage auto | Montacarichi e fucile subacqueo |
| Il Pastore / la Madre | Finale | Boss in due fasi nella stiva-cappella | Fase umana con i fedeli, poi trasformato con l'acqua che sale |

## 6. Style bible

"PS1 rimasterizzato": limiti dell'epoca come scelta estetica, ma modelli e texture più curati dell'originale.

- Rendering interno 640x480 (4:3) scalato senza filtro; opzione 320x240.
- Shader PSX: leggero vertex snapping, dithering, nebbia. Texture warping affine opzionale e attenuato.
- Filtro texture nearest, niente anti-aliasing.

| Tipo di asset | Triangoli | Texture |
| --- | --- | --- |
| Protagonista | 2.500–4.000 | 256x256, al massimo 2 |
| Nemici e personaggi | 1.500–3.000 | 256x256 |
| Oggetti raccoglibili | 200–800 | 64x64 o 128x128 |
| Arredi | 50–1.500 | 128x128 |
| Stanza intera | 10.000–30.000 | atlas 512x512 |

- Palette: ruggine, verde mare, bianco sporco; neon giallo nei corridoi di servizio; rosso cupo solo per la setta.
- Luci soprattutto precalcolate, poche dinamiche. La nave inclinata si mostra con camera ruotata di qualche grado
  e oggetti che scivolano.
- Audio: scricchiolii dello scafo, acqua, synth anni '90 nelle stanze sicure, percussioni per il persecutore,
  voci con filtro lo-fi, il Pastore agli altoparlanti.
- UI: inventario a griglia con modelli 3D ruotabili; font d'epoca per i documenti, macchina da scrivere per il diario.

## 7. Pipeline tecnica

| Area | Strumento |
| --- | --- |
| Motore | Godot 4.7 (GDScript) |
| Sviluppo | Claude Code + MCP per Godot |
| Versionamento | Git + GitHub (repo privato PS1-LIKE) |
| Modelli 3D | Meshy o Tripo (modalità low poly), piano commerciale |
| Ritocco 3D e stanze | Blender + Blender MCP |
| Animazioni | Mixamo + auto-rig di Meshy/Tripo |
| Concept e texture | Higgsfield |
| Voci ed effetti | ElevenLabs |

## 8. Milestone e roadmap

Obiettivo: gioco completo a fine luglio 2027, con circa 15 ore di lavoro a settimana. Stima prudente senza tagli:
agosto–settembre 2027.

| Milestone | Periodo | Cosa deve funzionare |
| --- | --- | --- |
| M0 Setup | 17–23 dic 2026 | Godot, Claude Code, MCP, Git; CLAUDE.md |
| M1 Prototipo | 24 dic – 17 gen | Corridoio e due cabine con segnaposto, telecamere fisse, porta con transizione, un oggetto, un Fedele |
| M2 Vertical slice | 18 gen – 7 mar | Ponte 4 e parte del 5 con grafica definitiva, 20–30 min, inventario, salvataggio, un puzzle, due nemici, audio, primi documenti |
| M3 Atto 1 completo | 8 mar – 18 apr | Ponti 4–7, primo incontro con il Cappellano |
| Pagina Steam Coming soon | 3 mag | Pagina pubblica per raccogliere wishlist |
| M4 Atto 2 | 19 apr – 30 mag | Allagamento e inclinazione, ponti 2–3, boss del Nostromo |
| M5 Atto 3 e finali | 31 mag – 27 giu | Ponte 1, boss finale, tre finali |
| M6 Rifinitura e beta | 28 giu – 31 lug | Bilanciamento, test, bug, trailer, uscita su Steam |

Pubblicazione su Steam: quota 100 dollari; 30 giorni tra pagamento e uscita; pagina Coming soon pubblica almeno
2 settimane prima; dichiarazione dei contenuti generati con AI obbligatoria.

## 9. Domande aperte

- Titolo definitivo e nome della nave.
- Rotta reale (Adriatico) o mare inventato.
- Aspetto e passato di Elena.
- La Madre esiste davvero o resta ambigua?
- Lingue: italiano, inglese.
- Pagina Steam: prezzo, data, tag, capsule art.
- Livelli di difficoltà e opzione tank controls classici.
