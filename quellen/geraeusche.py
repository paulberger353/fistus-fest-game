"""Schneidet und bereitet alle Geräusche und Laute aus freien Aufnahmen (CC0) auf. Braucht NumPy, SciPy und ffmpeg.

Aufruf: python3 quellen/geraeusche_laden.py ROHORDNER            lädt die Quelldateien
        python3 quellen/geraeusche.py ROHORDNER ton [name ...]   ohne Namen entstehen alle

Schreibweise einer Stelle: "nr" ganze Datei ab dem ersten Ton, "nr:k" das k-te Ereignis,
"nr@t" ab Sekunde t, "nr:k@t" t Sekunden nach Beginn des Ereignisses, "+d" begrenzt die Länge. Ein Tupel (Stelle, dB, Verzug, Tonhöhe) ist eine Schicht."""
import os, subprocess, sys, wave, zlib
import numpy as np
from scipy.signal import butter, lfilter, resample_poly, sosfilt, stft, istft

SR = 44100
HIER = os.path.dirname(os.path.abspath(__file__))

# Tonhöhe je Figur (asetrate): Fistus tiefer, andere Männer 0,88 bis 1,0, Frauen 0,95 bis 1,0
HOEHE = {'fistus': .84, 'mann_tief': .90, 'mann_hell': 1.0, 'kante': .88, 'strich': .98, 'broesel': .89, 'ingo': .94,
         'holger': .99, 'malte': .96, 'spitzer': 1.06, 'riesenkopf': .88, 'kabine': .92, 'frau': .97, 'runa': .95, 'vivi': 1.0}


def L(quelle, *stellen):
    """Mehrere Ereignisse derselben Aufnahme, je eine Fassung"""
    return [f'{quelle}:{k}' for k in stellen]


def A(quelle, d, *zeiten):
    """Mehrere Ausschnitte derselben Aufnahme ab festen Sekunden"""
    return [f'{quelle}@{t}+{d}' for t in zeiten]


# ---------------------------------------------------------------- Laute: Figur_Laut -> (höchste Länge, Fassungen)
# Je Figur und Laut stammt möglichst alles aus einer Aufnahme, damit es nach einer Person klingt.
H, J, L_, E, W, M = 218895, 218894, 427972, 166943, 384213, 238638
KOTZ_M = [['321581@0.3+1.4', ('370710:0', -4, .6)], ['263508+1.2', ('383334', -5, .6)], ['321581@3.0+1.5', ('370710:2', -4, .5)],
          [('350373:4', 0, 0), ('370710:3', -4, .5)], [('321581@6.0+1.6', 0, 0), ('383334', -5, .6)]]
# Fistus: nur der Schwall, Würgen und Aufplatschen spielt die Szene einzeln
KOTZ_S = [['321581@0.3+1.5', ('370710:0', -8, .1)], ['263508+1.2', ('370710:2', -8, .1)], ['321581@3.0+1.5', ('370710:3', -7, .05)],
          [('321581@5.0+1.5', 0, 0), ('370710:5', -8, .1)], [('321581@7.0+1.6', 0, 0), ('370710:0', -9, .15)]]
KOTZ_F = [['343885', ('370710:0', -5, .6)], ['343986', ('383334', -5, .6)], ['252242', ('370710:2', -5, .6)],
          ['343880', ('370710:3', -5, .5)], ['87412', ('402402', -5, .7)]]

