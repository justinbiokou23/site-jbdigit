import Metal
import simd
import AppKit
// Studio photo virtuel : lumière calculée rayon par rayon (path tracing) sur la carte graphique du Mac.
typealias V = SIMD3<Float>
typealias M4 = simd_float4x4
struct Mat { var a = SIMD4<Float>(0.8, 0.8, 0.8, 0.5)   // couleur, rugosité
  var b = SIMD4<Float>(0, 0, 0, 0)                      // lumière émise, métal
  var c = SIMD4<Float>(0.5, 0.5, 0.5, 1)                // 2e couleur, échelle du motif
  var d = SIMD4<Float>(0, 1.5, 1, 0)                    // transparence, indice, reflet, relief
  var i = SIMD4<Int32>(-1, 0, 0, 0) }                   // texture, motif, texture lumineuse, libre
struct Lampe { var p: SIMD4<Float>, u: SIMD4<Float>, v: SIMD4<Float>, e: SIMD4<Float> }
struct Param { var oeil = SIMD4<Float>(), dx = SIMD4<Float>(), dy = SIMD4<Float>(), dz = SIMD4<Float>(); var soleilD = SIMD4<Float>(0, 1, 0, 0.02), soleilE = SIMD4<Float>(), cielH = SIMD4<Float>(), cielB = SIMD4<Float>(); var n = SIMD4<UInt32>() }
let msl = """
#include <metal_stdlib>
#include <metal_raytracing>
using namespace metal; using namespace raytracing;
struct Mat { float4 a,b,c,d; int4 i; };
struct Lampe { float4 p,u,v,e; };
struct Param { float4 oeil,dx,dy,dz,soleilD,soleilE,cielH,cielB; uint4 n; };
struct Som { packed_float3 n; packed_float3 l; packed_float2 t; };
static uint pcg(thread uint& s){ s = s*747796405u + 2891336453u; uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u; return (w >> 22u) ^ w; }
static float rnd(thread uint& s){ return float(pcg(s) >> 8) / 16777216.0; }
static float h3(float3 p){ p = fract(p*0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x+p.y)*p.z); }
static float vn(float3 p){ float3 i=floor(p), f=fract(p); f=f*f*(3-2*f); return mix(mix(mix(h3(i),h3(i+float3(1,0,0)),f.x),mix(h3(i+float3(0,1,0)),h3(i+float3(1,1,0)),f.x),f.y),mix(mix(h3(i+float3(0,0,1)),h3(i+float3(1,0,1)),f.x),mix(h3(i+float3(0,1,1)),h3(i+float3(1,1,1)),f.x),f.y),f.z); }
static float fbm(float3 p,int o){ float s=0,a=0.5; for(int k=0;k<o;k++){ s+=a*vn(p); p=p*2.03+17.1; a*=0.5; } return s; }
// motif : x = mélange des 2 couleurs, y = relief, z = variation de rugosité
static float3 motif(int k,float3 p){
  if(k==1){ float g=fbm(p*0.05,4), f=fbm(p*float3(0.5,0.8,0.5),4); return float3(smoothstep(0.35,0.7,g)*0.6, f*0.045+vn(p*7)*0.006, 0); }              // enduit lisse
  if(k==2){ float g=fbm(p*0.12+fbm(p*0.05,3)*3,6), f=vn(p*7); float t=smoothstep(0.83,0.93,vn(p*3.1)*0.6+vn(p*7.3+4)*0.42); return float3(clamp(g*1.35-0.2+f*0.10+t*0.22,0.,1.), g*0.05+f*0.008-t*0.022, 0.1*g); }   // béton
  if(k==3){ float3 q=float3(p.x*0.035,p.y,p.z); float w=fbm(q*float3(1.5,0.35,0.35),4)*7; float r=sin((q.z*0.9+q.y*0.7)*1.5+w*2.2)*0.5+0.5; float g=fbm(float3(p.x*0.35,p.y*9,p.z*9),4); return float3(clamp(r*0.55+g*0.65-0.1,0.,1.), g*0.035, g*0.18-0.05); }  // bois
  if(k==4){ float2 q=p.xz*3.2; float n=fbm(p*float3(1.3,1,1.3),3); float a=abs(sin(q.x*3.14159+n)), b=abs(sin(q.y*3.14159+n)); float c=fmod(floor(q.x)+floor(q.y),2.0)==0?a:b; return float3(clamp(0.45*(1-c)+0.6*fbm(p*float3(5,1,0.6),3),0.,1.), c*0.055+fbm(p*9,2)*0.02, 0); }      // lin
  if(k==5){ float f=fbm(p*float3(3,3,3),4); return float3(clamp((f-0.35)*1.6,0.,1.), f*0.012+vn(p*14)*0.003, 0); }                      // papier, carton
  if(k==6){ float f=fbm(float3(p.x*0.4,p.y*40,p.z*40),3); return float3(f*0.4, f*0.0016, f*0.12); }                                     // métal brossé
  if(k==7){ float3 q=p*0.09; float w=fbm(q*2,5)*4; float v=abs(sin(q.x*3+q.y*2+q.z*3.5+w*1.6)); float t=pow(1-v,14)+0.45*pow(1-abs(sin(q.x*7-q.z*5+w*2.6)),22); return float3(clamp(t*0.75+fbm(p*0.12,4)*0.35-0.08,0.,1.),0,0); } // marbre
  if(k==8){ float f=fbm(p*2.2,5); return float3(f, f*0.16, 0.1*f); }                                                                    // pierre, plâtre brut
  if(k==9){ float f=vn(p*9)*0.6+vn(p*19)*0.4; return float3(clamp(f,0.,1.), f*0.03, 0); }                                               // cuir fin, plastique grainé
  return float3(0); }
static void base(float3 n, thread float3& t, thread float3& b){ float s=n.z>=0?1.0:-1.0, a=-1/(s+n.z), c=n.x*n.y*a; t=float3(1+s*n.x*n.x*a,s*c,-s*n.x); b=float3(c,s+n.y*n.y*a,-n.y); }
static float Dg(float nh,float a){ float d=nh*nh*(a*a-1)+1; return a*a/(M_PI_F*d*d); }
static float G1(float nv,float a){ return 2*nv/(nv+sqrt(a*a+(1-a*a)*nv*nv)); }
static float3 ciel(constant Param& P,float3 d){ float c=-d.x+0.30*d.z; float f=0.62+0.62*smoothstep(-0.55,0.5,c)+0.75*smoothstep(0.10,0.17,c)*smoothstep(0.62,0.52,c)*smoothstep(0.12,0.22,d.y); return f*mix(P.cielB.xyz,P.cielH.xyz,smoothstep(-0.25,0.9,d.y)); }
static float lampe(constant Lampe& L,float3 o,float3 d,thread float& cosL){ float3 n=normalize(cross(L.u.xyz,L.v.xyz)); float dn=dot(d,n); cosL=-dn; if(dn>=-1e-4) return -1; float t=dot(L.p.xyz-o,n)/dn; if(t<1e-3) return -1; float3 q=o+d*t-L.p.xyz; if(abs(dot(q,L.u.xyz))>dot(L.u.xyz,L.u.xyz)||abs(dot(q,L.v.xyz))>dot(L.v.xyz,L.v.xyz)) return -1; return t; }
kernel void trace(uint2 id [[thread_position_in_grid]], constant Param& P [[buffer(0)]], primitive_acceleration_structure as [[buffer(1)]], device float4* acc [[buffer(2)]], device const Som* som [[buffer(3)]], device const int* mi [[buffer(4)]], constant Mat* mats [[buffer(5)]], constant Lampe* lps [[buffer(6)]], device const packed_float3* pos [[buffer(7)]], device float4* gA [[buffer(8)]], device float4* gN [[buffer(9)]], array<texture2d<float>,24> tx [[texture(0)]]) {
  uint W=P.n.x,H=P.n.y,NL=P.n.w&0xff; uint rs=id.x*1973u+id.y*9277u*7u+P.n.z*26699u+1u; pcg(rs); rs^=id.y*65537u+P.n.z*7919u; pcg(rs);
  constexpr sampler sm(filter::linear,address::clamp_to_edge,mip_filter::linear);
  intersector<triangle_data> it; it.assume_geometry_type(geometry_type::triangle); it.force_opacity(forced_opacity::opaque);
  float3 tot=0; float4 sA=0,sN=0;
  for(uint sp=0;sp<P.cielH.w;sp++){
    // filtre de pixel doux + objectif avec vraie profondeur de champ
    float r1=rnd(rs)*2,r2=rnd(rs)*2; float jx=r1<1?sqrt(r1)-1:1-sqrt(2-r1), jy=r2<1?sqrt(r2)-1:1-sqrt(2-r2);
    float2 q=float2((id.x+0.5+jx)/W*2-1,1-(id.y+0.5+jy)/H*2); float3 d=normalize(P.dz.xyz+q.x*P.dx.xyz+q.y*P.dy.xyz), o=P.oeil.xyz;
    if(P.oeil.w>0){ float3 f=o+d*(P.dx.w/dot(d,P.dz.xyz)); float r=sqrt(rnd(rs))*P.oeil.w,a=6.2831853*rnd(rs); o+=normalize(P.dx.xyz)*r*cos(a)+normalize(P.dy.xyz)*r*sin(a); d=normalize(f-o); }
    float3 T=1,L=0; float pdf=0; bool spec=true;
    for(int b=0;b<9;b++){
      ray r(o,d,0.0008,1e5); auto h=it.intersect(r,as); float td=h.type==intersection_type::none?1e9:h.distance;
      if(b>0) for(uint k=0;k<NL;k++){ float cl; float t=lampe(lps[k],o,d,cl); if(t>0&&t<td){ float A=4*length(cross(lps[k].u.xyz,lps[k].v.xyz)); float pl=t*t/(cl*A)/float(NL+1); float w=spec?1:pdf*pdf/(pdf*pdf+pl*pl); L+=min(T*lps[k].e.xyz*w,float3(b>1?12:60)); } }
      if(h.type==intersection_type::none){ if(b==0) sA+=float4(1,1,1,1); L+=T*ciel(P,d); break; }
      uint pi=h.primitive_id; float2 bc=h.triangle_barycentric_coord; float3 w3=float3(1-bc.x-bc.y,bc.x,bc.y);
      device const Som& A=som[pi*3]; device const Som& B=som[pi*3+1]; device const Som& C=som[pi*3+2];
      float3 p0=pos[pi*3],p1=pos[pi*3+1],p2=pos[pi*3+2]; float3 e1=p1-p0,e2=p2-p0; float3 ng=normalize(cross(e1,e2));
      float3 n=normalize(float3(A.n)*w3.x+float3(B.n)*w3.y+float3(C.n)*w3.z); float2 uv=float2(A.t)*w3.x+float2(B.t)*w3.y+float2(C.t)*w3.z; float3 lc=float3(A.l)*w3.x+float3(B.l)*w3.y+float3(C.l)*w3.z;
      constant Mat& m=mats[mi[pi]]; float3 v=-d; bool dedans=dot(ng,v)<0; if(dedans) ng=-ng; if(dot(n,ng)<0) n=-n;
      float3 x=o+d*td; float3 alb=m.a.xyz; float ru=m.a.w;
      if(m.i.y>0){ float3 u=lc*m.c.w+m.b.xyz*0; float3 mo=motif(m.i.y,u); alb=mix(alb,m.c.xyz,mo.x); ru=clamp(ru+mo.z,0.02,1.);
        if(m.d.w>0){ float3 t,bb; base(n,t,bb); float3 l1=float3(B.l)-float3(A.l),l2=float3(C.l)-float3(A.l); float d11=dot(e1,e1),d12=dot(e1,e2),d22=dot(e2,e2),de=d11*d22-d12*d12; float ep=0.012/m.c.w;
          if(abs(de)>1e-14){ float2 g; for(int k=0;k<2;k++){ float3 dv=k==0?t:bb; float a1=dot(dv,e1),a2=dot(dv,e2); float s=(d22*a1-d12*a2)/de,q2=(d11*a2-d12*a1)/de; g[k]=(motif(m.i.y,u+(l1*s+l2*q2)*ep*m.c.w).y-mo.y)/(ep*m.c.w); } n=normalize(n-(t*g.x+bb*g.y)*m.d.w); if(dot(n,v)<0.02) n=normalize(n+v*(0.03-dot(n,v))); } } }
      float3 ge=1;
      if(m.i.x>=0){ float lod=max(0.,log2(max(1e-6,(b==0?td:td*3)*0.0005*P.dy.w)) ); float4 c=tx[m.i.x].sample(sm,uv,level(b==0?0:min(4.,lod))); float3 cl=c.xyz; if(m.i.z==1){ L+=T*cl*m.b.xyz; alb=float3(0.012); ge=cl; } else alb=mix(alb,cl*(m.i.z==2?alb:float3(1)),c.w); }
      else if(m.b.x+m.b.y+m.b.z>0) L+=T*m.b.xyz;
      if(b==0){ sA+=float4(m.i.z==1?ge:alb,1); sN+=float4(n,min(td,1e4)); } float me=m.b.w, al=max(0.0015,ru*ru); float nv=max(1e-3,dot(n,v));
      if(m.d.x>0){ // verre : réflexion + réfraction
        float eta=dedans?m.d.y:1/m.d.y; float3 hN=n; if(ru>0.02){ float u1=rnd(rs),u2=rnd(rs); float ct=sqrt((1-u1)/(1+(al*al-1)*u1)),st=sqrt(1-ct*ct); float3 t,bb; base(n,t,bb); hN=normalize(t*st*cos(6.28318*u2)+bb*st*sin(6.28318*u2)+n*ct); }
        float c=dot(hN,v); float k=1-eta*eta*(1-c*c); float F=1; if(k>0){ float ct=sqrt(k); float rs1=(eta*c-ct)/(eta*c+ct),rp=(c-eta*ct)/(c+eta*ct)*1.0; rp=(eta*ct-c)/(eta*ct+c); F=0.5*(rs1*rs1+rp*rp); }
        if(m.i.w==1){ F=min(1.,2*F/(1+F)); if(rnd(rs)<F){ d=reflect(d,hN); o=x+ng*0.001; } else { T*=alb; o=x-ng*0.001; } spec=true; continue; }   // vitre mince
        if(dedans) T*=exp(-(1-alb)*td*m.d.w); if(rnd(rs)<F){ d=reflect(d,hN); o=x+ng*0.001; } else { d=normalize(eta*d+(eta*c-sqrt(k))*hN); o=x-ng*0.001; } spec=true; continue; }
      float3 f0=mix(float3(0.04*m.d.z),alb,me); float3 dif=alb*(1-me);
      // éclairage direct
      { uint k=min(NL,uint(rnd(rs)*(NL+1))); float3 ld; float dist=1e5; float3 Le=0; float pl=0; bool sun=k==NL;
        if(sun){ float3 t,bb; float3 sd=P.soleilD.xyz; base(sd,t,bb); float rr=sqrt(rnd(rs))*P.soleilD.w,a=6.28318*rnd(rs); ld=normalize(sd+t*rr*cos(a)+bb*rr*sin(a)); Le=P.soleilE.xyz*(NL+1); pl=1; }
        else { constant Lampe& q3=lps[k]; float3 y=q3.p.xyz+q3.u.xyz*(rnd(rs)*2-1)+q3.v.xyz*(rnd(rs)*2-1); float3 dd=y-x; dist=length(dd); ld=dd/dist; float cl=-dot(ld,normalize(cross(q3.u.xyz,q3.v.xyz))); float Ar=4*length(cross(q3.u.xyz,q3.v.xyz)); if(cl>1e-4){ pl=dist*dist/(cl*Ar)/float(NL+1); Le=q3.e.xyz/pl; } }
        float nl=dot(n,ld); if(nl>0&&dot(ng,ld)>0&&Le.x+Le.y+Le.z>0){ float3 vis=1; float3 so=x+ng*0.0015; float rest=dist*0.9999;
          for(int g=0;g<6;g++){ ray sr(so,ld,0.0008,rest); auto sh=it.intersect(sr,as); if(sh.type==intersection_type::none) break; constant Mat& sm2=mats[mi[sh.primitive_id]]; if(sm2.d.x<=0||g==5){ vis=0; break; } vis*=mix(float3(1),sm2.a.xyz,0.5)*0.93; so+=ld*(sh.distance+0.001); rest-=sh.distance+0.001; if(rest<=0) break; }
          if(vis.x+vis.y+vis.z>0){ float3 hv=normalize(ld+v); float nh=max(0.,dot(n,hv)),vh=max(0.,dot(v,hv)); float3 F=f0+(1-f0)*pow(1-vh,5.); float D=Dg(nh,al),Gg=G1(nv,al)*G1(nl,al); float3 f=dif*(1-F)*M_1_PI_F+F*D*Gg/(4*nv*nl);
            float ps=clamp(max(F.x,max(F.y,F.z))+me,0.1,0.95); float pb=(1-ps)*nl*M_1_PI_F+ps*G1(nv,al)*D/(4*nv); float w=sun?1:pl*pl/(pl*pl+pb*pb); if(sun&&al<0.002) f=dif*M_1_PI_F; float3 ct=T*f*nl*Le*vis*w; L+=min(ct,float3(b>0?10:80)); } } }
      // rebond
      float3 Fv=f0+(1-f0)*pow(1-nv,5.); float ps=clamp(max(Fv.x,max(Fv.y,Fv.z))+me,0.1,0.95); float3 t,bb; base(n,t,bb); float3 nd; float u1=rnd(rs),u2=rnd(rs);
      if(rnd(rs)<ps){ float3 ve=normalize(float3(al*dot(v,t),al*dot(v,bb),nv)); float l2=ve.x*ve.x+ve.y*ve.y; float3 t1=l2>0?float3(-ve.y,ve.x,0)/sqrt(l2):float3(1,0,0),t2=cross(ve,t1); float r3=sqrt(u1),ph=6.28318*u2; float a1=r3*cos(ph),a2=r3*sin(ph),s=0.5*(1+ve.z); a2=(1-s)*sqrt(1-a1*a1)+s*a2; float3 nn=a1*t1+a2*t2+sqrt(max(0.,1-a1*a1-a2*a2))*ve; float3 hh=normalize(float3(al*nn.x,al*nn.y,max(0.,nn.z))); float3 hw=t*hh.x+bb*hh.y+n*hh.z; nd=reflect(-v,hw); }
      else { float rr=sqrt(u1),ph=6.28318*u2; nd=normalize(t*rr*cos(ph)+bb*rr*sin(ph)+n*sqrt(1-u1)); }
      float nl=dot(n,nd); if(nl<=0||dot(ng,nd)<=0) break; float3 hv=normalize(nd+v); float nh=max(0.,dot(n,hv)),vh=max(0.,dot(v,hv)); float3 F=f0+(1-f0)*pow(1-vh,5.); float D=Dg(nh,al); float3 f=dif*(1-F)*M_1_PI_F+F*D*G1(nv,al)*G1(nl,al)/(4*nv*nl); float ps2=clamp(max(F.x,max(F.y,F.z))+me,0.1,0.95); pdf=(1-ps)*nl*M_1_PI_F+ps*G1(nv,al)*D/(4*nv); (void)ps2;
      if(pdf<=0) break; T*=f*nl/pdf; spec=false; o=x+ng*0.001; d=nd; if(b>2){ float pr=min(0.95,max(T.x,max(T.y,T.z))); if(rnd(rs)>pr) break; T/=pr; } }
    if(!any(isnan(L))&&!any(isinf(L))) tot+=min(L,float3(60)); }
  acc[id.y*W+id.x]+=float4(tot,P.cielH.w); gA[id.y*W+id.x]+=sA; gN[id.y*W+id.x]+=sN; }
struct Net { uint4 n; float4 k; };
kernel void lisse(uint2 id [[thread_position_in_grid]], constant Net& P [[buffer(0)]], device const float4* a [[buffer(1)]], device float4* o [[buffer(2)]], device const float4* gA [[buffer(3)]], device const float4* gN [[buffer(4)]]) {
  int W=P.n.x,H=P.n.y,st=P.n.z; uint i=id.y*W+id.x; float4 c=a[i]; float3 A=gA[i].xyz/max(1.,gA[i].w); float4 N=gN[i]/max(1.,gA[i].w); float lc=dot(c.xyz,float3(.2126,.7152,.0722)); float3 s=0; float ws=0;
  for(int y=-2;y<=2;y++) for(int x=-2;x<=2;x++){ int2 q=int2(id)+int2(x,y)*st; if(q.x<0||q.y<0||q.x>=W||q.y>=H) continue; uint j=q.y*W+q.x; float4 d=a[j]; float3 B=gA[j].xyz/max(1.,gA[j].w); float4 M=gN[j]/max(1.,gA[j].w); float ld=dot(d.xyz,float3(.2126,.7152,.0722));
    float w=exp(-(x*x+y*y)*0.35); float3 dn=N.xyz-M.xyz,da=A-B; w*=exp(-dot(dn,dn)*P.k.y)*exp(-dot(da,da)*P.k.z)*exp(-abs(N.w-M.w)/(max(1.,N.w)*0.02*st)); float r=(ld-lc)/(P.k.x*(lc+0.02)); w*=exp(-r*r); s+=d.xyz*w; ws+=w; }
  o[i]=float4(s/ws,1); }
"""
final class Traceur { let dev = MTLCreateSystemDefaultDevice()!; let q: MTLCommandQueue; let pipe: MTLComputePipelineState, lis: MTLComputePipelineState
  init() { q = dev.makeCommandQueue()!; let o = MTLCompileOptions(); o.languageVersion = .version3_0; do { let l = try dev.makeLibrary(source: msl, options: o); pipe = try dev.makeComputePipelineState(function: l.makeFunction(name: "trace")!); lis = try dev.makeComputePipelineState(function: l.makeFunction(name: "lisse")!) } catch { print(error); exit(1) } }
  func texture(_ i: CGImage) -> MTLTexture { let w = i.width, h = i.height; let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm_srgb, width: w, height: h, mipmapped: true); let t = dev.makeTexture(descriptor: d)!
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.draw(i, in: CGRect(x: 0, y: 0, width: w, height: h)); t.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: c.data!, bytesPerRow: w * 4)
    let cb = q.makeCommandBuffer()!; let e = cb.makeBlitCommandEncoder()!; e.generateMipmaps(for: t); e.endEncoding(); cb.commit(); cb.waitUntilCompleted(); return t }
  func rend(_ s: Plateau, _ W: Int, _ H: Int, spp: Int) -> [SIMD4<Float>] {
    let pb = dev.makeBuffer(bytes: s.P, length: s.P.count * 4, options: .storageModeShared)!
    let g = MTLAccelerationStructureTriangleGeometryDescriptor(); g.vertexBuffer = pb; g.vertexStride = 12; g.vertexFormat = .float3; g.triangleCount = s.P.count / 9; g.opaque = true
    let ad = MTLPrimitiveAccelerationStructureDescriptor(); ad.geometryDescriptors = [g]; let sz = dev.accelerationStructureSizes(descriptor: ad); let acs = dev.makeAccelerationStructure(size: sz.accelerationStructureSize)!, scr = dev.makeBuffer(length: max(16, sz.buildScratchBufferSize), options: .storageModePrivate)!
    var cb = q.makeCommandBuffer()!; let ae = cb.makeAccelerationStructureCommandEncoder()!; ae.build(accelerationStructure: acs, descriptor: ad, scratchBuffer: scr, scratchBufferOffset: 0); ae.endEncoding(); cb.commit(); cb.waitUntilCompleted()
    let sb = dev.makeBuffer(bytes: s.S, length: s.S.count * 4, options: .storageModeShared)!, mb = dev.makeBuffer(bytes: s.mi, length: s.mi.count * 4, options: .storageModeShared)!; let lamps = s.lampes.isEmpty ? [Lampe(p: .zero, u: .zero, v: .zero, e: .zero)] : s.lampes
    let mt = dev.makeBuffer(bytes: s.mats, length: s.mats.count * MemoryLayout<Mat>.stride, options: .storageModeShared)!, lb = dev.makeBuffer(bytes: lamps, length: lamps.count * MemoryLayout<Lampe>.stride, options: .storageModeShared)!
    let ac = dev.makeBuffer(length: W * H * 16, options: .storageModeShared)!; memset(ac.contents(), 0, W * H * 16); let ga = dev.makeBuffer(length: W * H * 16, options: .storageModeShared)!, gn = dev.makeBuffer(length: W * H * 16, options: .storageModeShared)!; memset(ga.contents(), 0, W * H * 16); memset(gn.contents(), 0, W * H * 16); let vide = texture(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!); let tx = (0..<24).map { $0 < s.tex.count ? texture(s.tex[$0]) : vide }
    var p = Param(); let f = simd_normalize(s.vise - s.oeil), r = simd_normalize(simd_cross(f, V(0, 1, 0))), u = simd_cross(r, f); let th = tan(s.angle * .pi / 360); p.oeil = SIMD4(s.oeil, s.diaph); p.dz = SIMD4(f, 0); p.dy = SIMD4(u * th, 1); p.dx = SIMD4(r * th * Float(W) / Float(H), s.net ?? simd_length(s.vise - s.oeil))
    p.soleilD = SIMD4(simd_normalize(s.soleil), s.soleilR); p.soleilE = SIMD4(s.soleilE, 0); let lot = 4; p.cielH = SIMD4(s.cielH, Float(lot)); p.cielB = SIMD4(s.cielB, 0)
    for k in 0..<max(1, spp / lot) { p.n = SIMD4(UInt32(W), UInt32(H), UInt32(k + 1), UInt32(s.lampes.count)); cb = q.makeCommandBuffer()!; let e = cb.makeComputeCommandEncoder()!; e.setComputePipelineState(pipe); e.setBytes(&p, length: MemoryLayout<Param>.stride, index: 0); e.setAccelerationStructure(acs, bufferIndex: 1); e.setBuffer(ac, offset: 0, index: 2); e.setBuffer(sb, offset: 0, index: 3); e.setBuffer(mb, offset: 0, index: 4); e.setBuffer(mt, offset: 0, index: 5); e.setBuffer(lb, offset: 0, index: 6); e.setBuffer(pb, offset: 0, index: 7); e.setBuffer(ga, offset: 0, index: 8); e.setBuffer(gn, offset: 0, index: 9); e.setTextures(tx, range: 0..<24)
      e.dispatchThreads(MTLSize(width: W, height: H, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1)); e.endEncoding(); cb.commit(); if k % 3 == 2 || k == spp / lot - 1 { cb.waitUntilCompleted(); if let er = cb.error { print("GPU", er); exit(1) } } }
    cb.waitUntilCompleted(); let n = W * H, c = ac.contents().bindMemory(to: SIMD4<Float>.self, capacity: n), g2 = ga.contents().bindMemory(to: SIMD4<Float>.self, capacity: n)
    // débruitage : on sépare la lumière de la matière, on lisse la lumière, on remet la matière
    func al(_ i: Int) -> SIMD4<Float> { let q = g2[i] / max(1, g2[i].w); return SIMD4(max(q.x, 0.02), max(q.y, 0.02), max(q.z, 0.02), 1) }
    for i in 0..<n { var v = c[i] / max(1, c[i].w); v = v / al(i); v.w = 1; c[i] = v }
    var x = ac, y = dev.makeBuffer(length: n * 16, options: .storageModeShared)!; let force = 0.55 * sqrt(128 / Float(spp))
    for st in [1, 2, 4] as [UInt32] { struct Net { var n: SIMD4<UInt32>; var k: SIMD4<Float> }; var p = Net(n: SIMD4(UInt32(W), UInt32(H), st, 0), k: SIMD4(max(0.05, force) / Float(st), 60, 220, 0)); let cb = q.makeCommandBuffer()!; let e = cb.makeComputeCommandEncoder()!; e.setComputePipelineState(lis); e.setBytes(&p, length: 32, index: 0); e.setBuffer(x, offset: 0, index: 1); e.setBuffer(y, offset: 0, index: 2); e.setBuffer(ga, offset: 0, index: 3); e.setBuffer(gn, offset: 0, index: 4); e.dispatchThreads(MTLSize(width: W, height: H, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1)); e.endEncoding(); cb.commit(); cb.waitUntilCompleted(); swap(&x, &y) }
    let fin = x.contents().bindMemory(to: SIMD4<Float>.self, capacity: n); return (0..<n).map { i in var v = fin[i] * al(i); v.w = 1; return v } }
  // développement : exposition, courbe douce de pellicule, léger grain
  func developpe(_ a: [SIMD4<Float>], _ W: Int, _ H: Int, expo: Float, chaleur: Float, contraste: Float) -> CGImage { var d = [UInt8](repeating: 255, count: W * H * 4)
    let bal = V(1 + 0.05 * chaleur, 1, 1 - 0.07 * chaleur)
    d.withUnsafeMutableBufferPointer { b in let bp = UncheckedSendableBox(b.baseAddress!); a.withUnsafeBufferPointer { ap in let sp = UncheckedSendableBox(UnsafeMutablePointer(mutating: ap.baseAddress!)); DispatchQueue.concurrentPerform(iterations: H) { y in var g = UInt32(y &* 7919 &+ 13)
      for x in 0..<W { let v = sp.v[y * W + x]; var c = V(v.x, v.y, v.z) / max(1, v.w) * expo * bal; c = max(c, V(repeating: 0)); let l = simd_dot(c, V(0.2126, 0.7152, 0.0722)); let w: Float = 3.2; let lt = l * (1 + l / (w * w)) / (1 + l * 0.72); c *= l > 1e-6 ? lt / l : 1
        let hi = max(c.x, c.y, c.z); if hi > 1 { let m = simd_dot(c, V(0.2126, 0.7152, 0.0722)); let k = min(1, max(0, (hi - 1) / max(1e-4, hi - m))); c = c + (V(repeating: min(1, m)) - c) * k }
        g = g &* 1664525 &+ 1013904223; let gr = (Float(g >> 16) / 65536 - 0.5) * 0.011
        for k in 0..<3 { var s = min(1, max(0, c[k])); s = s <= 0.0031308 ? 12.92 * s : 1.055 * pow(s, 1 / 2.4) - 0.055; let sc = s * s * (3 - 2 * s); s = s + (sc - s) * contraste + gr; bp.v[(y * W + x) * 4 + k] = UInt8(min(255, max(0, s * 255 + 0.5))) } } } } }
    return CGContext(data: &d, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.makeImage()! } }
struct UncheckedSendableBox<T>: @unchecked Sendable { let v: UnsafeMutablePointer<T>; init(_ v: UnsafeMutablePointer<T>) { self.v = v } }
