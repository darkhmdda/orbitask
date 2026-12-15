"""Convierte texto en trazos SVG con fontTools (sin depender de fuentes instaladas)."""

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont


def _kerning(font):
    """Lee los pares de kerning básicos de la tabla GPOS (formato 1 y 2)."""
    pairs = {}
    if "GPOS" not in font:
        return pairs
    lookups = font["GPOS"].table.LookupList.Lookup
    for lookup in lookups:
        subtables = lookup.SubTable
        if lookup.LookupType == 9:
            subtables = [s.ExtSubTable for s in subtables]
        for st in subtables:
            if getattr(st, "LookupType", 2) != 2 or not hasattr(st, "Format"):
                continue
            if st.Format == 1:
                firsts = st.Coverage.glyphs
                for first, pset in zip(firsts, st.PairSet):
                    for rec in pset.PairValueRecord:
                        v = getattr(rec.Value1, "XAdvance", 0) if rec.Value1 else 0
                        if v:
                            pairs.setdefault((first, rec.SecondGlyph), v)
            elif st.Format == 2:
                cov = st.Coverage.glyphs
                c1 = st.ClassDef1.classDefs if st.ClassDef1 else {}
                c2 = st.ClassDef2.classDefs if st.ClassDef2 else {}
                st._orb = (cov, c1, c2)
                pairs.setdefault("__class__", []).append(st)
    return pairs


def _class_kern(pairs, left, right):
    for st in pairs.get("__class__", []):
        cov, c1, c2 = st._orb
        if left not in cov:
            continue
        rec = st.Class1Record[c1.get(left, 0)].Class2Record[c2.get(right, 0)]
        v = getattr(rec.Value1, "XAdvance", 0) if rec.Value1 else 0
        if v:
            return v
    return 0


class TextPath:
    def __init__(self, font_path):
        self.font = TTFont(font_path)
        self.glyphs = self.font.getGlyphSet()
        self.cmap = self.font.getBestCmap()
        self.upm = self.font["head"].unitsPerEm
        self.hmtx = self.font["hmtx"]
        self.kern = _kerning(self.font)

    def _kern(self, a, b):
        if (a, b) in self.kern:
            return self.kern[(a, b)]
        return _class_kern(self.kern, a, b)

    def width(self, text, size, tracking=0.0):
        return self.render(text, 0, 0, size, tracking)[1]

    def render(self, text, x, baseline, size, tracking=0.0):
        """Devuelve (d, ancho). [tracking] se expresa en em."""
        scale = size / self.upm
        pen = SVGPathPen(self.glyphs, ntos=lambda v: f"{v:.1f}".rstrip("0").rstrip("."))
        cursor = 0.0
        prev = None
        names = [self.cmap.get(ord(ch), ".notdef") for ch in text]
        for i, name in enumerate(names):
            if prev is not None:
                cursor += self._kern(prev, name)
            tp = TransformPen(pen, (scale, 0, 0, -scale, x + cursor * scale, baseline))
            self.glyphs[name].draw(tp)
            cursor += self.hmtx[name][0]
            if i < len(names) - 1:
                cursor += tracking * self.upm
            prev = name
        return pen.getCommands(), cursor * scale