STIMMEN = {
    'fistus_ruelpsen': (1.2, ['389463', '399753', '399761', '399763', '387961', '221516']),
    'fistus_ruelpsbombe': (2.6, ['399760']),
    'fistus_hicksen': (0.4, L(38615, 0, 2, 5)),
    'fistus_husten': (1.0, ['336529:1+1.0', '336529:2+1.0', '336529:2@1.1+1.0', '336529:6+1.0', '336529:4+0.8']),
    'fistus_lachen': (1.3, ['119459:0+1.3', '119459:0@1.2+1.3', '119459:1+1.3', '119459:1@0.8+1.1', '148915@1.4+1.3']),
    'fistus_kichern': (1.7, ['134720+1.7', '166141+1.7', '405613:0+1.7']),
    'fistus_bruellen': (1.3, ['166157:0+1.3', '257691+1.3', '249791+1.3']),
    'fistus_grunzen': (0.5, L(L_, 0, 1, 2, 3)),
    'fistus_schlag': (0.45, L(L_, 4, 5, 6, 7, 8, 9)),
    'fistus_schmerz': (0.5, L(J, 0, 1, 3, 5, 6)),
    'fistus_jammern': (2.2, ['343411:2+2.2', '343411:3+1.6', '343411:2@1.1+2.1']),
    'fistus_krampf': (0.7, ['166124+0.7', '166124@1.3+0.7']),
    'fistus_schnaufen': (2.0, ['434548:0+2.0', '434548:4+2.0']),
    'fistus_seufzen': (0.8, ['399642:1', '399622:0']),
    'fistus_luftholen': (1.2, ['389998:0+1.2']),
    'fistus_schnarchen': (3.0, ['376316:4+3.0']),
    'fistus_wuergen': (1.2, ['383335', '350373:0', '350373:1', '399624:0', '157835@0.2+1.0']),
    'fistus_kotzen': (1.6, KOTZ_S),
    'mann_tief_schmerz': (0.5, L(H, 1, 2, 4, 6, 7)),
    'mann_tief_ausholen': (0.4, L(H, 8, 9)),
    'mann_tief_stoehnen': (0.9, ['218894:2', '218894:4']),
    'mann_tief_lachen': (1.0, ['389640:0+1.0', '389640:1+1.0', '389640:2+1.0', '389640:4+1.0', '389640:0@0.5+1.0']),
    'mann_tief_schrei': (0.8, ['243380+0.8', '243376+0.8']),
    'mann_tief_ekel': (0.7, ['427972:11']),
    'mann_tief_heulen': (1.6, ['343411:0+1.6', '343411:3@1.0+1.6']),
    'mann_tief_jubeln': (0.9, ['400356+0.9']),
    'mann_tief_kotzen': (3.0, KOTZ_M),
    'mann_tief_meckern': (0.75, ['427972:1', '427972:3']),
    'mann_tief_schnarchen': (3.0, ['238358@0+3.0']),
    'mann_hell_schmerz': (0.4, L(H, 0, 3, 5, 9, 10)),
    'mann_hell_ausholen': (0.3, L(L_, 6, 7)),
    'mann_hell_stoehnen': (0.85, ['317845:2+0.85', '317845:4+0.85']),
    'mann_hell_lachen': (1.1, ['191898:2+1.1', '191898:3+1.1', '203719+1.1', '190627+1.1', '83974+1.1']),
    'mann_hell_schrei': (0.75, ['257691:0+0.75', '353086+0.75']),
    'mann_hell_ekel': (0.65, ['427972:12']),
    'mann_hell_heulen': (1.6, ['157163@0+1.6', '157163@3.0+1.6']),
    'mann_hell_jubeln': (0.8, ['257691:0@0.25+0.8']),
    'mann_hell_kotzen': (3.0, KOTZ_M),
    'mann_hell_meckern': (0.75, ['427972:10', '427972:2']),
    'mann_hell_schnarchen': (3.0, ['180148@9.0+3.0']),
    'kante_schmerz': (0.5, L(H, 1, 3, 5, 9, 10)),
    'kante_ausholen': (1.2, ['317845:1+1.2', '317845:3+1.2']),
    'kante_stoehnen': (0.85, ['317845:6+0.85', '317845:7+0.85']),
    'kante_lachen': (1.2, ['336534@0+1.1', '336534@1.1+1.1', '336534@2.2+1.1', '336534@3.3+1.1', '336534:2+1.1']),
    'strich_ausholen': (0.35, L(L_, 2, 5)),
    'strich_schmerz': (0.4, L(E, 0, 1, 2, 3, 4)),
    'strich_stoehnen': (0.85, ['166943:5+0.85', '166943:6+0.85']),
    'strich_schrei': (0.75, ['178313+0.75', '249791+0.75']),
    'strich_lachen': (1.0, ['382906+1.0', '382906@0.9+1.0', '345305+1.0', '166135+1.0', '190627+1.0']),
    'broesel_ausholen': (0.45, L(L_, 8, 9)),
    'broesel_schmerz': (0.45, L(J, 0, 2, 5, 6, 7)),
    'broesel_stoehnen': (0.9, ['218894:3', '218894:4']),
    'broesel_heulen': (1.6, ['343411:1+1.6', '343411:2@0.5+1.6']),
    'broesel_schluchzen': (1.5, ['157163:2@0.2+1.5']),
    'broesel_lachen': (1.2, A(148915, 1.2, 0, 1.1, 2.2, 3.3, 4.4)),
    'ingo_ausholen': (0.4, L(256603, 0, 1)),
    'ingo_schmerz': (0.5, ['256603:2', '256603:0', '256603:1', '256603:0+0.3', '256603:1+0.3']),
    'ingo_stoehnen': (0.9, ['256603:1@0.1+0.9', '256603:2@0.05+0.9']),
    'ingo_lachen': (1.2, ['401214:4+1.2', '401214:4@1.3+1.2', '401214:4@2.5+1.2', '401214:8+1.2', '401214:8@1.5+1.2']),
    'ingo_luftholen': (1.2, ['344417']),
    'holger_schmerz': (0.4, ['399626:0', '399626:0@0.1+0.4', '218895:7+0.4', '218895:10+0.4', '218895:4+0.4']),
    'holger_schrei': (0.8, ['353086@0.6+0.8']),
    'holger_stoehnen': (0.8, ['218895:6+0.8']),
    'holger_lachen': (1.0, A(393342, 1.0, 0, 1.0, 2.0, 3.0, 4.0)),
    'malte_ausholen': (0.4, L(L_, 3, 4)),
    'malte_schmerz': (0.5, L(L_, 5, 6, 8, 11, 12)),
    'malte_stoehnen': (0.9, ['166124@0.4+0.9']),
    'malte_schrei': (0.8, ['391362:1+0.8']),
    'malte_erschrecken': (0.3, ['344407']),
    'malte_lachen': (1.3, ['191898:1+1.2', '191898:2@0.3+1.2', '191898:4+1.2', '203719@0.8+1.2', '166139+1.2']),
    'spitzer_ausholen': (0.4, ['243380:0+0.4', [('68136+0.4', 0, 0, -1.5)]]),
    'spitzer_schmerz': (0.4, ['243380:0@0.25+0.4', '243380@0.1+0.4', '243380@0.6+0.4', '203594+0.4', '68136+0.4']),
    'spitzer_schrei': (0.8, ['391362:0+0.8', '243380@1.2+0.8']),
    'spitzer_stoehnen': (0.9, ['166124@0.5+0.9', '166124@2.0+0.9']),
    'spitzer_meckern': (0.75, ['393342:0+0.75', '393342:2+0.75']),
    'spitzer_lachen': (1.2, ['203719+1.2', '134720+1.2', '83974+1.2', '166139+1.2', '190627+1.2']),
    'riesenkopf_lachen': (1.7, A(405613, 1.5, 0, 2.4, 5.0, 7.0, 8.5)),
    'riesenkopf_spucken': (1.9, ['411034']),
    'kabine_schrei': (0.8, ['243376:0+0.8', '257691+0.8']),
    'frau_ausholen': (0.45, [[('242623', 0, 0, -1.2)], [('242622', 0, 0, -1.2)]]),
    'frau_schmerz': (0.4, ['242623+0.4', '242622+0.4', [('242623:0+0.4', 0, 0, 1.4)], '242623@0.1+0.4', '318078+0.4']),
    'frau_stoehnen': (0.9, ['343909+0.9', '252224+0.9']),
    'frau_schrei': (0.75, ['241592+0.75', '343974+0.75']),
    'frau_lachen': (1.1, ['235103+1.1', '351168+1.1', '343884+1.1', '343884@1.5+1.1', '343884@3.0+1.1']),
    'frau_heulen': (1.6, ['364481@0+1.6', '364481@1.5+1.6']),
    'frau_jubeln': (0.9, ['343957+0.9']),
    'frau_ekel': (0.65, ['343960:0@0.25+0.65']),
    'frau_meckern': (0.65, ['252221+0.65', '252221@0.65+0.65']),
    'frau_kotzen': (3.0, KOTZ_F),
    'runa_ausholen': (0.45, [[('252231', 0, 0, -1.2)], '242622']),
    'runa_schmerz': (0.35, ['252231+0.35', '344028+0.35', [('252231:0+0.35', 0, 0, 1.4)], '318078+0.35', '252231:0@0.25+0.35']),
    'runa_stoehnen': (0.9, ['343909@0.2+0.9']),
    'runa_lachen': (1.1, ['319365:0+1.1', '319365:1+1.1', '319365:1@1.1+1.1', '319365:1@2.2+1.1', '93775+1.1']),
    'runa_luftholen': (0.8, ['343878']),
    'runa_megafon': (0.9, ['241515@1.2+0.9', '343974+0.9']),
    'vivi_schmerz': (0.4, ['318078+0.4', '219666:0@0.25+0.4', '219666@0.6+0.4', '241592+0.4', [('318078:0+0.4', 0, 0, 1.4)], '318078:0@0.25+0.4']),
    'vivi_lachen': (1.0, L(M, 0, 1, 2, 3, 4)),
    'menge_jubel': (3.0, ['400590@4+3', '182571@0+3']),
    'menge_jubel_muede': (3.0, ['264377@8+3', '400590@0+3', '264377@16+3']),
    'menge_buhen': (2.5, [['333391+2.5', ('25270@2+2.5', -6, 0)]]),
    'menge_raunen': (3.0, A(324890, 3, 0, 5.4, 10.8)),
    'menge_stoehnen': (2.0, ['264376@0+2']),
    'menge_lachen': (4.0, ['324894+4', '138112+4', '262979+4', '262978+4', '262982+4']),
    'menge_zugabe': (2.0, [['264377@4+2', ('182571@1+2', -6, 0)]]),
    'menge_groelen': (1.0, A(316640, 1.0, 0, 2.0, 4.0, 6.0, 8.0)),
    'fluestern_zischen': (3.0, A(402316, 3, 0, 3.5, 7.0, 11.0)),
    'krawatte_fauchen': (0.9, ['146963', '367125']),
    'krawatte_zischeln': (1.5, ['402316@1+1.5', '402316@5+1.5', '160350@0+1.5', '160350@4+1.5']),
    'paar_schmatzen': (1.05, ['180150:0+1', '180150:1+1', '180150:2+1', '180150:3+1']),
}
SCHLEIFEN_STIMME = {'menge_gemurmel': (10, ['260124@1', ('260124@7', -1), ('260124@13', -2)]), 'menge_pruegelei': (10, ['316640@0', ('25270@3', -4)])}

