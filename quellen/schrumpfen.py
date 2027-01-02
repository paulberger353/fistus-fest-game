"""Packt fertige GLB-Dateien kleiner, ohne dass man es sieht: python3 quellen/schrumpfen.py [datei ...]

Farben werden 8 statt 16 Bit je Kanal, Gewichte und UV 16 Bit statt Gleitkomma. So feiner speichert die Engine sie ohnehin nicht.
Normalen werden zu 16 Bit je Achse (KHR_mesh_quantization, auf weniger als ein Hundertstel Grad genau).
Gleiche Datenblöcke liegen nur einmal in der Datei. Lagen und Formen bleiben unverändert."""
import glob
import json
import os
import struct
import sys

import numpy as np

ARTEN = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
TEILE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT2': 4, 'MAT3': 9, 'MAT4': 16}


def lies(j, roh, a):
    v = j['bufferViews'][a['bufferView']]
    typ, teile = np.dtype(ARTEN[a['componentType']]), TEILE[a['type']]
    von = v.get('byteOffset', 0) + a.get('byteOffset', 0)
    schritt = v.get('byteStride', typ.itemsize * teile)
    if schritt == typ.itemsize * teile:
        return np.frombuffer(roh, typ, a['count'] * teile, von).reshape(a['count'], teile)
    return np.stack([np.frombuffer(roh, typ, teile, von + i * schritt) for i in range(a['count'])])


def packe(name, feld, a):
    """Neues Feld und Art, oder None, wenn es so bleibt"""
    if 'sparse' in a or 'bufferView' not in a:
        return None
    if name.startswith('COLOR_') and a['componentType'] == 5123 and a.get('normalized'):
        # Gerundet wie beim Laden. Drei Kanäle brauchen ein Füllbyte, deshalb immer vier
        f = np.round(feld / 65535.0 * 255.0).astype(np.uint8)
        if f.shape[1] == 3:
            f = np.hstack([f, np.full((len(f), 1), 255, np.uint8)])
        return f, 5121
    if name.startswith('WEIGHTS_') and a['componentType'] == 5126:
        return np.round(np.clip(feld, 0, 1) * 65535.0).astype(np.uint16), 5123
    if name.startswith('TEXCOORD_') and a['componentType'] == 5126 and feld.size and feld.min() >= 0.0 and feld.max() <= 1.0:
        return np.round(feld * 65535.0).astype(np.uint16), 5123
    if name == 'NORMAL' and a['componentType'] == 5126:
        # Das vierte Feld füllt nur auf volle vier Byte auf
        f = np.round(np.clip(feld, -1, 1) * 32767.0).astype(np.int16)
        return np.hstack([f, np.zeros((len(f), 1), np.int16)]), 5122
    return None


def schrumpfe(pfad):
    b = open(pfad, 'rb').read()
    n = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20 + n])
    roh = b[28 + n:] if len(b) > 20 + n else b''
    namen = {}
    for m in j.get('meshes', []):
        for p in m['primitives']:
            for k, i in p['attributes'].items():
                namen[i] = k
    neu, aus, da = [], bytearray(), {}

    def block(daten, ziel=None, schritt=0):
        schluessel = (bytes(daten), ziel, schritt)
        if schluessel in da:
            return da[schluessel]
        while len(aus) % 4:
            aus.append(0)
        v = {'buffer': 0, 'byteLength': len(daten), 'byteOffset': len(aus)}
        if ziel:
            v['target'] = ziel
        if schritt:
            v['byteStride'] = schritt
        aus.extend(daten)
        neu.append(v)
        da[schluessel] = len(neu) - 1
        return da[schluessel]

    for i, a in enumerate(j.get('accessors', [])):
        if 'bufferView' in a:
            ziel = j['bufferViews'][a['bufferView']].get('target')
            feld = lies(j, roh, a)
            fertig = packe(namen[i], feld, a) if i in namen else None
            if fertig:
                feld, a['componentType'] = fertig
                a['normalized'] = True
                a['type'] = {1: 'SCALAR', 2: 'VEC2', 3: 'VEC3', 4: 'VEC4'}[feld.shape[1]]
                a.pop('min', None)
                a.pop('max', None)
            schritt = 0
            if fertig and namen[i] == 'NORMAL':
                a['type'], schritt = 'VEC3', 8
                j['extensionsUsed'] = sorted({*j.get('extensionsUsed', []), 'KHR_mesh_quantization'})
            a['bufferView'] = block(feld.tobytes(), ziel, schritt)
            a.pop('byteOffset', None)
        for t in ('indices', 'values') if 'sparse' in a else ():
            s = a['sparse'][t]
            art = s['componentType'] if t == 'indices' else a['componentType']
            feld = lies(j, roh, {'bufferView': s['bufferView'], 'byteOffset': s.get('byteOffset', 0), 'componentType': art,
                                 'type': 'SCALAR' if t == 'indices' else a['type'], 'count': a['sparse']['count']})
            s['bufferView'] = block(feld.tobytes())
            s.pop('byteOffset', None)
    for bild in j.get('images', []):
        if 'bufferView' in bild:
            v = j['bufferViews'][bild['bufferView']]
            bild['bufferView'] = block(roh[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']])
    while len(aus) % 4:
        aus.append(0)
    if aus:
        j['bufferViews'] = neu
        j['buffers'] = [{'byteLength': len(aus)}]
    kopf = json.dumps(j, separators=(',', ':'), ensure_ascii=False).encode()
    kopf += b' ' * (-len(kopf) % 4)
    c = struct.pack('<II', len(kopf), 0x4E4F534A) + kopf
    if aus:
        c += struct.pack('<II', len(aus), 0x004E4942) + aus
    c = b'glTF' + struct.pack('<II', 2, 12 + len(c)) + c
    if len(c) < len(b):
        open(pfad, 'wb').write(c)
        return len(b) - len(c)
    return 0


if __name__ == '__main__':
    hier = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'modelle', '*.glb')
    dateien = sys.argv[1:] or sorted(glob.glob(hier))
    print('%d Dateien, %.1f MB gespart' % (len(dateien), sum(schrumpfe(d) for d in dateien) / 1e6))
