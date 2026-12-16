"""Filtro Git "clean" per project.godot.

Beckett (MCP per l'editor di Godot) ha una licenza commerciale e NON deve finire nel repo pubblico.
Quando il plugin è attivo, l'editor scrive in project.godot l'autoload BeckettRuntime,
la sezione [beckett] e il plugin in [editor_plugins]. Questo filtro toglie quelle righe
dalla versione che Git salva, lasciando intatto il file su disco.

Lo installa tools/beckett_locale.py (legge stdin, scrive stdout).
"""
import re
import sys

PLUGIN = "res://addons/beckett/plugin.cfg"


def pulisci(testo: str) -> str:
    righe = testo.split("\n")
    sezioni: list[list[str]] = [[]]  # la prima "sezione" è l'intestazione senza [nome]
    for riga in righe:
        if re.match(r"^\[.+\]\s*$", riga):
            sezioni.append([riga])
        else:
            sezioni[-1].append(riga)

    risultato: list[str] = []
    for sezione in sezioni:
        if sezione and sezione[0].strip() == "[beckett]":
            continue
        tenute: list[str] = []
        for riga in sezione:
            if "BeckettRuntime" in riga or riga.startswith("beckett/"):
                continue
            if PLUGIN in riga:
                riga = (riga.replace('"%s", ' % PLUGIN, "")
                        .replace(', "%s"' % PLUGIN, "")
                        .replace('"%s"' % PLUGIN, ""))
                if re.match(r"^enabled=PackedStringArray\(\)\s*$", riga):
                    continue
            tenute.append(riga)
        intestazione = tenute and re.match(r"^\[.+\]\s*$", tenute[0])
        corpo = [r for r in tenute[1:] if r.strip()] if intestazione else tenute
        if intestazione and not corpo:
            continue  # sezione rimasta vuota
        risultato.extend(tenute)

    return re.sub(r"\n{3,}", "\n\n", "\n".join(risultato))


if __name__ == "__main__":
    sys.stdin.reconfigure(encoding="utf-8", newline="")
    sys.stdout.reconfigure(encoding="utf-8", newline="")
    sys.stdout.write(pulisci(sys.stdin.read()))
