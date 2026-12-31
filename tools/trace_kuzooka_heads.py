"""Trace the ten KuZOOkA heads from build/kuzooka/scan2_yellow.png into designs/kuzooka/heads.scad (needs opencv, numpy)."""
import cv2,numpy as np,json
im=cv2.imread('build/kuzooka/scan2_yellow.png').astype(np.float32);k=2550/1647;mm=25.4/300
B={'snake':(45,98,190,225),'eagle':(48,288,182,404),'parrot':(50,430,180,556),'elephant':(42,584,180,740),'seal':(42,776,186,905),
'chameleon':(44,966,155,1088),'monkey':(36,1112,170,1238),'rhino':(48,1292,186,1442),'sloth':(38,1494,182,1604),'lion':(44,1640,180,1768)}
tiles=[];out={}
for n,b in B.items():
    x0,y0,x1,y1=[int(v*k) for v in b];c=im[y0:y1,x0:x1];h,w=c.shape[:2]
    g=cv2.GaussianBlur(c,(0,0),1.0)+4;R=np.dstack([np.log(g[...,1]/g[...,2]),np.log(g[...,0]/g[...,2])])
    edge=np.concatenate([R[:10].reshape(-1,2),R[-10:].reshape(-1,2),R[:,-10:].reshape(-1,2)]);bg=np.median(edge,0)
    # piece colour: refine from strongly different pixels
    d=np.linalg.norm(R-bg,axis=2);core=R[d>np.percentile(d,80)];fg=np.median(core,0)
    v=fg-bg;t=((R-bg)@v)/(v@v)
    f=(t>.5).astype(np.uint8)
    Y=g.max(2);yp=np.median(Y[t>.8]);t=np.minimum(t,(Y/yp-.72)/.12*.5+.5)  # dark shadow in the gaps is not piece
    S=4;f=cv2.resize(np.clip(t,0,1).astype(np.float32),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC);f=(cv2.GaussianBlur(f,(0,0),3)>.5).astype(np.uint8)
    f=cv2.morphologyEx(f,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
    cs,_=cv2.findContours(f,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);q=max(cs,key=cv2.contourArea)
    p=cv2.approxPolyDP(q,1.6,True);bx,by,bw,bh=cv2.boundingRect(q);u=mm/S
    print(f'{n:10s} {bw*u:5.1f} x {bh*u:5.1f} mm (as scanned)  area {cv2.contourArea(q)*u*u:5.0f}  pts {len(p)}  sep {np.linalg.norm(v):.2f}')
    P=p[:,0,:].astype(float);cx,cy=bx+bw/2,by+bh/2
    # turn 90 deg counter-clockwise: right -> up ; y up
    out[n]=dict(w=round(bh*u,2),h=round(bw*u,2),pts=[[round((a[1]-cy)*u,2)*-1*-1,round((a[0]-cx)*u,2)] for a in P])
    o=cv2.resize(c,None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC).clip(0,255).astype(np.uint8);cv2.drawContours(o,[p],-1,(255,0,255),2)
    s=400/max(o.shape[:2]);o=cv2.resize(o,None,fx=s,fy=s,interpolation=cv2.INTER_AREA);o=cv2.rotate(o,cv2.ROTATE_90_COUNTERCLOCKWISE)
    T=np.full((410,410,3),255,np.uint8);T[:o.shape[0],:o.shape[1]]=o;cv2.putText(T,n,(5,405),0,.8,(0,0,0),2);tiles.append(T)
json.dump(out,open('build/kuzooka/heads.json','w'))
cv2.imwrite('build/kuzooka/trace_preview.png',np.vstack([np.hstack(tiles[:5]),np.hstack(tiles[5:])]))

L=['// generated from the flatbed scan (300 dpi, yellow background); mm, upright, centred','function head_wh(a) =']
for n,o in out.items(): L.append(f'  a=="{n}" ? [{o["w"]}, {o["h"]}] :')
L.append('  undef;');L.append('function head_pts(a) =')
for n,o in out.items(): L.append(f'  a=="{n}" ? {json.dumps(o["pts"],separators=(",",":"))} :')
L.append('  undef;')
open('designs/kuzooka/heads.scad','w').write("\n".join(L)+"\n")
