flat in int idx;
in vec2 pt;
in vec2 uv;
in vec4 ink;
in vec2 cell;
flat in vec2 fracpos;
flat in vec2 glyphsize;
flat in uint clipid;
layout(location=0) out vec4 color;

float bezdist(vec2 p,vec2 a,vec2 b,vec2 c,out float t) {
    t=.5;
    for(int i=0;i<5;i++) {
        float m=1.-t;
        vec2 q=m*m*a+2.*m*t*b+t*t*c;
        vec2 d=2.*m*(b-a)+2.*t*(c-b);
        t=clamp(t-dot(q-p,d)/(dot(d,d)+1e-5),0.,1.);
    }
    float m=1.-t;
    return length(p-(m*m*a+2.*m*t*b+t*t*c));
}
vec2 bezat(vec2 a,vec2 b,vec2 c,float t) {
    float m=1.-t;
    return m*m*a+2.*m*t*b+t*t*c;
}
float speedint(float x,float d2,float eps) {
    float r=sqrt(x*x+d2);
    float l=d2>eps?d2*sign(x)*log(max((abs(x)+r)/sqrt(d2),1.)):0.;
    return .5*(x*r+l);
}
float arclen(vec2 a,vec2 b,float t) {
    float c2=dot(a,a), a2=dot(b,b);
    if(a2<=1e-4*c2) return t*length(a+.5*t*b);
    float sa=sqrt(a2), u0=dot(a,b)/sa, u1=u0+sa*t;
    float d2=max(c2-u0*u0,0.), eps=1e-10*max(c2,a2);
    return max((speedint(u1,d2,eps)-speedint(u0,d2,eps))/sa,0.);
}
float tfor(vec2 a,vec2 b,float total,float s) {
    if(s<=0. || s>=1. || total<=1e-6) return s;
    float lo=0.,hi=1.,t=s;
    for(int i=0;i<6;i++) {
        float err=arclen(a,b,t)-s*total;
        if(abs(err)<=1e-5*total) return t;
        if(err<0.) lo=t; else hi=t;
        float spd=length(a+t*b);
        float cand=spd>1e-5?t-err/spd:.5*(lo+hi);
        t=cand>lo && cand<hi?cand:.5*(lo+hi);
    }
    return t;
}
float textcov(float a,float l,uint pol) {
    float bg=pol==1u?.94:pol==2u?.06:mix(.94,.06,smoothstep(.1,.5,l));
    float bl=bg<=.04045?bg/12.92:pow((bg+.055)/1.055,2.4);
    float ls=l<=.0031308?l*12.92:1.055*pow(l,1./2.4)-.055;
    float s=mix(bg,ls,a);
    float target=s<=.04045?s/12.92:pow((s+.055)/1.055,2.4);
    return abs(l-bl)<.02?a:clamp((target-bl)/(l-bl),0.,1.);
}
void main() {
    int n=idx*(kind==0?20:kind==1?8:16);
    if(kind==0) {
        vec4 r=v4(n), cr=v4(n+4), radii=half4(n+10), border=half4(n+12);
        vec4 fill=half4(n+14), second=half4(n+16), shadow=half4(n+18);
        uint k=u(n+8), flags=u(n+9);
        float cc=(flags&32u)!=0u?clipcov(flags>>16u,pt):(outside(cr,pt)?0.:1.);
        if(cc<=0.) discard;
        vec2 hs=r.zw*.5, p=pt-r.xy-hs;
        float rad=radius(p,radii), aa=.5/max(scale,1.);
        float d=shapeddist(p,hs,rad,(flags&1u)!=0u);
        float cov=max(max(radii.x,radii.y),max(radii.z,radii.w))<=.01?
            float(all(lessThanEqual(abs(p),hs))):clamp(.5-d/(2.*aa),0.,1.);
        if(k==1u) { color=vec4(0,0,0,cov*cc); return; }
        if(k==4u) {
            vec2 v=p/max(hs,vec2(.0001)); float d2=dot(v,v);
            if(d2>=1.) discard;
            float sigma=shadow.x>.01?shadow.x:.45, a=.5/(sigma*sigma);
            color=fill*clamp((exp(-a*d2)-exp(-a))/max(1.-exp(-a),1e-5),0.,1.)*(1.-d2)*cc;
        } else if(k==5u) {
            float t=shadow.x>.5?(pt.y-r.y)/max(r.w,1.):(pt.x-r.x)/max(r.z,1.);
            float ring=border.x>.01 && shadow.y>.001?
                clamp(shadow.y*clamp(cov-clamp(.5-(d+border.x)/(2.*aa),0.,1.),0.,1.),0.,1.):0.;
            color=(vec4(ring)+mix(fill,second,clamp(t,0.,1.))*max(cov-ring,0.))*cc;
        } else if(k==2u || k==3u) {
            float mr=max(max(radii.x,radii.y),max(radii.z,radii.w));
            vec2 k1=min(vec2(max(mr*1.25,12.)),max(hs*.85,vec2(2)));
            vec2 raw=exp(-max(hs-p,vec2(0))/k1)-exp(-max(hs+p,vec2(0))/k1);
            vec2 normal=raw/sqrt(dot(raw,raw)+.015);
            float top=clamp(-normal.y,0.,1.), bottom=clamp(normal.y,0.,1.);
            float tl=pow(clamp(dot(normal,normalize(vec2(-.65,-.76))),0.,1.),2.1);
            float br=pow(clamp(dot(normal,normalize(vec2(.65,.76))),0.,1.),2.4);
            float ring=clamp(cov-clamp(.5-(d+max(border.x,.5))/(2.*aa),0.,1.),0.,1.);
            vec3 hi=second.a>.001?second.rgb/max(max(second.r,second.g),max(second.b,.001)):vec3(1);
            vec4 base=fill*cov;
            float sheen=exp(-clamp((pt.y-r.y)/max(r.w,1.),0.,1.)*5.2)*shadow.z*cov;
            base.rgb+=hi*sheen; base.a=clamp(base.a+sheen*.4,0.,1.);
            float dir=k==3u?.45+.65*top:.72+.28*top+.14*bottom+shadow.y*(.25*tl+.18*br);
            float fres=exp(-max(-d,0.)/(max(border.y,1.)*.36))*cov*border.z*dir;
            vec4 glow=vec4(hi*fres,clamp(fres*.82,0.,.88));
            base=glow+base*(1.-glow.a);
            float rw=k==3u?.30+.85*top:.45+.55*top+.25*bottom+shadow.x*(.35*tl+.22*br);
            vec4 bc=second*ring*rw;
            if((flags&16u)==0u && border.w>.0005) {
                float prism=border.w*ring*(.35+.65*(tl+br));
                bc.rgb+=vec3(clamp(-normal.x,0.,1.),abs(normal.y)*.5,clamp(normal.x,0.,1.))*prism*.35;
            }
            color=(bc+base*(1.-clamp(bc.a,0.,1.)))*cc;
        } else {
            vec4 sh=vec4(0);
            if(shadow.x>.01 && shadow.w>.001) {
                vec2 sp=p-vec2(0,shadow.y);
                float sig=max(shadow.x*.5,.5), inv=1./(1.41421356*sig);
                float sd=rounddist(sp,hs,rad);
                float a=.5*(1.-erf1(sd*inv));
                if(max(max(radii.x,radii.y),max(radii.z,radii.w))<=.01) {
                    vec2 e=vec2(erf1((hs.x-abs(sp.x))*inv)+erf1((hs.x+abs(sp.x))*inv),
                                erf1((hs.y-abs(sp.y))*inv)+erf1((hs.y+abs(sp.y))*inv));
                    a=.25*e.x*e.y;
                }
                sh.a=clamp(a,0.,1.)*shadow.w;
            }
            float inner=clamp(.5-(d+border.x)/(2.*aa),0.,1.);
            vec4 bc=border.x>.01?second*clamp(cov-inner,0.,1.):vec4(0);
            vec4 q=bc+fill*max(cov-bc.a,0.);
            color=(q+sh*(1.-clamp(q.a,0.,1.)))*cc;
        }
    } else if(kind==1) {
        float cc=clipcov(clipid&0xffffu,pt);
        uint feather=(clipid>>16u)&0x3fffu, slot=clipid&0xffffu;
        if(feather!=0u && slot<16384u) {
            vec4 cr=cliprect(int(slot));
            cc*=clamp(min(pt.y-cr.y,cr.y+cr.w-pt.y)*64./float(feather),0.,1.);
        }
        float cov=texture(atlas,uv).r;
        if(any(greaterThan(fracpos,vec2(0)))) {
            vec2 texel=1./vec2(textureSize(atlas,0));
            vec2 here=step(cell,glyphsize), back=step(vec2(1),cell);
            float c00=cov*here.x*here.y;
            float c10=texture(atlas,uv-vec2(texel.x,0)).r*back.x*here.y;
            float c01=texture(atlas,uv-vec2(0,texel.y)).r*here.x*back.y;
            float c11=texture(atlas,uv-texel).r*back.x*back.y;
            cov=mix(mix(c00,c10,fracpos.x),mix(c01,c11,fracpos.x),fracpos.y);
        }
        float lum=dot(ink.rgb/max(ink.a,1e-6),vec3(.2126,.7152,.0722));
        color=ink*textcov(cov,lum,clipid>>30u)*cc;
    } else if(kind==2) {
        vec4 c=v4(n), e=v4(n+4), arc=half4(n+8), col=half4(n+10);
        uint ix=u(n+12), flags=u(n+14), shape=u(n+15);
        float cc=clipcov(ix,pt), t, d;
        if(shape==2u) {
            vec2 v=pt-c.xy; d=abs(length(v)-e.x);
            float sw=c.w-c.z, rel=atan(v.y,v.x)-c.z;
            rel=mod(rel,6.2831853);
            if(sw<0.) rel=rel==0.?0.:rel-6.2831853;
            t=sw==0.?0.:rel/sw;
        } else d=bezdist(pt,c.xy,c.zw,e.xy,t);
        float start=arc.x, end=arc.y;
        vec2 ba=c.zw-c.xy, bb=c.xy-2.*c.zw+e.xy;
        float total=0.;
        bool bylen=shape!=2u && (start>0. || end<1. || arc.z>.01 || (flags&16u)!=0u)
            && dot(bb,bb)>1e-4*dot(ba,ba);
        if(bylen) {
            total=arclen(ba,bb,1.);
            if(total>1e-6) t=clamp(arclen(ba,bb,t)/total,0.,1.); else bylen=false;
        }
        if(t<start || t>end) {
            if((flags&1u)==0u) discard;
            vec2 a,b;
            if(shape==2u) {
                float x=c.z+(c.w-c.z)*start,y=c.z+(c.w-c.z)*end;
                a=c.xy+e.x*vec2(cos(x),sin(x)); b=c.xy+e.x*vec2(cos(y),sin(y));
            } else {
                a=bezat(c.xy,c.zw,e.xy,bylen?tfor(ba,bb,total,start):start);
                b=bezat(c.xy,c.zw,e.xy,bylen?tfor(ba,bb,total,end):end);
            }
            float da=length(pt-a), db=length(pt-b); d=min(da,db); t=da<db?start:end;
        }
        float aa=.75/max(scale,1.);
        float cov=clamp((e.z+.5*aa-d)/aa,0.,1.)*cc;
        float fade=arc.z>.01?clamp((t-start)*max(e.w*scale,.001)/arc.z,0.,1.):1.;
        fade*=fade;
        if((flags&16u)!=0u && arc.w>.01 && fract(t*e.w/arc.w)>float(u(n+13))/255.) discard;
        color=col*cov*fade;
    } else if(kind==3) {
        uint flags=u(n+15);
        float cc=(flags&32u)!=0u?clipcov(flags>>16u,pt):(outside(v4(n+4),pt)?0.:1.);
        vec4 c=texture(picture,uv); color=vec4(c.rgb*c.a,c.a)*half4(n+12)*cc;
    } else color=ink*clipcov(clipid,pt);
    if(color.a<=.0005) discard;
}
