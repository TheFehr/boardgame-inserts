"""weld_stl.py in.stl out.stl: merge points closer than 0.0005 mm and drop the zero-width flaps that leaves (needs trimesh)."""
import sys
from collections import Counter
import numpy as np, trimesh
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
m = trimesh.load(sys.argv[1], process=False)
v = np.asarray(m.vertices)
p = cKDTree(v).query_pairs(5e-4, output_type='ndarray')
n, lab = connected_components(coo_matrix((np.ones(len(p)), (p[:, 0], p[:, 1])), shape=(len(v),) * 2), directed=False)
nv = np.zeros((n, 3)); nv[lab] = v
f = lab[m.faces]
f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
key = lambda t: tuple(np.roll(t, -int(np.argmin(t))))
c = Counter(key(t) for t in f)                     # opposite faces on the same three points cancel out
out = [t for t, k in c.items() for _ in range(max(0, k - c.get((t[0], t[2], t[1]), 0)))]
r = trimesh.Trimesh(nv, out, process=False); r.remove_unreferenced_vertices()
r.export(sys.argv[2])
e = Counter(np.unique(r.edges_sorted, axis=0, return_counts=True)[1].tolist())
print(sys.argv[2].split('/')[-1], len(out), 'faces, closed:', r.is_watertight, 'edge use', dict(e), 'volume %.1f -> %.1f' % (m.volume, r.volume))
