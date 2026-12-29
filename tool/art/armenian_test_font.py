"""Adds Armenian letters to the test copy of Roboto, for the store screenshots.

  adb pull /system/fonts/NotoSansArmenian-VF.ttf
  python tool/art/armenian_test_font.py NotoSansArmenian-VF.ttf <flutter>/bin/cache/artifacts/material_fonts <out>

Android mixes the two fonts by itself; `flutter test` has only the fonts it is given.
"""
import os, sys
from fontTools import merge, subset
from fontTools.ttLib import TTFont
from fontTools.ttLib.scaleUpem import scale_upem
from fontTools.varLib.instancer import instantiateVariableFont

noto, roboto, out = sys.argv[1:4]
os.makedirs(out, exist_ok=True)
for weight, name in ((400, 'Roboto-Regular.ttf'), (500, 'Roboto-Medium.ttf')):
    part = instantiateVariableFont(TTFont(noto), {'wght': weight})
    options = subset.Options()
    options.hinting = False
    cut = subset.Subsetter(options)
    cut.populate(unicodes=range(0x530, 0x590))
    cut.subset(part)
    base = TTFont(os.path.join(roboto, name))
    scale_upem(part, base['head'].unitsPerEm)
    for font in (part, base):
        for tag in ('fpgm', 'prep', 'cvt ', 'hdmx', 'VDMX', 'LTSH', 'gasp', 'STAT', 'GDEF', 'GPOS', 'GSUB', 'kern', 'DSIG'):
            if tag in font:
                del font[tag]
    paths = [os.path.join(out, f'{i}.tmp') for i in (0, 1)]
    base.save(paths[0])
    part.save(paths[1])
    merge.Merger().merge(paths).save(os.path.join(out, name))
    for p in paths:
        os.remove(p)
