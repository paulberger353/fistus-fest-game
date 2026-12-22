"""Kopiert die Geräusche von Kenney unter ihren Namen im Spiel und trägt sie in docs/ASSETS.md ein (Pflichtenheft, Kapitel 20 und 23).
Aufruf: python3 quellen/kenney.py build/extern/kenney ton"""
import glob, os, re, shutil, sys

# Name im Spiel, Zahl der Fassungen, Namen bei Kenney
LISTE = [
    ('schlag_leicht', 4, 'impactPunch_medium'), ('schlag_schwer', 3, 'impactPunch_heavy'), ('kopfnuss', 1, 'impactPunch_heavy'),
    ('tritt', 3, 'impactSoft_medium'), ('koerper_faellt', 3, 'impactSoft_heavy'), ('glas_splittert', 4, 'impactGlass_heavy'),
    ('flasche_abgestellt', 2, 'impactGlass_light'), ('flasche_faellt', 2, 'impactGlass_light'),
    ('dose_faellt', 2, 'impactTin_medium'), ('dose_zerknuellt', 1, 'impactTin_medium'), ('muelleimer_kippt', 2, 'impactTin_medium'),
    ('metall_kippt', 2, 'impactMetal_medium'), ('container_deckel', 1, 'impactMetal_heavy'), ('container_aufprall', 1, 'impactMetal_heavy'),
    ('staender', 2, 'impactMetal_light'), ('kabeltrommel_aufprall', 2, 'impactPlate_heavy'), ('box_tritt', 2, 'impactPlate_medium'),
    ('klemmbrett', 2, 'impactPlate_light'), ('handy_faellt', 1, 'impactPlate_light'), ('tisch_kippt', 2, 'impactWood_heavy'),
    ('holztor_bricht', 2, 'impactWood_heavy'), ('kisten_rutschen', 2, 'impactPlank_medium'), ('kiste_klappt', 1, 'impactPlank_medium'),
    ('schlagstock', 2, 'impactWood_light'), ('schritt_asphalt', 4, 'footstep_concrete'), ('schritt_beton', 4, 'footstep_concrete'),
    ('schritt_teppich', 4, 'footstep_carpet'), ('schritt_leuchtboden', 4, 'footstep_wood'), ('taschengriff', 4, 'cloth'),
    ('nehmen', 2, 'handleSmallLeather'), ('ausziehen', 2, 'clothBelt'), ('stich', 3, 'knifeSlice chop'), ('messer_ziehen', 3, 'drawKnife'),
    ('wand_knarzt', 2, 'creak'), ('turm_knarzt', 1, 'creak'), ('tuer_auf', 2, 'doorOpen'), ('tuer_zu', 2, 'doorClose'),
    ('plattenkratzer', 1, 'scratch'), ('menue_wahl', 1, 'click'), ('menue_ok', 1, 'confirmation'), ('menue_zurueck', 1, 'back'),
]
STAND, DATUM = '45df48c', '22.12.2026'

if __name__ == '__main__':
    quelle, ziel = sys.argv[1:3]
    frei = {}
    for f in sorted(glob.glob(quelle + '/*/Audio/*.ogg')):
        frei.setdefault(re.sub(r'_?\d+$', '', os.path.basename(f)[:-4]), []).append(f)
    os.makedirs(ziel, exist_ok=True)
    zeilen = []
    for name, zahl, wo in LISTE:
        vorrat = [f for w in wo.split() for f in frei[w]]
        for nr in range(zahl):
            f = vorrat[nr]
            datei = f'{ziel}/{name}_{nr + 1}.ogg' if zahl > 1 else f'{ziel}/{name}.ogg'
            shutil.copyfile(f, datei)
            paket = f.split('/')[-3]
            zeilen.append(f'| `{datei}` | Kenney, {paket[7:]}/{os.path.basename(f)} | {STAND} | CC0 1.0 | https://github.com/ETdoFresh/kenney.nl | {DATUM} |')
        if name != 'schritt_asphalt':  # teilt sich die Dateien mit schritt_beton
            for w in wo.split():
                frei[w] = [f for f in frei[w] if f not in vorrat[:zahl]]
    shutil.copyfile(quelle + '/kenney_impactsounds/License.txt', ziel + '/LIZENZ_kenney.txt')
    alt = [z for z in open('docs/ASSETS.md', encoding='utf-8').read().rstrip('\n').split('\n') if '| Kenney, ' not in z]
    open('docs/ASSETS.md', 'w', encoding='utf-8').write('\n'.join(alt + zeilen) + '\n')
    print(len(zeilen), 'Dateien')