# ---------------------------------------------------------------- Geräusche: Name -> (höchste Länge, Lautheit, Fassungen)
GERAEUSCHE = {
    'kotze_platscht': (0.8, -18.0, ['370710#0', '370710#2', '370710#3', '383334', '402402']),
    'akkord': (3.2, -18.5, ['188037']),
    'anschwellen': (4.0, -12.0, ['153401@0+4']),
    'ausrutschen': (0.8, -20.0, ['189678', '62474#0']),
    'automat_rumpelt': (0.9, -21.5, ['250194#0', '250195#0']),
    'autotuer': (0.8, -18.4, ['173009', '208695']),
    'basstrommel': (0.6, -14.2, ['339437']),
    'becher_faellt': (0.3, -20.6, ['369707', '319813']),
    'becher_klatscht': (0.3, -18.8, [[('369707', 0, 0), ('148995', -4, 0.02)], [('319813', 0, 0), ('148997', -4, 0.02)]]),
    'bierglas_fuellt': (2.0, -14.4, ['390157@3+2']),
    'blut_spritzt': (0.2, -13.9, ['402402', '360942', '195952']),
    'bong': (2.0, -17.4, ['167454@0+2']),
    'buffet_kippt': (1.5, -20.6, [[('144321+1.5', 0, 0), ('328611#0', -3, 0.1), ('257947', -6, 0.4)]]),
    'bus_hupt': (1.1, -12.0, ['170243+1.1']),
    'dixi_kippt': (1.5, -19.0, [[('346692+1.5', 0, 0), ('383334', -6, 0.5), ('340566', -8, 0.1)]]),
    'dose_zischt': (0.3, -17.6, ['343531#0']),
    'feuer_geloescht': (1.0, -16.7, ['155516@1+1']),
    'feuer_zuendet': (0.6, -15.4, [[('118077@0+0.6', 0, 0), ('394754@3+0.5', -4, .08)]]),
    'feuerzeug': (0.5, -17.7, ['423777']),
    'fisch_klatscht': (0.4, -17.4, ['166970', '166976']),
    'flasche_ploppt': (0.3, -18.2, ['434143#0']),
    'fliege': (3.0, -12.0, ['395593@0+3']),
    'gitarre_bricht': (2.4, -12.4, [[('109359+2.4', 0, 0), ('188037', -6, 0)]]),
    'gitarre_schlag': (1.6, -13.2, [[('188037', 0, 0), ('215472#0', -8, 0)], [('386755+1.6', 0, 0), ('215472#1', -8, 0)], [('188037', 0, 0, -2), ('215472#2', -8, 0)]]),
    'glatze_blendet': (0.8, -19.3, ['394795+0.8']),
    'glitzern': (1.2, -17.3, [('246056@0+1.2', 0, 0, -7)]),
    'gluckern': (0.5, -12.9, ['137028', '209576', '190580']),
    'gluehbirne_sirrt': (2.0, -16.1, [('341609@0+2', 0, 0, 0)]),
    'griff_ton': (1.0, -12.6, [('352493', 0, 0, 0), ('352493', 0, 0, -3), ('352493', 0, 0, -5), ('352493', 0, 0, -8)]),
    'herzschlag': (0.3, -12.5, ['160542']),
    'hocker_zischt': (0.8, -20.0, ['241562+0.6', '367125#0+0.6', '269111#0+0.8']),
    'holztor_wackelt': (0.5, -19.2, ['412857#0']),
    'huetchen_ploppt': (0.35, -16.9, ['212974#0', '411883']),
    'hydrant_zischt': (8.6, -16.0, ['328879@0+8.6']),
    'joint_ziehen': (1.2, -13.6, [[('265361@0+1.2', -8, 0), ('257743@12+1.2', 0, 0)]]),
    'kabel_reisst': (1.6, -15.5, [[('349847#0+1.2', 0, 0), ('351422#0', -3, 0)]]),
    'kabeltrommel_flug': (0.8, -17.0, ['427823+0.8']),
    'kamera_ausloeser': (0.2, -19.1, ['195826#0']),
    'kater_schnurrt': (3.2, -16.6, ['34947@5+3.2']),
    'kauen': (1.0, -21.0, ['382662#0', '382662#1']),
    'klatschen_klaps': (0.15, -18.4, ['148995', '148997']),
    'klatschen_lappen': (0.35, -15.3, ['166970', '166971', '166972']),
    'klatschen_ohrfeige': (0.2, -18.1, ['33941#0', '33941#1', '148995']),
    'klospuelung': (4.0, -15.9, ['416944+4']),
    'knie_knackt': (0.3, -22.7, ['257926#0']),
    'kombi_scheppern': (0.25, -18.1, ['59317#0', '59317#1', '59317#2']),
    'konfetti_platzt': (0.5, -20.3, [[('403570', 0, 0), ('272028', -8, 0.04)], [('54012', 0, 0), ('342541', -8, 0.04)]]),
    'kontrabass': (1.7, -23.4, ['383711', [('383711', 0, 0, -3)], [('383711', 0, 0, 2)]]),
    'kopf_kracht': (1.8, -14.0, [[('346694+1.8', 0, 0), ('351422#0', -3, 0)]]),
    'kopf_unter_wasser': (3.0, -17.0, ['157835@1+3']),
    'kronkorken': (0.3, -19.5, ['235903']),
    'lastenrad_kippt': (1.0, -21.9, ['78483+1']),
    'lauch': (0.25, -22.1, ['264480#0', '264480#1', '264480#2']),
    'lauch_bricht': (0.25, -18.3, ['174941#0']),
    'loescher_dengelt': (1.2, -22.2, ['197955#0', [('197955#1', 0, 0, 1)]]),
    'loescher_zischt': (0.9, -12.0, ['155516@3+0.9']),
    'luftballon': (4.0, -12.0, ['235535@0+4']),
    'megafon_pfeifen': (3.0, -12.0, ['48716@0+3']),
    'mikro_knackt': (0.4, -13.9, ['207824+0.4']),
    'mopp_klatscht': (0.45, -14.9, ['166975', '166977']),
    'motor_start': (2.2, -12.2, ['401558+2.2']),
    'nadel_knistern': (3.0, -24.0, ['102698@0+3']),
    'nebelmaschine': (2.0, -12.0, ['382718@0+2']),
    'neonbuchstabe_faellt': (0.8, -13.8, [[('244238', 0, 0), ('341612', -10, 0)], [('371091', 0, 0), ('341612@1', -10, 0)], [('378568', 0, 0), ('341609@1+0.6', -10, 0)]]),
    'ohrensausen': (4.0, -19.3, ['221087@0+4']),
    'paar_schmatzen': (2.4, -22.4, ['180150@0+2.4', '180150@3+2.4', '180150@6+2.4']),
    'pappe': (0.3, -20.0, ['215473#0', '215473#1', '215476#0']),
    'pfanne_gong': (1.9, -20.7, ['201998', '202009']),
    'pfeifen_unschuldig': (1.5, -12.0, [[('48716@2+0.42', 0, 0), ('48716@5+0.42', 0, .5), ('48716@8+0.48', 0, 1.0)]]),
    'pillen_klappern': (1.0, -20.7, ['236294+1']),
    'platschen': (0.5, -15.5, ['398032', '9508']),
    'platte_flug': (0.6, -17.0, ['267950', '325261']),
    'platte_trifft': (0.4, -21.6, ['257938', '257947', '414848']),
    'popcorn_knallt': (4.8, -24.0, ['199512@1+4.8']),
    'probeton': (0.5, -18.6, ['266753+0.5']),
    'punkte': (0.08, -19.0, ['319812+0.08']),
    'pyro_fontaene': (3.0, -13.5, ['213240@2+3']),
    'pyro_zischt': (1.0, -14.2, ['140716@0+1']),
    'quetschflasche': (0.5, -13.8, ['79390#0', '79390#1']),
    'radio_rauschen': (0.9, -13.9, ['102698@4+0.9']),
    'rasensprenger': (5.0, -15.9, ['164685@0+5']),
    'ratten_quieken': (1.0, -12.0, ['288941', '217767#0']),
    'rauchmelder': (1.5, -12.0, ['369847+1.5']),
    'regenschirm': (0.3, -19.4, ['389170#0', '164475']),
    'schaum_blubbert': (4.9, -15.9, ['423959@1+4.9']),
    'schild_kracht': (2.4, -12.9, [[('365569+2.4', 0, 0), ('340495#0', -5, 0.1)]]),
    'schlag': (0.32, -12.9, ['209392+0.32']),
    'schluerfen': (3.0, -16.7, ['271456@0+3']),
    'schniefen': (0.6, -12.0, ['60383', '60384#0']),
    'schnippen': (0.2, -22.0, ['319811+0.2']),
    'schritt_blech': (0.4, -19.7, ['233065#0', '233065#1', '233065#2', '233065#3']),
    'schritt_fliesen': (0.22, -18.8, ['371015#0', '371015#1', '371015#2', '50725#0']),
    'schritt_gitter': (0.42, -21.1, ['39473#0', '39473#1', '39473#2', '389659#0']),
    'schritt_holz': (0.3, -18.0, ['168258#0', '168258#1', '168258#2', '168258#3']),
    'schritt_kies': (0.24, -15.9, ['422758#0', '422747#0', '422743#0', '223154']),
    'schritt_metall': (0.32, -19.3, ['421134', '421147', '50724#0', [('50724#1', 0, 0, -1)]]),
    'schritt_nass': (0.3, -13.1, ['249911#0', '249911#1', '249911#2', '249911#3']),
    'schritt_quatscht': (0.3, -18.7, ['148972', '249911#4', '249911#5']),
    'schritt_wiese': (0.22, -16.8, ['48248#0', '48248#1', '48248#2', '48248#3']),
    'seil_reisst': (1.3, -17.5, [[('349847#1', 0, 0), ('183453#0', -4, 0.02)], [('349847#2', 0, 0), ('183450#0', -4, 0.02)]]),
    'stempel': (0.3, -15.4, ['208696#0']),
    'stoff_reisst': (0.6, -15.6, ['93346+0.6', '398406#0']),
    'streifenvorhang': (0.6, -16.2, ['345102@0+0.6']),
    'stuhl_bricht': (1.0, -17.2, [[('183450', 0, 0), ('346695', -5, .12)]]),
    'stuhl_scheppert': (0.8, -18.3, ['340576#0', '259553']),
    'tauben_flattern': (1.5, -14.9, ['381954@0+1.5', '207387@0+1.5']),
    'thron_fanfare': (1.95, -12.0, ['376318@0+1.95']),
    'titel_knallt': (1.1, -20.1, [[('430977+1.1', 0, 0), ('339437', 0, 0)]]),
    'trommelwirbel_hall': (2.6, -15.3, ['201211@1+2.6']),
    'tuete_raschelt': (1.1, -17.2, ['334208+1.1']),
    'turm_kracht': (3.0, -12.9, [[('420356+3', 0, 0), ('346693', -4, 0.7), ('367624+1.2', -10, 1.1)]]),
    'wand_kracht': (1.0, -15.1, [[('367624+1', 0, 0), ('346694', -3, 0)], [('249873+1', 0, 0), ('346692', -6, 0)]]),
    'wind_heult': (6.8, -14.7, ['256862@5+6.8']),
    'winde_rasselt': (1.1, -14.3, ['108849@2+1.1']),
    'wischen': (0.25, -13.6, ['395368', '267950', '427823+0.25']),
    'zahn_faellt': (0.5, -22.6, ['369707+0.5']),
    'zwerg_bricht': (1.1, -14.1, ['194685+1.1']),
    'zwerg_kracht': (0.5, -17.9, ['147867+0.5', '172000#0']),
}

