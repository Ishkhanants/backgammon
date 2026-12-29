import sys, os
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont as inst
from fontTools import subset
src, dst = sys.argv[1:3]
def cut(name, axes, out, uni):
    f = inst(TTFont(os.path.join(src, name)), axes)
    o = subset.Options(); o.layout_features = ['*']; o.name_IDs = ['*']
    s = subset.Subsetter(o); s.populate(unicodes=uni); s.subset(f); f.save(os.path.join(dst, out))
lat = [*range(0x20, 0x17f), *range(0x400, 0x460), *range(0x2010, 0x2027), 0x2212, 0x20ac, 0x2030, 0x218, 0x219, 0x21a, 0x21b]
cut('Alegreya[wght].ttf', {'wght': 700}, 'Alegreya-Bold.ttf', lat)
cut('Alegreya[wght].ttf', {'wght': 500}, 'Alegreya-Medium.ttf', lat)
arm = [0x20, 0x2e, 0x2c, *range(0x530, 0x590)]
cut('NotoSerifArmenian[wdth,wght].ttf', {'wght': 700, 'wdth': 100}, 'NotoSerifArmenian-Bold.ttf', arm)
