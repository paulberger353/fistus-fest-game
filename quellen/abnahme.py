"""Prüft die Abnahmeliste, siehe Pflichtenheft, Kapitel 24.
Aufruf: python3 quellen/abnahme.py          Lastenheft, Pflichtenheft und Plan passen zusammen?
        python3 quellen/abnahme.py NUMMER   Anforderungen eines Meilensteins, Code 1 bei fehlendem Test"""
import glob, os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
lesen = lambda p: open(p, encoding='utf-8').read()
gewollt = re.findall(r'^\| (L-[A-Z]+-\d\d) \|', lesen('docs/LASTENHEFT.md'), re.M)
liste = re.findall(r'^\| (L-[A-Z]+-\d\d) \| (.+) \| ([TBS, ]+) \| (\d+) \|$', lesen('docs/PFLICHTENHEFT.md'), re.M)


def plan():
    """Liest die IDs je Meilenstein aus der Tabelle in PLAN.md, etwa „ZONE 1–6, 9–11"."""
    for nummer, ids in re.findall(r'^\| (\d+) \| [^|]+ \| ([^|]+) \| [^|]+ \|$', lesen('docs/PLAN.md'), re.M):
        for gruppe, zahlen in re.findall(r'([A-Z]{3,}) ([\d–, ]+)', ids):
            for von, bis in re.findall(r'(\d+)(?:–(\d+))?', zahlen):
                for n in range(int(von), int(bis or von) + 1):
                    yield 'L-%s-%02d' % (gruppe, n), int(nummer)


if len(sys.argv) > 1:
    tests, fehlt = ''.join(lesen(p) for p in glob.glob('tests/*.gd')), 0
    for id_, kriterium, wege, nummer in liste:
        if nummer == sys.argv[1]:
            da = 'T' not in wege or id_ in tests
            fehlt += not da
            print('%s %-14s %-7s %s' % ('  ' if da else '!!', id_, wege, kriterium))
    print('%d ohne Test' % fehlt)
    sys.exit(1 if fehlt else 0)
soll, ist = {(i, int(n)) for i, _, _, n in liste}, set(plan())
probleme = [('ohne Abnahme', set(gewollt) - {i for i, *_ in liste}), ('unbekannt', {i for i, *_ in liste} - set(gewollt)),
            ('nicht im Plan', soll - ist), ('falsch im Plan', ist - soll)]
for text, menge in probleme:
    if menge:
        print(text + ':', sorted(menge))
print('%d Anforderungen, %d mit Abnahme, %d im Plan' % (len(gewollt), len(liste), len(ist)))
sys.exit(1 if any(m for _, m in probleme) or len(liste) != len(gewollt) else 0)