# Nahtlose Schleifen: Name -> (genaue Länge, Lautheit, Schichten (Stelle[, dB]))
SCHLEIFEN = {
    'kabeltrommel_rollt': (2, -19.0, ['366083@0']),
    'zapfhahn': (2, -14.8, ['378330@0.5']),
    'schaum_laeuft': (2, -14.4, ['184802@2']),
    'pinkeln_boden': (2, -13.0, ['238300@4']),
    'pinkeln_metall': (2, -13.0, ['125549@3']),
    'pinkeln_wasser': (2, -14.8, ['408263@5']),
    'pinkeln_figur': (2, -16.5, ['125549@8', ('238300@9', -8)]),
    'wut_kessel': (1, -12.0, ['218843@3']),
    'box_knistert': (2, -23.7, ['102698@1']),
    'feuer_lodert': (3, -18.4, ['394754@5']),
    'feuerloescher': (2, -12.0, ['155516@2']),
    'neon_brummt': (2, -12.0, ['341609@0.5']),
    'motor_innen': (4, -12.4, ['401547@0']),
    'umgebung_vorplatz': (20, -16.0, ['242861@2']),
    'umgebung_club': (20, -20.3, ['333395@0']),
    'umgebung_klo': (20, -20.1, ['219373@0']),
    'umgebung_backstage': (20, -12.0, ['241701@2']),
    'schmieren_dauer_1': (5, -20.0, ['178021@2', ('178021@9.3', -2), ('178021@17.1', -3)]),
    'quetschen_dauer_1': (4, -20.0, ['391982@1', ('79390@0', -3), ('178021@13', -9)]),
}


