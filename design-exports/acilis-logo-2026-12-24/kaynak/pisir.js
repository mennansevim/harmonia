// tur17.js'den üretildi: sahnenin sabit kısmını assets/launch/ dokularına pişirir (pisir.html). Yazı düz font değil, duvardaki bir nesne: aynı ışığı alır, gölge düşürür.
// Logo özgün görüntü olarak kalır; son karede logo_master.webp'nin kendisidir.
{const $=i=>document.getElementById(i);
const k=(t,a,b)=>Math.max(0,Math.min(1,(t-a)/(b-a))),m=(a,b,x)=>a+(b-a)*x,ara=x=>x*x*(3-2*x),yum=x=>x*x*x*(x*(6*x-15)+10);
const FS=`#version 300 es
precision highp float;out vec4 O;uniform vec2 R;uniform float t,son,zoom,anahtar,az,el,gobo,los,birl,HY;uniform vec4 v4,gi;uniform float hiz,mav;uniform vec3 isik;uniform int bol,mat,pis;uniform vec3 boya,boya2;uniform float ayrim;uniform int gecis;uniform float parlak;uniform sampler2D F,D,Y,SK;
const vec3 U=vec3(.973,.914,.851),A=vec3(.969,.906,.847);
float kar(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float pus(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(kar(i),kar(i+vec2(1.,0.)),f.x),mix(kar(i+vec2(0.,1.)),kar(i+1.),f.x),f.y);}
vec3 duvar(vec2 u){return mix(U,A,clamp(u.y,0.,1.));}
float ic(vec2 u){vec2 q=smoothstep(vec2(0.),vec2(.12),u)*smoothstep(vec2(0.),vec2(.12),1.-u);return clamp(q.y,0.,1.)*step(0.,u.x)*step(u.x,1.);}
vec3 foto(vec2 u){return mix(duvar(u),textureLod(F,clamp(u,.002,.998),0.).rgb,ic(u));}
vec4 der(vec2 u){if(u.x<0.||u.y<0.||u.x>1.||u.y>1.)return vec4(0.);return textureLod(D,u,0.);}
float GI(int i){return i==0?gi.w:i==1?gi.z:i==2?gi.y:gi.x;}
vec4 yz(vec2 u){vec2 q=vec2(u.x,(u.y-.83)/.34);if(q.x<0.||q.y<0.||q.x>1.||q.y>1.)return vec4(0.);return textureLod(Y,q,0.);}
float yuk(vec2 u){return der(u).g/8.+yz(u).r*HY;}
vec3 yon(vec2 u){float e=.0026;return normalize(vec3(yuk(u-vec2(e,0.))-yuk(u+vec2(e,0.)),yuk(u-vec2(0.,e))-yuk(u+vec2(0.,e)),2.*e));}
float golge(vec2 u,vec3 L,float yay){float h0=yuk(u)+.0008,s=1.;vec2 d=normalize(L.xy);float eg=L.z/max(.001,length(L.xy)),j=kar(gl_FragCoord.xy);for(int i=0;i<34;i++){float a=.46*pow((float(i)+j)/34.,1.6);float h=yuk(u+d*a)-h0-a*eg;s=min(s,1.-smoothstep(-.10*a*yay-.0006,.10*a*yay+.0006,h));}return s;}
float yazgol(vec2 u,vec3 L){float h0=yz(u).r*HY+.0006,s=1.;vec2 d=normalize(L.xy);float eg=L.z/length(L.xy),j=kar(gl_FragCoord.xy);for(int i=0;i<16;i++){float a=.075*pow((float(i)+j)/16.,1.3);float h=yz(u+d*a).r*HY-h0-a*eg;s=min(s,1.-smoothstep(-.42*a-.0008,.42*a+.0008,h));}return s;}
// harfin ışık almayan yüzü siyah değil, malzemenin kendi koyusu
vec3 ton(float df,float M,vec3 bz){if(mat==3)return vec3(1.);vec3 K=mat==1?mix(vec3(.68,.64,.62),bz/max(.01,max(bz.r,max(bz.g,bz.b))),.55):mat==2?mix(vec3(.50,.52,.66),vec3(.80,.60,.28),0.):mat==4?vec3(.80):vec3(.70,.60,.51);float x=df<1.?smoothstep(-.25,1.,df):1.+(df-1.)*.22;return mix(vec3(1.),mix(K,vec3(1.),x),M);}
float kt(vec2 w,vec2 s,float e){vec2 a=smoothstep(0.,e,w)*smoothstep(0.,e,s-w);return a.x*a.y;}
// gölge kalıpları (uzaklık alanı): 0 logonun notası, 1 dörtlük, 2 yaprak, 3 sol anahtarı, 4-7 S A T B, 8 fa anahtarı
float sek(int i,vec2 l){vec2 a=clamp(l+.5,.012,.988);vec4 s=textureLod(SK,vec2((a.x+float(i/4))/3.,a.y),0.);int c=i%4;float d=c==0?s.x:c==1?s.y:c==2?s.z:s.w;return d-length(max(abs(l)-.488,0.));}
float kap(int i,vec2 l,float y){return smoothstep(-y,y,sek(i,l));}
vec2 don(vec2 a,float g){float c=cos(g),s=sin(g);return vec2(c*a.x+s*a.y,-s*a.x+c*a.y);}
// sapının ucundan asılı nota: A asıldığı yer, b boy, g sallanma
float asili(vec2 h,vec2 A,float b,float g,float y){vec2 l=don(h-A,g)/b+vec2(0.,-.446);return kap(0,l,y);}
float bulut(vec2 q,float o){vec2 a=q*vec2(1.,1.7)+vec2(t*.13,0.);float n=pus(a*1.5)*.50+pus(a*3.1+7.)*.27+pus(a*6.3+3.)*.14+pus(a*12.7)*.09;return smoothstep(.88-.80*o,1.32-.80*o,n+.14);}
float dal(vec2 h,float B,float yon2,float n0){float c=1.;vec2 s=vec2(1.22-.34*B,-.60+.03*B),e=normalize(vec2(-.70+.16*B,.62+.05*B));float sw=.020*sin(t*.9+B*1.7);for(int i=0;i<8;i++){float I=float(i),u=.12+I*.115;vec2 yn=vec2(-e.y,e.x)*(mod(I,2.)*2.-1.),P=s+e*u+yn*(.045+.03*kar(vec2(B,I)))+vec2(sw*(1.+u*2.),sw*.6),D2=normalize(e*.75+yn*.8+vec2(sw*2.,0.)),l=h-P;float bo=.75+.75*kar(vec2(I,B+2.)),y=dot(l,D2)/(.105*bo),x=dot(l,vec2(-D2.y,D2.x))/(.046*bo)+y*y*.25,g=abs(x)-(1.-y*y)*(1.-.25*y),ys=mix(.25,.75,fract(B*.37+.2));c*=1.-mix(.62,.40,ys)*(1.-smoothstep(-ys,ys*.6,g))*smoothstep(1.5,1.,abs(y));}return c;}
// xyz ışığın rengi, w ne kadar düştüğü. Ses sırası i: 0 soprano, 1 alto, 2 tenor, 3 bas
vec4 desen(vec2 v,vec2 p,vec3 L){vec2 h=v-L.xy/max(.2,L.z)*yuk(v);vec2 q=mat2(.94,-.34,.18,.98)*h;q.x+=gobo;vec3 S=isik;float o=dot(v4,vec4(.25)),c=0.;vec4 V=v4.wzyx;
 float hav=smoothstep(1.12,.55,length((h-vec2(.48,.60))/vec2(1.0,1.36)))*smoothstep(0.,.8,o+.25*birl);
 if(bol==0){c=hav; // nota dalları: her ses bir dal, notalar kiraz gibi asılı
  for(int i=0;i<4;i++){float I=float(i),yo=i==0||i==2?-1.:1.;vec2 s=i==0?vec2(1.10,-.47):i==1?vec2(-.10,-.27):i==2?vec2(1.10,1.10):vec2(-.10,1.20);float b=i==0?.17:i==1?.22:i==2?.25:.33,yu=i==0?.026:i==1?.034:i==2?.038:.046,o1=V[i],x=(h.x-s.x)*yo,ru=.010*sin(t*.8+I*1.9),eg=.10+.02*I;
   float yb=s.y+eg*x*x+ru*x*3.,uc=.95*o1;c*=1.-.55*(1.-smoothstep(.003,.012+.010*I,abs(h.y-yb)*(1.+.5*x)))*smoothstep(uc,uc-.12,x);
   for(int j=0;j<(i==0?5:i==3?3:4);j++){float J=float(j),x0=(i==0?.20:i==1?.17:i==2?.20:.20)+J*(i==0?.175:i==1?.225:i==2?.23:.31),a1=smoothstep(x0,x0+.16,uc*1.12);if(a1<.01)continue;vec2 A=vec2(s.x+yo*x0,s.y+eg*x0*x0+ru*x0*3.);float g=.10*sin(t*1.5+J*1.3+I)+(1.-a1)*.5;c*=1.-(.66-.05*I)*a1*asili(h,A,b*(.55+.45*a1)*(1.-.06*mod(J,2.)),g,yu);
    vec2 l=don(h-A-vec2(yo*.055,.012),1.2*yo+.12*sin(t*1.2+J))/(.115+.012*I);c*=1.-.42*a1*kap(2,l,.09);}}
 }else if(bol==1){c=hav; // mobil: iplerde dört nota, başlarında S A T B
  for(int i=0;i<4;i++){float I=float(i),o1=V[i];if(o1<.01)continue;vec2 A=i==0?vec2(.77,-.33):i==1?vec2(.19,-.16):i==2?vec2(.80,1.12):vec2(.20,1.15);float b=i==0?.27:i==1?.33:i==2?.40:.50,yu=i==0?.016:i==1?.020:i==2?.024:.030,R0=A.y+.75,w=sqrt(9./(3.+R0*2.));
   float g=(.075*exp(-max(0.,t-GI(i))*.35)+.018)*sin((t-GI(i))*w*1.9);vec2 U=vec2(A.x,-.75),T=U+don(vec2(0.,R0),-g*.55)+vec2(0.,-(1.-o1)*.30);vec2 e=T-U,l=h-U;float uu=clamp(dot(l,e)/dot(e,e),0.,1.);c*=1.-.40*o1*(1.-smoothstep(.0015,.0065,length(l-e*uu)));
   vec2 z=don(h-T,g*1.3)/b+vec2(0.,-.446);float n=kap(0,z,yu)*(1.-kap(4+i,(z-vec2(-.140,.318))/.205,.055));c*=1.-(.74-.04*I)*o1*n;}
 }else if(bol==2){ // partisyon: iki dizek; S ve T sapı yukarı, A ve B sapı aşağı
  c=mix(bulut(q,.35+o*.75),1.,.35)*smoothstep(0.,.35,o+.12*birl);vec2 w=mat2(.990,-.105,.03,1.)*h+vec2(-.01,.075);const float d=.047;
  for(int k=0;k<2;k++){float orta=k==0?-.105:1.365,on=k==0?max(V.x,V.y):max(V.z,V.w),y0=(w.y-orta)/d;float cz=abs(y0-floor(y0+.5));float ln=(1.-smoothstep(.03,.105,cz))*step(abs(y0),2.45)*smoothstep(1.35*on+.02,1.35*on-.25,w.x);c*=1.-.42*ln;
   if(k==0){float b=7.2*d/.9;c*=1.-.62*on*kap(3,(w-vec2(.115,orta+d*.45))/b,.012);}else{float b=3.3*d/.9;c*=1.-.62*on*kap(8,(w-vec2(.150,orta-2.*d+.45*b))/b,.026);}}
  for(int i=0;i<4;i++){float o1=V[i],orta=i<2?-.105:1.365;bool yk=i==0||i==2;const float b=.047/.20;for(int j=0;j<3;j++){float J=float(j),a1=smoothstep(.0,.8,(t-GI(i))*hiz-J*(i==0?.22:.40)+.35);if(a1<.01)continue;float st=i==0?(j==1?8.:7.):i==1?5.:i==2?(j==1?8.:7.):(j==1?6.:3.);vec2 H=vec2(.40+.225*J,orta+(4.-st)*d*.5-(1.-a1)*.05),l=(w-H)/b;if(!yk)l=-l;c*=1.-.70*a1*kap(1,l+vec2(-.085,.30),.022);}
   vec2 LP=vec2(i<2?.115:.150,i==0?-.355:i==1?.135:i==2?1.205:1.525);c*=1.-.62*o1*kap(4+i,(w-LP)/.105,.035);}
 }else if(bol==3){ // bulutta dört ses: bulutla sürüklenen dört gölge
  c=bulut(q,o);for(int i=0;i<4;i++){float I=float(i),o1=V[i];if(o1<.01)continue;float b=i==0?.27:i==1?.37:i==2?.48:.66,yu=i==0?.030:i==1?.040:i==2?.050:.060;vec2 P=i==0?vec2(.76,-.24):i==1?vec2(.20,.02):i==2?vec2(.80,1.20):vec2(.27,1.36);P+=vec2((t-3.4)*-(.075-.012*I)+(1.-o1)*.12,.012*sin(t*.8+I*2.));c*=1.-(.72-.04*I)*o1*kap(0,don(h-P,.05*sin(t*.7+I*1.6))/b,yu);}
 }else if(bol==4){ // bulut arasından ışık: notalar gölge değil, aydınlık
  float g=0.;for(int i=0;i<4;i++){float I=float(i),o1=V[i];if(o1<.01)continue;float b=i==0?.28:i==1?.37:i==2?.46:.60,yu=i==0?.018:i==1?.026:i==2?.034:.046;vec2 P=i==0?vec2(.74,-.24):i==1?vec2(.21,-.02):i==2?vec2(.78,1.24):vec2(.25,1.36);P.x+=.02*sin(t*.5+I);float n=kap(0,(h-P)/b,yu),ha=smoothstep(.75,.0,length((h-P)/b));g=max(g,o1*(n+.20*ha*(1.-n)));}
  float ac=smoothstep(3.0,4.1,t);c=max(g,mix(.13+.20*bulut(q,.62),1.,ac));
 }else{c=hav; // yaprak dökümü: yapraklar arasından dört nota süzülür
  for(int B=0;B<2;B++)c*=mix(1.,dal(h,float(B),1.,0.),.8);
  for(int j=0;j<7;j++){float J=float(j),u=fract(J*.381+t*.085),x=.08+.86*kar(vec2(J,4.))+.06*sin(t*1.3+J*2.);vec2 P=vec2(x,-.6+2.4*u);c*=1.-.46*smoothstep(0.,.1,u)*kap(2,don(h-P,t*(.5+.3*kar(vec2(J,9.)))+J*1.9)/(.10+.06*kar(vec2(J,2.))),.10);}
  for(int i=0;i<4;i++){float I=float(i),o1=V[i],s=max(0.,t-GI(i)+.45);if(s<=0.)continue;float b=i==0?.25:i==1?.32:i==2?.39:.50,yu=i==0?.022:i==1?.030:i==2?.040:.055,in1=1.-exp(-s*1.55);vec2 H=i==0?vec2(.77,-.20):i==1?vec2(.19,.04):i==2?vec2(.80,1.27):vec2(.23,1.38);float sa=exp(-s*.75);vec2 P=vec2(H.x+.16*sa*sin(s*3.1+I),mix(-.95,H.y,in1)+.012*sin(t+I));c*=1.-(.72-.04*I)*kap(0,don(h-P,.55*sa*cos(s*3.1+I)+.04*sin(t*.9+I))/b,yu);}
 }
 return vec4(S,c);}
void main(){
 if(pis==4){vec2 q=vec2(gl_FragCoord.x,R.y-gl_FragCoord.y)/R.y;int t=int(q.x);vec2 l=vec2(fract(q.x),q.y)-.5;vec3 k=t==0?vec3(sek(1,l),sek(3,l),sek(8,l)):t==1?vec3(sek(4,l),sek(5,l),sek(6,l)):vec3(sek(7,l));O=vec4(clamp(.5+k*4.,0.,1.),1.);return;}
 if(pis>0){vec2 v=vec2(gl_FragCoord.x,R.y-gl_FragCoord.y)/R.x;vec3 f=foto(v);vec4 d=der(v),y=yz(v);float M=y.g,ob=max(d.b,d.a),m=max(ob,M);
  vec3 b=mix(boya,boya2,smoothstep(.935,1.030,v.y));
  if(pis==1)O=vec4(mix(mix(clamp(f/duvar(v),0.,1.05)/1.05,f,ob),b,M),1.);
  else if(pis==2){vec3 n=yon(v);O=vec4(n.xy*.5+.5,yuk(v)/.08,1.);}
  else O=vec4(clamp(d.b*(1.-d.a)*(1.-M)+parlak*M,0.,1.),M,m,1.);return;}
 vec2 p=vec2(gl_FragCoord.x,R.y-gl_FragCoord.y)/R.x,v=(p-vec2(.5,1.))/zoom+.5;
 vec3 f=foto(v),b=f,W=duvar(v);vec4 d=der(v),y=yz(v);float ob=max(d.b,d.a);vec3 G=mix(vec3(.858,.910,1.),vec3(.953,.969,.988),smoothstep(0.,.55,p.y*R.x/R.y));f=mix(f,mix(G*clamp(f/W,0.,1.05),f,ob),mav);b=f;W=mix(W,G,mav);float M=y.g,par=d.b*(1.-d.a)*(1.-M);
 if(M>.001){float gr=pus(v*vec2(260.,300.)),e=0.;vec3 SARI=vec3(.955,.735,.12);
  if(mat==0)b=W*vec3(1.012,1.02,1.03);else if(mat==1){b=mix(boya,boya2,gecis==0?step(ayrim,v.x):gecis==1?smoothstep(.22,.78,v.x):smoothstep(.935,1.030,v.y));e=parlak;}else if(mat==2){b=mix(vec3(.080,.125,.30),SARI,y.b);e=mix(.30,.95,y.b);}else if(mat==3)b=mix(W*vec3(.13,.16,.29),W,.20*smoothstep(.55,.95,gr));
  else if(mat==4){float ip=.5+.5*sin(v.x*2100.),at=.5+.5*sin((v.y+v.x*.06)*2300.);b=vec3(.60,.61,.625)*(.90+.10*ip*at)*(.93+.12*pus(v*vec2(16.,90.)));b=mix(b,vec3(.07,.075,.10),y.b);e=.10*(1.-y.b);}else b=W*mix(vec3(1.),vec3(.80,.735,.655),smoothstep(.2,1.,y.r));
  b=mix(f,b,M);par+=e*M;}
 vec3 n=yon(v),L=normalize(vec3(cos(az)*cos(el),sin(az)*cos(el),sin(el))),c=f;
 if(son<.999){float gl=golge(v,L,1.35),df=clamp(dot(n,L)/max(.16,L.z),0.,1.6);vec4 I=desen(v,p,L);I=mix(I,vec4(1.05,1.01,.96,1.),anahtar);vec3 r=reflect(vec3(0.,0.,-1.),n);
  vec3 IR=mix(I.rgb,vec3(dot(I.rgb,vec3(.3,.6,.1)))*1.02,.62*M);c=b*mix(vec3(.60,.585,.655)*los,IR*mix(mix(1.,df,.38),1.,M)*ton(df,M,b),I.w*gl);c+=par*I.w*gl*I.rgb*(pow(max(0.,dot(r,L)),38.)*.75+pow(max(0.,dot(r,L)),7.)*.07);
  c*=1.-.16*(1.-mav)*smoothstep(.35,1.25,length((p-vec2(.5,1.08))*vec2(1.,.8)));}
 vec3 cf=f;if(abs(v.y-1.)<.20){vec3 K=normalize(vec3(-.46,-.62,.80));float g=yazgol(v,K),df=clamp(dot(n,K)/K.z,0.,1.5);vec3 r=reflect(vec3(0.,0.,-1.),n);cf=b*ton(dot(n,K)/K.z,M,b)*(1.-(HY<0.?.46:mat==0?.50:.33)*(1.-g))+par*M*(pow(max(0.,dot(r,K)),30.)*.62);}
 c=mix(c,cf,son);c+=(kar(gl_FragCoord.xy+fract(t)*91.)-.5)*(.016*(1.-son)+.004);O=vec4(c,1.);}`;
// g: seslerin girişi (bas, tenor, alto, soprano), h: notaların hızı, i: ışığın oturması, c: uygulamanın açılışı
const KY='../../karsilama-2026-12-23/koro-kayit/',BICIM=[
{ad:'Uzun · 4,8 sn',g:[.80,1.28,1.76,2.77],v:[.20,.62],h:1,i:4.04,m:[2.3,4.1],c:[4.2,4.8],b:[.1,1.1],z:1.10,l:.50,son:9,ses:['koro-ve-piyano','koro-ve-piyano']},
{ad:'Kısa · 1,9 sn',g:[.06,.20,.70,.82],v:[.10,.24],h:2.5,i:1.45,m:[.45,1.35],c:[1.4,1.9],b:[-.22,.62],z:1.06,l:.78,son:3.5,ses:['kisa-koro-piyano','kisa-koro']},
{ad:'En kısa · 1,3 sn',g:[-.30,-.22,.30,.38],v:[.10,.22],h:3.4,i:.95,m:[.1,.82],c:[.85,1.3],b:[-.3,.1],z:1.04,l:.85,son:3.5,ses:['kisa-koro-piyano','kisa-koro']}];
// gündüz: [başlangıç ışığı, bitiş ışığı, duvarın maviliği başta, sonda]
const GUNDUZ=[['Güneşten maviye',[1.10,.99,.86],[1.0,1.0,1.0],0,1],['Baştan mavi',[1.03,1.0,.97],[1.0,1.0,1.0],1,1]];
let bi=1,si=0,gi=0;
const sahne=t=>{const B=BICIM[bi],D=GUNDUZ[gi],u=ara(k(t,...B.m)),q=yum(k(t,0,B.i));return{gi:B.g,isik:D[1].map((a,i)=>m(a,D[2][i],u)),mav:m(D[3],D[4],u),hiz:B.h,v4:B.g.map(g=>ara(k(t,g-B.v[0],g+B.v[1]))),az:m(-2.85,-2.2,q),el:m(.34,.94,q),gobo:m(.1,-.05,q),los:m(B.l,1,ara(k(t,Math.min(.2,B.i*.05),B.i*.88))),anahtar:0,son:0,zoom:m(B.z,1,q),birl:ara(k(t,...B.b))}};
// harf: [genişlik, yükseklik, düşey kayma, eğim, yatay kayma]
const YAZI=[['Hafif',.013,10,3],['Belirgin',.021,13,5],['Dolgun',.030,17,8]].map(([ad,H,r,sis])=>({ad,w:.60,f:'700 100px Comfortaa',s:'Vocalart',mat:1,H,r,sis}));
const KE='#d98a2b',BA='#efbd4e',RENK=[['Kehribar | Bal',KE,BA,0],['Bal | Kehribar',BA,KE,0],['Soldan sağa',KE,BA,1],['Üstten alta',BA,KE,2],['Yalnız Kehribar',KE,KE,0],['Yalnız Bal',BA,BA,0]];let ri=3;
const rgb=h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)/255);
const EN=1024,BOY=348;
const cizyaz=(y,x,ren)=>{ // harfleri tek tek yerleştirir; ren(i) her harfin rengi
x.font=y.f;x.textBaseline='alphabetic';x.lineJoin='round';const s=[...y.s],H=y.harf||[],ls=y.ls||0,en=s.map((c,i)=>(x.measureText(s.slice(0,i+1).join('')).width-x.measureText(s.slice(0,i).join('')).width)*(H[i]?.[0]??1)+ls),T=en.reduce((a,b)=>a+b,0)-ls,o=y.w*EN/T,mx=Math.max(1,...H.map(h=>h[1]||1));x.save();x.translate(EN/2-T*o/2,BOY*.5-14+34*Math.max(1,o*.9)*(mx>1?1.45:1));x.scale(o,o);
if(!y.harf&&!y.ls&&!y.o){x.fillStyle=x.strokeStyle=ren(0);x.fillText(y.s,0,0);if(y.sis){x.lineWidth=y.sis;x.strokeText(y.s,0,0)}}
else{let X=0;s.forEach((c,i)=>{const h=H[i]||[];x.save();x.translate(X+(en[i]-ls)/2+(h[4]||0),h[2]||0);x.rotate((h[3]||0)*Math.PI/180);x.scale(h[0]??1,h[1]??1);x.fillStyle=x.strokeStyle=ren(i);const g=(en[i]-ls)/(h[0]??1);if(y.o&&i===1){x.beginPath();x.ellipse(-1,-27,30,23.5,-.42,0,7);x.fill()}else{x.fillText(c,-g/2,0);if(y.sis){x.lineWidth=y.sis;x.strokeText(c,-g/2,0)}}x.restore();X+=en[i]})}x.restore()};
const tuval=()=>{const c=document.createElement('canvas');c.width=EN;c.height=BOY;return c.getContext('2d',{willReadFrequently:true})};
const uzak=(a,w=EN,h=BOY)=>{ // içeriye doğru Öklid uzaklığı (px)
const I=1e9,g=new Float32Array(w*h);for(let i=0;i<w*h;i++)g[i]=a[i]>.5?I:0;const N=Math.max(w,h),f=new Float32Array(N),q=new Int32Array(N),z=new Float32Array(N+1);const bir=(n,o,s)=>{for(let i=0;i<n;i++)f[i]=g[o+i*s];let j=0;q[0]=0;z[0]=-I;z[1]=I;for(let i=1;i<n;i++){let r;do{const v=q[j];r=(f[i]+i*i-f[v]-v*v)/(2*(i-v))}while(r<=z[j]&&--j>-1);j++;q[j]=i;z[j]=r;z[j+1]=I}j=0;for(let i=0;i<n;i++){while(z[j+1]<i)j++;g[o+i*s]=(i-q[j])**2+f[q[j]]}};for(let x=0;x<w;x++)bir(h,x,w);for(let y=0;y<h;y++)bir(w,y*w,1);return g.map(Math.sqrt)};
const doku=y=>{const x=tuval(),e=tuval();if(y.bant){x.save();x.translate(EN/2,BOY/2);x.rotate(-.045);x.fillStyle='#fff';x.beginPath();const a=378,b=82,u=(s,r)=>{for(let i=0;i<=14;i++)x.lineTo(s*(a+((i*r)%5-2)*3.2),(s>0?-1:1)*(b-i*b/7))};x.moveTo(-a,-b);u(1,7);u(-1,3);x.closePath();x.fill();x.restore();e.save();e.translate(EN/2,BOY/2);e.rotate(-.045);e.translate(-EN/2,-BOY/2);cizyaz(y,e,()=>'#fff');e.restore()}else{cizyaz(y,x,()=>'#fff');if(y.o)cizyaz(y,e,i=>i===1?'#fff':'#0000')}
const M=x.getImageData(0,0,EN,BOY).data,E=e.getImageData(0,0,EN,BOY).data,a=new Float32Array(EN*BOY);for(let i=0;i<a.length;i++)a[i]=M[i*4+3]/255;const u=uzak(a);let h=new Float32Array(a.length);for(let i=0;i<h.length;i++){const q=Math.min(1,Math.max(0,u[i]-.5+a[i]*.5)/(y.o&&E[i*4+3]>99?30:y.r));h[i]=Math.sqrt(1-(1-q)**2)*Math.min(1,a[i]*2)}
for(let n=0;n<(y.r>10?4:2);n++){const g=h.slice();for(let j=1;j<BOY-1;j++)for(let i=1;i<EN-1;i++){const c=j*EN+i;h[c]=(g[c]*4+(g[c-1]+g[c+1]+g[c-EN]+g[c+EN])*2+g[c-EN-1]+g[c-EN+1]+g[c+EN-1]+g[c+EN+1])/16}}
const o=new Float32Array(a.length*4);for(let i=0;i<a.length;i++){o[i*4]=h[i];o[i*4+1]=a[i];o[i*4+2]=E[i*4+3]/255;o[i*4+3]=1}return o};
// gölge kalıpları
const kalip=async nt=>{const N=256,O=new Float32Array(N*3*N*4),ciz1=[x=>{x.drawImage(nt,nt.width*.1265,nt.height*.0975,nt.width*.78,nt.height*.78,0,0,N,N)},
x=>{x.save();x.translate(N*.415,N*.80);x.rotate(-.36);x.beginPath();x.ellipse(0,0,N*.135,N*.092,0,0,7);x.fill();x.restore();x.fillRect(N*.515,N*.10,N*.030,N*.68)},
x=>{x.beginPath();x.moveTo(N*.5,N*.06);x.bezierCurveTo(N*.80,N*.30,N*.74,N*.68,N*.52,N*.90);x.bezierCurveTo(N*.24,N*.70,N*.24,N*.30,N*.5,N*.06);x.fill()},'\u{1D11E}','S','A','T','B','\u{1D122}'];
await Promise.all([document.fonts.load('200px "Noto Music"','\u{1D11E}\u{1D122}'),document.fonts.load('700 100px Comfortaa','SATB')]);
ciz1.forEach((f,i)=>{const c=document.createElement('canvas');c.width=c.height=N;const x=c.getContext('2d',{willReadFrequently:true});if(typeof f==='function')f(x);else{x.font=f.length>1?'200px "Noto Music"':'700 200px Comfortaa';const q=x.measureText(f),h=q.actualBoundingBoxAscent+q.actualBoundingBoxDescent,o=N*.90/h;x.setTransform(o,0,0,o,N/2-o*(q.actualBoundingBoxRight-q.actualBoundingBoxLeft)/2,N*.05+o*q.actualBoundingBoxAscent);if(f.length===1){x.lineWidth=16;x.lineJoin='round';x.strokeText(f,0,0)}x.fillText(f,0,0)}
const A=x.getImageData(0,0,N,N).data,a=new Float32Array(N*N);for(let j=0;j<a.length;j++)a[j]=A[j*4+3]/255;const ic=uzak(a,N,N),di=uzak(a.map(v=>1-v),N,N),g=i>>2,k1=i%4;for(let y=0;y<N;y++)for(let z=0;z<N;z++)O[(y*N*3+g*N+z)*4+k1]=(ic[y*N+z]-di[y*N+z])/N});return O};
const cv=$('c'),gl=cv.getContext('webgl2',{antialias:false,preserveDrawingBuffer:true});let P,Yer={},DOK=[],n=0,yi=0,an=4.95,oyn=false,b0=0,s0=0;
const resim=s=>new Promise((r,x)=>{const i=new Image;i.onload=()=>r(i);i.onerror=x;i.src=s});
const dok=(i,ad,yap,mip)=>{const T=gl.createTexture();gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,T);yap();if(mip)gl.generateMipmap(gl.TEXTURE_2D);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,mip?gl.LINEAR_MIPMAP_LINEAR:gl.LINEAR);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);gl.uniform1i(gl.getUniformLocation(P,ad),i);return T};
const kur=async()=>{P=gl.createProgram();for(const[a,s]of[[gl.VERTEX_SHADER,'#version 300 es\nin vec2 a;void main(){gl_Position=vec4(a,0.,1.);}'],[gl.FRAGMENT_SHADER,FS]]){const o=gl.createShader(a);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(o));gl.attachShader(P,o)}gl.bindAttribLocation(P,0,'a');gl.linkProgram(P);if(!gl.getProgramParameter(P,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(P));gl.useProgram(P);gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);gl.getExtension('OES_texture_float_linear');
const[f,nt,d]=await Promise.all([resim('../img/logo_master.webp'),resim('../img/nota.png'),fetch('../img/derinlik.bin').then(r=>r.arrayBuffer()),...YAZI.map(y=>document.fonts.load(y.f,y.s))]);
dok(0,'F',()=>gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,f),1);dok(1,'D',()=>gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA16F,418,418,0,gl.RGBA,gl.FLOAT,Float32Array.from(new Uint16Array(d),v=>v/65535)));
const K=await kalip(nt);dok(3,'SK',()=>gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA16F,768,256,0,gl.RGBA,gl.FLOAT,K));
DOK=YAZI.map(y=>dok(2,'Y',()=>gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA16F,EN,BOY,0,gl.RGBA,gl.FLOAT,doku(y))));
};
let AYR=2;const ayir=()=>{const x=tuval();x.font=YAZI[0].f;AYR=.5-YAZI[0].w/2+YAZI[0].w*x.measureText('Vocal').width/x.measureText('Vocalart').width};
const L=a=>Yer[a]??=gl.getUniformLocation(P,a);
const ciz=t=>{an=t;const y=YAZI[yi],p={...sahne(t),t,HY:y.H};gl.viewport(0,0,cv.width,cv.height);gl.uniform2f(L('R'),cv.width,cv.height);gl.uniform1i(L('bol'),2);gl.uniform1i(L('mat'),y.mat);gl.uniform3f(L('boya'),...rgb(RENK[ri][1]));gl.uniform3f(L('boya2'),...rgb(RENK[ri][2]||RENK[ri][1]));gl.uniform1f(L('ayrim'),AYR);gl.uniform1i(L('gecis'),RENK[ri][3]);gl.uniform1f(L('parlak'),.6);gl.activeTexture(gl.TEXTURE2);gl.bindTexture(gl.TEXTURE_2D,DOK[yi]);for(const[a,v]of Object.entries(p))Array.isArray(v)?gl['uniform'+v.length+'f'](L(a),...v):gl.uniform1f(L(a),v);gl.drawArrays(gl.TRIANGLES,0,3);const q=ara(k(t,...BICIM[bi].c)),u=-22+q*122,H=$('h').style;H.opacity=q>0?1:0;H.maskImage=H.webkitMaskImage=q>0&&q<1?`linear-gradient(155deg,#000 ${u}%,#0000 ${u+22}%)`:'none'};
const SESLER={};for(const a of['koro-ve-piyano','kisa-koro-piyano','kisa-koro']){SESLER[a]=new Audio(KY+a+'.mp3');SESLER[a].preload='auto'}
const SES=()=>SESLER[BICIM[bi].ses[si]],dinlen=()=>BICIM[bi].c[0]-.01,dur=()=>{oyn=false;for(const a of Object.values(SESLER))a.pause()};
const kare=()=>{if(!oyn)return;const S=SES(),B=BICIM[bi],h=performance.now();let t=s0+(h-b0)/1000;if(!S.error&&!S.ended){const f=S.currentTime-t;if(Math.abs(f)>.12){s0=S.currentTime;b0=h;t=s0}else s0+=f*.06}if(t>=B.son||S.ended){dur();return ciz(dinlen())}if(t<B.c[1]+.1||an<B.c[1])ciz(Math.max(0,t));requestAnimationFrame(kare)};
const isaret=(id,i)=>[...$(id).children].forEach((b,j)=>b.setAttribute('aria-pressed',j===i));
const oynat=async()=>{dur();const S=SES();S.currentTime=0;ciz(0);oyn=true;try{await S.play()}catch{}s0=S.currentTime;b0=performance.now();requestAnimationFrame(kare)};
const bicim=i=>{bi=i;isaret('y',i);},gunduz=i=>{gi=i;isaret('r',i)};
const dugme=(id,ad,f)=>{const b=document.createElement('button');b.type='button';b.textContent=ad;b.title=ad;b.setAttribute('aria-label',ad);b.onclick=f;$(id).append(b)};
dugme('n','▶ Sesle oynat',oynat);BICIM.forEach((B,i)=>dugme('y',B.ad,()=>{bicim(i);oynat()}));GUNDUZ.forEach(([a],i)=>dugme('r',a,()=>{gunduz(i);oynat()}));$('tel').onclick=oynat;
kur().then(()=>{ayir();yi=1;gunduz(1);bicim(1);an=dinlen();new ResizeObserver(()=>{const w=$('tel').clientWidth,p=Math.min(1080,w*devicePixelRatio);$('s').style.transform=`scale(${w/360})`;cv.width=Math.round(p);cv.height=Math.round(p*780/360);ciz(an)}).observe($('tel'));window.PISIR=async()=>{const o=[];for(const[p,ad,w,h]of[[1,'surface',1000,1200],[2,'normals',1000,1200],[3,'material',1000,1200],[4,'glyphs',768,256]]){ciz(1);cv.width=w;cv.height=h;gl.viewport(0,0,w,h);gl.uniform2f(L('R'),w,h);gl.uniform1i(L('pis'),p);gl.drawArrays(gl.TRIANGLES,0,3);const b=await new Promise(r=>cv.toBlob(r,'image/png'));await fetch('http://127.0.0.1:8799/'+ad,{method:'POST',body:await b.arrayBuffer()});o.push(ad+' '+b.size)}gl.uniform1i(L('pis'),0);return o};window.ACILIS={goster(t,b=bi,g=gi){dur();bicim(b);gunduz(g);ciz(t)},oynat,SESLER,dur,BICIM}}).catch(e=>{$('d').textContent='Bu tarayıcı sahneyi çizemedi.';window.HATA=String(e);console.error(e)});}
