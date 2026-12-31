import cv2,numpy as np,json
im=cv2.imread('build/kuzooka/scan2_yellow.png').astype(np.float32);k=2550/1647;mm=25.4/300
tiles=[];L=['// generated from the flatbed scan: 5-fold symmetric star outlines (largest radius at each angle), mm, point up']
for n,b in {'star1':(690,140,868,322),'star5':(895,98,1160,352),'mega':(1197,86,1494,362)}.items():
    x0,y0,x1,y1=[int(v*k) for v in b];c=im[y0:y1,x0:x1];g=cv2.GaussianBlur(c,(0,0),1)+4
    R=np.dstack([np.log(g[...,1]/g[...,2]),np.log(g[...,0]/g[...,2])]);bg=np.median(np.concatenate([R[:8].reshape(-1,2),R[:,:8].reshape(-1,2)]),0)
    f=(np.linalg.norm(R-bg,axis=2)>.45).astype(np.uint8);f=cv2.morphologyEx(f,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
    cs,_=cv2.findContours(f,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);q=max(cs,key=cv2.contourArea);o=c.clip(0,255).astype(np.uint8).copy()
    cv2.drawContours(o,[q],-1,(255,0,255),1)
    if n=='mega':
        (a,bb),ax,an=cv2.fitEllipse(q);print('mega ellipse',[round(v*mm,2) for v in ax])
        L.append(f'mega = [{max(ax)*mm:.2f}, {min(ax)*mm:.2f}];')
    else:
        # centre: from the 5 tips
        p=q[:,0,:].astype(float);C=p.mean(0)
        for _ in range(5):
            r=np.hypot(*(p-C).T);t=np.degrees(np.arctan2(*(p-C).T[::-1]))
            a0=t[r.argmax()];tips=[]
            for i in range(5):
                m=np.abs((t-a0-72*i+180)%360-180)<20;tips.append(p[m][r[m].argmax()])
            C=np.mean(tips,0)
        r=np.hypot(*(p-C).T)*mm;t=np.degrees(np.arctan2(*(p-C).T[::-1]))
        a0=np.degrees(np.angle(np.mean([np.exp(1j*np.radians(5*np.degrees(np.arctan2(*(T-C)[::-1])))) for T in tips])))/5
        u=(t-a0+36)%72-36;u=np.abs(u);bins=np.arange(0,37,2);prof=[r[np.abs(u-x)<=1.6].max() for x in bins];lo=[r[np.abs(u-x)<=1.6].min() for x in bins]
        print(n,'tip',round(prof[0],2),'notch',round(prof[-1],2),'max asymmetry',round(max(np.array(prof)-lo),2))
        half=[(x,v) for x,v in zip(bins,prof)];pts=[]
        for i in range(5):
            for x,v in [(-x,v) for x,v in half[:0:-1]]+half[:-1]:
                A=np.radians(90+72*i+x);pts.append([round(v*np.cos(A),2),round(v*np.sin(A),2)])
        L.append(f'{n} = {json.dumps(pts,separators=(",",":"))};')
        A=np.array([[np.hypot(*P)/mm,np.degrees(np.arctan2(P[1],P[0]))-90+a0] for P in pts]);z=np.stack([C[0]+A[:,0]*np.cos(np.radians(A[:,1])),C[1]+A[:,0]*np.sin(np.radians(A[:,1]))],1)
        cv2.polylines(o,[z.round().astype(np.int32)],True,(0,255,0),1)
    s=500/max(o.shape[:2]);o=cv2.resize(o,None,fx=s,fy=s);T=np.full((500,500,3),255,np.uint8);T[:o.shape[0],:o.shape[1]]=o;tiles.append(T)
open('designs/kuzooka/stars.scad','w').write('\n'.join(L)+'\n');cv2.imwrite('build/kuzooka/stars.png',np.hstack(tiles))