# ---------------------------------------------------------------- Aufbereitung
def lade(roh, nr, sr=SR):
    d = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(roh, nr + '.wav'), '-ac', '1', '-ar', str(sr), '-f', 'f32le', '-'],
                       capture_output=True, check=True).stdout
    return np.frombuffer(d, np.float32).astype(float)


def ereignisse(x, sr=16000, db=-32, luecke=.18):
    """Abschnitte über der Schwelle, als (von, bis) in Sekunden"""
    n = int(.02 * sr)
    e = np.array([np.sqrt(np.mean(x[i:i + n] ** 2) + 1e-12) for i in range(0, len(x) - n, n)])
    an = e > max(np.percentile(e, 98) * 10 ** (db / 20), np.percentile(e, 10) * 2.5)
    out, i = [], 0
    while i < len(an):
        if not an[i]:
            i += 1
            continue
        j = i
        while j < len(an) and (an[j] or an[j:j + int(luecke / .02)].any()):
            j += 1
        if (j - i) * .02 >= .08:
            out.append((i * .02, j * .02))
        i = j
    return out


class Quellen:
    def __init__(self, roh):
        self.roh, self.ton, self.ev = roh, {}, {}

    def hole(self, nr):
        if nr not in self.ton:
            klein = lade(self.roh, nr, 16000)
            self.ton[nr], self.ev[nr] = lade(self.roh, nr), (ereignisse(klein), klein)
        return self.ton[nr], self.ev[nr]

    def stelle(self, spec, hoechstens):
        d = None
        if '+' in spec:
            spec, d = spec.rsplit('+', 1)
            d = float(d)
        d = min(d or hoechstens, hoechstens)
        if '@' in spec:
            nr, t = spec.split('@')
            nr, _, k = nr.partition(':')
            x, (ev, _) = self.hole(nr)
            a = float(t) + (ev[int(k) % len(ev)][0] if k else 0)
            if a >= len(x) / SR - .1:  # kurze Aufnahme: von vorn weiterzählen
                a %= max(.1, len(x) / SR - .1)
            return x[int(a * SR):int((a + d) * SR)]
        teile = spec.replace('#', ':').split(':')
        x, (ev, klein) = self.hole(teile[0])
        if not ev:
            return x[:int(d * SR)]
        if len(teile) == 1:
            a, b = ev[0][0], ev[-1][1]
        else:
            if '#' in spec:  # nur deutliche Ereignisse, leises Hantieren zählt nicht
                spitze = [np.abs(klein[int(a * 16000):int(b * 16000)]).max() for a, b in ev]
                ev = [e for e, s in zip(ev, spitze) if s > max(spitze) * .2]
            a, b = ev[int(teile[1]) % len(ev)]
        a = max(0, a - .01)
        return x[int(a * SR):int(min(a + d, b + .08 if d >= b - a else a + d) * SR)]


