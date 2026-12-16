"""Installa Beckett (MCP per l'editor di Godot) SOLO in locale, senza che finisca su Git.

Uso (dalla cartella del progetto, Windows o Linux):
    python tools/beckett_locale.py percorso/beckett-godot-mcp-addon.zip

Cosa fa:
1. estrae addons/beckett/ dallo zip nel progetto;
2. aggiunge addons/beckett/, .beckett/, .mcp.json, .cursor/ a .git/info/exclude (esclusione locale);
3. registra il filtro Git che toglie le righe di Beckett da project.godot prima di ogni commit;
4. abilita il plugin in project.godot.

Poi apri l'editor: Beckett avvia il server su http://127.0.0.1:8770/mcp e scrive .mcp.json.
"""
import pathlib
import subprocess
import sys
import zipfile

ESCLUSIONI = ["addons/beckett/", ".beckett/", ".mcp.json", ".cursor/"]
PLUGIN_RIGA = 'enabled=PackedStringArray("res://addons/beckett/plugin.cfg")'


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    progetto = pathlib.Path(__file__).resolve().parent.parent
    zip_path = pathlib.Path(sys.argv[1])

    with zipfile.ZipFile(zip_path) as z:
        nomi = [n for n in z.namelist() if "addons/beckett/" in n]
        if not nomi:
            sys.exit("Lo zip non contiene addons/beckett/")
        radice = nomi[0][: nomi[0].index("addons/beckett/")]
        for nome in nomi:
            rel = nome[len(radice):]
            if ".." in pathlib.PurePosixPath(rel).parts:
                continue
            dest = progetto / rel
            if nome.endswith("/"):
                dest.mkdir(parents=True, exist_ok=True)
            else:
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_bytes(z.read(nome))
    print("addons/beckett/ estratto")

    info = progetto / ".git" / "info"
    info.mkdir(parents=True, exist_ok=True)
    exclude = info / "exclude"
    attuale = exclude.read_text(encoding="utf-8") if exclude.exists() else ""
    nuove = [e for e in ESCLUSIONI if e not in attuale.splitlines()]
    if nuove:
        with exclude.open("a", encoding="utf-8") as f:
            f.write("\n# Beckett: licenza commerciale, solo locale\n" + "\n".join(nuove) + "\n")
    attributes = info / "attributes"
    regola = "project.godot filter=nobeckett"
    if regola not in (attributes.read_text(encoding="utf-8") if attributes.exists() else ""):
        with attributes.open("a", encoding="utf-8") as f:
            f.write(regola + "\n")
    python = "python" if sys.platform.startswith("win") else "python3"
    subprocess.run(["git", "config", "filter.nobeckett.clean",
                    python + " tools/git_filter_nobeckett.py"], cwd=progetto, check=True)
    subprocess.run(["git", "config", "filter.nobeckett.smudge", "cat"], cwd=progetto, check=True)
    # obbligatorio: se il filtro non parte (es. Python mancante) Git blocca il commit
    # invece di salvare project.godot con le righe di Beckett
    subprocess.run(["git", "config", "filter.nobeckett.required", "true"], cwd=progetto, check=True)
    print("esclusioni e filtro Git configurati")

    pg = progetto / "project.godot"
    testo = pg.read_text(encoding="utf-8")
    if "res://addons/beckett/plugin.cfg" not in testo:
        if "[editor_plugins]" in testo:
            print("ATTENZIONE: [editor_plugins] esiste già, abilita Beckett da Project Settings > Plugins")
        else:
            pg.write_text(testo.rstrip("\n") + "\n\n[editor_plugins]\n\n" + PLUGIN_RIGA + "\n", encoding="utf-8", newline="\n")
            print("plugin abilitato in project.godot")
    print("Fatto. Apri il progetto nell'editor di Godot per avviare il server Beckett.")


if __name__ == "__main__":
    main()
