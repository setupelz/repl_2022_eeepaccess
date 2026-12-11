import sys
from PIL import Image
im=Image.open(sys.argv[1]).convert('L'); W,H=im.size; px=im.load()
c=[]
for x in range(2,W-2):
    for y in range(2,H-2):
        if all(px[x+i,y+j]<70 for i in range(-1,2) for j in range(-1,2)): c.append((x,y))
# merge
out=[]
for p in c:
    for o in out:
        if abs(o[0]-p[0])<=4 and abs(o[1]-p[1])<=4: o[2].append(p); break
    else: out.append([p[0],p[1],[p]])
for o in out:
    xs=[q[0] for q in o[2]]; ys=[q[1] for q in o[2]]
    print(round(sum(xs)/len(xs),1), round(sum(ys)/len(ys),1))