def entrauschen(x):
    """Gleichmäßiges Grundrauschen absenken"""
    if len(x) < 4096:
        return x
    _, _, Z = stft(x, SR, nperseg=1024)
    a = np.abs(Z)
    boden = np.percentile(a, 8, axis=1, keepdims=True)
    g = np.clip(1 - 1.5 * boden / (a + 1e-9), .2, 1)
    return istft(Z * g, SR, nperseg=1024)[1][:len(x)]


def tonhoehe(x, f):
    """Wie asetrate: tiefer heißt zugleich langsamer"""
    return x if f == 1 else resample_poly(x, 1000, int(round(1000 * f)))


def bass(x, db, f=140.0):
    """Tiefen-Kuhschwanz (RBJ)"""
    A_ = 10 ** (db / 40)
    w = 2 * np.pi * f / SR
    c, al = np.cos(w), np.sin(w) / 2 * np.sqrt(2)
    r = 2 * np.sqrt(A_) * al
    b = [A_ * ((A_ + 1) - (A_ - 1) * c + r), 2 * A_ * ((A_ - 1) - (A_ + 1) * c), A_ * ((A_ + 1) - (A_ - 1) * c - r)]
    a = [(A_ + 1) + (A_ - 1) * c + r, -2 * ((A_ - 1) + (A_ + 1) * c), (A_ + 1) + (A_ - 1) * c - r]
    return lfilter(np.array(b) / a[0], np.array(a) / a[0], x)


