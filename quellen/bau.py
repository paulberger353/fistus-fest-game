"""Hilfen, um eckige Low-Poly-Modelle mit Vertexfarben zu bauen."""
import math
import bpy, bmesh
from mathutils import Vector, Matrix
import schrumpfen

X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))


def farbe(hexwert, a=1.0):
    def lin(c):
        c /= 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    h = hexwert.lstrip('#')
    return (*(lin(int(h[i:i + 2], 16)) for i in (0, 2, 4)), a)


class Bau:
    """Sammelt Flächen mit Farbe, Material und Knochengewichten zu einem Mesh."""

    def __init__(self):
        self.v, self.gew, self.f, self.ff, self.fm = [], [], [], [], []
        # Helligkeit je Fläche, fein.py legt sie im zweiten Kanal ab und lässt die Farbe unberührt
        self.t, self.ft = 1.0, []
        # Mimik: Name -> {Ecke: Verschiebung}. Ecken im Auge glänzen wie Glas.
        self.formen, self.glas = {}, set()
        # Stoffklasse je Ecke, solange klasse gesetzt ist (siehe fein.py), sonst rät fein.py
        self.klasse, self.sorte = None, {}
        # Ecken, deren Flächen auch verdeckt im Netz bleiben (siehe fein.py)
        self.sicher = set()
        # knapp: Gäste sparen bei Nähten, Fingerkanten und Hosenringen, Figuren mit Namen nicht
        self.knapp = self.menge = False

    def forme(self, name, i, weg):
        d = self.formen.setdefault(name, {})
        d[i] = d.get(i, Vector()) + Vector(weg)

    def _punkt(self, p, g):
        self.v.append(Vector(p))
        self.gew.append({g: 1.0} if isinstance(g, str) else dict(g or {}))
        if self.klasse is not None:
            self.sorte[len(self.v) - 1] = self.klasse
        return len(self.v) - 1

    def _flaeche(self, idx, col, mat):
        self.f.append(idx)
        self.ff.append(farbe(col) if isinstance(col, str) else col)
        self.fm.append(mat)
        self.ft.append(self.t)

    def plaettchen(self, punkte, nach, col, g=None, mat='Farbe'):
        """Einzelne Fläche knapp über einer anderen, nur von der Seite nach zu sehen."""
        p = [Vector(q) for q in punkte]
        n = Vector()
        for i in range(len(p)):
            n += p[i].cross(p[(i + 1) % len(p)])
        if n.dot(Vector(nach)) < 0:
            p.reverse()
        ab = len(self.v)
        self._flaeche([self._punkt(q, g) for q in p], col, mat)
        if hasattr(self, 'flach'):
            self.flach.update(range(ab, len(self.v)))
        return self

    def loft(self, ringe, col, u=X, v=Y, ch=0.35, n=0, mat='Farbe', unten=True, oben=True):
        """ringe: (mitte, ru, rv, knochen[, ch[, farbe]]). n=0: Kasten mit gebrochenen Kanten, sonst n-Eck."""
        reihen = []
        for r in ringe:
            m, ru, rv, g = r[:4]
            c = r[4] if len(r) > 4 and r[4] is not None else ch
            if n:
                pts = [(math.cos(2 * math.pi * (i + .5) / n), math.sin(2 * math.pi * (i + .5) / n)) for i in range(n)]
            elif c <= 0:
                pts = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
            else:
                k = 1 - c
                pts = [(1, k), (k, 1), (-k, 1), (-1, k), (-1, -k), (-k, -1), (k, -1), (1, -k)]
            reihen.append([self._punkt(Vector(m) + u * (ru * a) + v * (rv * b), g) for a, b in pts])
        for i in range(len(reihen) - 1):
            a, b = reihen[i], reihen[i + 1]
            cc = ringe[i][5] if len(ringe[i]) > 5 else col
            for j in range(len(a)):
                k = (j + 1) % len(a)
                self._flaeche([a[j], a[k], b[k], b[j]], cc, mat)
        if unten:
            self._flaeche(list(reversed(reihen[0])), ringe[0][5] if len(ringe[0]) > 5 else col, mat)
        if oben:
            self._flaeche(list(reihen[-1]), col, mat)
        return self

    def kasten(self, m, groesse, col, g=None, rot=None, spitz=(1, 1), ch=0, mat='Farbe'):
        """Kasten um m mit voller Kantenlänge; spitz verjüngt die Oberseite."""
        R = rot or Matrix.Identity(3)
        gx, gy, gz = (s / 2 for s in groesse)
        m = Vector(m)
        u, v, w = R @ X, R @ Y, R @ Z
        return self.loft([(m - w * gz, gx, gy, g), (m + w * gz, gx * spitz[0], gy * spitz[1], g)], col, u, v, ch, mat=mat)

    def zacke(self, m, richtung, radius, laenge, col, g=None, n=4, mat='Farbe'):
        d = Vector(richtung).normalized()
        u = d.orthogonal().normalized()
        v = d.cross(u)
        m = Vector(m)
        basis = [self._punkt(m + u * radius * math.cos(2 * math.pi * i / n) + v * radius * math.sin(2 * math.pi * i / n), g) for i in range(n)]
        s = self._punkt(m + d * laenge, g)
        for i in range(n):
            self._flaeche([basis[i], basis[(i + 1) % n], s], col, mat)
        self._flaeche(list(reversed(basis)), col, mat)
        return self

    def kugel(self, m, r, col, g=None, seg=10, ringe=6, mat='Farbe', skal=(1, 1, 1), rot=None):
        R = rot or Matrix.Identity(3)
        m = Vector(m)
        S = Vector(skal)
        def p(t, a):
            q = Vector((math.sin(t) * math.cos(a) * S.x, math.sin(t) * math.sin(a) * S.y, math.cos(t) * S.z)) * r
            return m + R @ q
        o = self._punkt(p(0, 0), g)
        reihen = [[self._punkt(p(math.pi * i / ringe, 2 * math.pi * j / seg), g) for j in range(seg)] for i in range(1, ringe)]
        un = self._punkt(p(math.pi, 0), g)
        for j in range(seg):
            k = (j + 1) % seg
            self._flaeche([o, reihen[0][j], reihen[0][k]], col, mat)
            for a, b in zip(reihen, reihen[1:]):
                self._flaeche([a[j], b[j], b[k], a[k]], col, mat)
            self._flaeche([reihen[-1][j], un, reihen[-1][k]], col, mat)
        return self

    def objekt(self, name, fleck=None):
        """fleck(mitte, normale, farbe) -> farbe erlaubt Muster je Fläche."""
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.v, [], self.f)
        namen = list(dict.fromkeys(self.fm))
        for n in namen:
            me.materials.append(material(n))
        for p, m in zip(me.polygons, self.fm):
            p.material_index = namen.index(m)
        bm = bmesh.new()
        bm.from_mesh(me)
        # Einzelne Plättchen liegen schon richtig herum, bei ihnen gibt es kein Innen und Außen
        bmesh.ops.recalc_face_normals(bm, faces=[f for f in bm.faces if any(len(v.link_faces) > 1 for v in f.verts)])
        # Offene Schalen (Hemd, Lid, Bauch) sollen immer vom eigenen Schwerpunkt weg zeigen
        fertig = set()
        for f in bm.faces:
            if f in fertig:
                continue
            insel, offen, stapel = [], False, [f]
            fertig.add(f)
            while stapel:
                g = stapel.pop()
                insel.append(g)
                for e in g.edges:
                    offen = offen or len(e.link_faces) == 1
                    for h in e.link_faces:
                        if h not in fertig:
                            fertig.add(h)
                            stapel.append(h)
            if offen and len(insel) > 2:
                m = sum((g.calc_center_median() for g in insel), Vector()) / len(insel)
                if sum(g.normal.dot(g.calc_center_median() - m) * g.calc_area() for g in insel) < 0:
                    bmesh.ops.reverse_faces(bm, faces=insel)
        bm.to_mesh(me)
        bm.free()
        ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
        for p, c in zip(me.polygons, self.ff):
            if fleck:
                c = fleck(p.center, p.normal, c)
            for li in p.loop_indices:
                ca.data[li].color = c
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        if self.formen:
            ob.shape_key_add(name='Basis', from_mix=False)
            for n, wege in self.formen.items():
                k = ob.shape_key_add(name=n, from_mix=False)
                for i, weg in wege.items():
                    k.data[i].co = self.v[i] + weg
        for i, gw in enumerate(self.gew):
            for g, w in gw.items():
                (ob.vertex_groups.get(g) or ob.vertex_groups.new(name=g)).add([i], w, 'REPLACE')
        return ob


def material(name):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    a = nt.nodes.new('ShaderNodeVertexColor')
    a.layer_name = 'Farbe'
    nt.links.new(a.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.8
    return m


def leeren():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def exportieren(pfad, animation=False):
    formen = any(o.type == 'MESH' and o.data.shape_keys for o in bpy.data.objects)
    bpy.ops.export_scene.gltf(filepath=pfad, export_format='GLB', export_animations=animation,
                              export_animation_mode='ACTIONS', export_vertex_color='ACTIVE',
                              export_all_vertex_colors=False, export_apply=not (animation or formen),
                              export_morph=True, export_morph_normal=False, export_morph_animation=False, export_yup=True)
    schrumpfen.schrumpfe(pfad)
