# Riduce le texture di un GLB a una dimensione PS1 e limita la palette.
import sys, io
from pygltflib import GLTF2
from PIL import Image
src, dst, size, colors = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
g = GLTF2().load(src)
blob = g.binary_blob()
views = [blob[(bv.byteOffset or 0):(bv.byteOffset or 0) + bv.byteLength] for bv in g.bufferViews]
for img in g.images:
    data = views[img.bufferView]
    im = Image.open(io.BytesIO(data)).convert('RGB')
    im = im.resize((size, size), Image.LANCZOS)
    im = im.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert('RGB')
    out = io.BytesIO(); im.save(out, 'PNG')
    views[img.bufferView] = out.getvalue()
    img.mimeType = 'image/png'
new = bytearray()
for bv, data in zip(g.bufferViews, views):
    while len(new) % 4: new.append(0)
    bv.byteOffset = len(new); bv.byteLength = len(data); new.extend(data)
g.buffers[0].byteLength = len(new)
g.set_binary_blob(bytes(new))
tris = sum(g.accessors[p.indices].count // 3 for m in g.meshes for p in m.primitives)
print(dst, 'tris', tris, 'anims', [a.name for a in g.animations], 'skins', len(g.skins))
g.save_binary(dst)