def kompressor(x, schwelle=-20.0, verhaeltnis=3.0):
    x = x / (np.abs(x).max() or 1) * .9
    an, ab = np.exp(-1 / (.005 * SR)), np.exp(-1 / (.12 * SR))
    h, env = 0.0, np.empty(len(x))
    for i, v in enumerate(np.abs(x)):
        k = an if v > h else ab
        h = k * h + (1 - k) * v
        env[i] = h
    ueber = np.maximum(0, 20 * np.log10(env + 1e-9) - schwelle)
    return x * 10 ** (-ueber * (1 - 1 / verhaeltnis) / 20)


def kgewichtet(x):
    """K-Gewichtung nach ITU-R BS.1770"""
    def k(f0, q):
        t = np.tan(np.pi * f0 / SR)
        return t, 1 + t / q + t * t
    q = .7071752369554196
    t, a0 = k(1681.974450955533, q)
    vh = 10 ** (3.999843853973347 / 20)
    vb = vh ** .4996667741545416
    x = lfilter([(vh + vb * t / q + t * t) / a0, 2 * (t * t - vh) / a0, (vh - vb * t / q + t * t) / a0],
                [1, 2 * (t * t - 1) / a0, (1 - t / q + t * t) / a0], x)
    q = .5003270373238773
    t, a0 = k(38.13547087602444, q)
    return lfilter([1, -2, 1], [1, 2 * (t * t - 1) / a0, (1 - t / q + t * t) / a0], x)


def lautheit(x):
    """LUFS in Blöcken von 0,4 s; kürzere Clips zählen mindestens als 0,1 s"""
    y = kgewichtet(np.concatenate([x, np.zeros(int(.02 * SR))]))
    n = int(.4 * SR)
    if len(y) < n:
        e = np.array([np.sum(y ** 2) / max(len(y), int(.1 * SR))])
    else:
        e = np.array([np.mean(y[i:i + n] ** 2) for i in range(0, len(y) - n + 1, n // 4)])
    e = e[-.691 + 10 * np.log10(e + 1e-12) > -70]
    if not len(e):
        return -70.0
    e = e[10 * np.log10(e) > 10 * np.log10(e.mean()) - 10]
    return float(-.691 + 10 * np.log10(e.mean()))


def begrenze(x, decke=10 ** (-1.5 / 20)):
    """Spitzenbegrenzer mit 3 ms Vorlauf"""
    from scipy.ndimage import minimum_filter1d, uniform_filter1d
    g = np.minimum(1, decke / (np.abs(x) + 1e-9))
    n = int(.003 * SR)
    g = uniform_filter1d(minimum_filter1d(g, 4 * n + 1), 2 * n + 1)
    return x * g


def auf_lautheit(x, ziel):
    x = x / (np.abs(x).max() or 1) * .5
    g = 10 ** ((ziel - lautheit(x)) / 20)
    for _ in range(4):
        y = begrenze(x * g)
        g *= 10 ** (min(6, ziel - lautheit(y)) / 20)
    return begrenze(x * g)


def blenden(x, ein=.004, aus=.03):
    x = x.copy()
    a, b = min(len(x) // 4, int(ein * SR)), min(len(x) // 3, int(aus * SR))
    x[:a] *= np.linspace(0, 1, a)
    x[len(x) - b:] *= np.linspace(1, 0, b) ** 2
    return x


def mischen(teile):
    n = max(int(v * SR) + len(y) for y, v in teile)
    x = np.zeros(n)
    for y, v in teile:
        a = int(v * SR)
        x[a:a + len(y)] += y
    return x


def fassung(q, v, hoechstens, faktor):
    """Eine Stelle oder mehrere Schichten, jede auf gleiche Spitze gebracht"""
    teile = []
    for s in v if isinstance(v, list) else [v]:
        spec, db, verzug, halbton = (tuple(s) + (0, 0, 0))[:4] if isinstance(s, tuple) else (s, 0, 0, 0)
        f = faktor * 2 ** (halbton / 12)
        y = q.stelle(spec, max(.05, hoechstens - verzug) * f)
        if len(y) < 200:
            raise ValueError('leer: ' + spec)
        y = tonhoehe(y, f)
        teile.append((blenden(y / (np.abs(y).max() or 1) * 10 ** (db / 20), .003, .02), verzug))
    return mischen(teile)[:int(hoechstens * SR)]


def schleife(q, schichten, sekunden):
    """Nahtlos: Ende wird in den Anfang übergeblendet, kurze Quellen werden gekachelt"""
    n, ueber = int(sekunden * SR), int(min(.6, sekunden / 4) * SR)
    teile = []
    for s in schichten:
        spec, db = s if isinstance(s, tuple) else (s, 0)
        nr, t = spec.split('@')
        x = q.hole(nr)[0]
        a = int(float(t) * SR) % max(1, len(x) - SR // 2)
        stueck = x[a:]
        if len(stueck) < n + ueber:
            stueck = x[int(.05 * SR):len(x) - int(.05 * SR)]
        while len(stueck) < n + ueber:  # gekachelt mit Überblendung
            m = min(ueber, len(stueck) // 3)
            w = np.linspace(0, np.pi / 2, m)
            stueck = np.concatenate([stueck[:-m], stueck[-m:] * np.cos(w) + stueck[:m] * np.sin(w), stueck[m:]])
        stueck = stueck[:n + ueber]
        teile.append(stueck / (np.sqrt(np.mean(stueck ** 2)) or 1) * 10 ** (db / 20))
    y = sum(teile)
    # gleichmäßige Stärke, damit kein Takt entsteht
    fenster = int(.4 * SR)
    from scipy.ndimage import uniform_filter1d
    e = np.sqrt(uniform_filter1d(y ** 2, fenster) + 1e-12)
    y = y * (np.median(e) / e) ** .6
    w = np.linspace(0, np.pi / 2, ueber)
    y[:ueber] = y[:ueber] * np.sin(w) + y[n:n + ueber] * np.cos(w)
    return y[:n]


def schreiben(pfad, x):
    with wave.open(pfad, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())


HOCH = butter(2, 60, 'highpass', fs=SR, output='sos')
# Stimmen höchstens bis 8 kHz, Geräusche bis 9 kHz: nichts klingt schrill
TIEF_STIMME, TIEF = butter(4, 8000, fs=SR, output='sos'), butter(4, 9000, fs=SR, output='sos')
LAUT_STIMME = -18.0
DUMPF = {'kabine_schrei': 1200, 'menge_jubel_muede': 2500}


def laut(q, stamm, v, hoechstens):
    wer = next((w for w in sorted(HOEHE, key=len, reverse=True) if stamm.startswith(w + '_')), None)
    x = fassung(q, v, hoechstens, HOEHE.get(wer, 1.0))
    x = sosfilt(HOCH, entrauschen(x))
    if wer == 'fistus':
        x = bass(x, 4)
    x = sosfilt(TIEF_STIMME, x)
    if stamm in DUMPF:
        x = sosfilt(butter(3, DUMPF[stamm], fs=SR, output='sos'), x)
    for roh in (kompressor(x), x):  # dichte Schreie ohne Kompressor, sonst bleibt die Spitze zu niedrig
        y = blenden(auf_lautheit(roh, LAUT_STIMME))
        spitze = np.abs(y[::7]).max()  # so liest auch tests/test_ton.gd
        if spitze >= .55:
            return y
    return y * (.55 / spitze)


def alle():
    """Name -> (Art, Stamm, Fassung, Länge, Lautheit)"""
    out = {}
    for stamm, (d, fassungen) in STIMMEN.items():
        for i, v in enumerate(fassungen):
            out[f'stimme/{stamm}_{i + 1}'] = ('laut', stamm, v, d, LAUT_STIMME)
    for stamm, (d, fassungen) in SCHLEIFEN_STIMME.items():
        out[f'stimme/{stamm}_1'] = ('schleife', stamm, fassungen, d, LAUT_STIMME)
    for stamm, (d, l, fassungen) in GERAEUSCHE.items():
        for i, v in enumerate(fassungen):
            name = f'{stamm}_{i + 1}' if len(fassungen) > 1 or stamm == 'hocker_zischt' else stamm
            out[name] = ('geraeusch', stamm, v, d, l)
    for name, (d, l, schichten) in SCHLEIFEN.items():
        out[name] = ('schleife', name, schichten, d, l)
    return out


# Helle Töne, die sonst stechen: darüber wird es leiser, in Hz
WEICH = {'glitzern': 3200, 'gluehbirne_sirrt': 2200}


def baue(q, eintrag):
    art, stamm, v, d, l = eintrag
    if art == 'laut':
        return laut(q, stamm, v, d)
    if art == 'schleife':
        x = schleife(q, v, d)
        x = sosfilt(TIEF, np.concatenate([x, x, x]))[len(x):2 * len(x)]
        return auf_lautheit(x, l)
    x = sosfilt(TIEF, sosfilt(HOCH, fassung(q, v, d, 1.0)))
    if stamm in WEICH:
        x = sosfilt(butter(3, WEICH[stamm], fs=SR, output='sos'), x)
    return blenden(auf_lautheit(x, l))


if __name__ == '__main__':
    roh, ordner, namen = sys.argv[1], sys.argv[2], sys.argv[3:]
    q, fehler, zahl = Quellen(roh), [], 0
    os.makedirs(os.path.join(ordner, 'stimme'), exist_ok=True)
    for name, eintrag in alle().items():
        if namen and name not in namen and eintrag[1] not in namen:
            continue
        try:
            schreiben(os.path.join(ordner, name + '.wav'), baue(q, eintrag))
            zahl += 1
        except Exception as e:
            fehler.append(f'{name}: {e!r}')
    print(zahl, 'Dateien')
    if fehler:
        sys.exit('\n'.join(fehler))
