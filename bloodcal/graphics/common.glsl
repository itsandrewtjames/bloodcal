#version 310 es
precision highp float;
precision highp int;
precision highp sampler2D;
layout(std430, binding=0) readonly buffer Instances { uint words[]; };
layout(std430, binding=1) readonly buffer Clips { uint cw[]; };
uniform vec2 viewport;
uniform float scale;
uniform int first;
uniform int kind;
uniform sampler2D atlas;
uniform sampler2D picture;
uint u(int i) { return words[i]; }
float f(int i) { return uintBitsToFloat(u(i)); }
vec2 v2(int i) { return vec2(f(i), f(i+1)); }
vec4 v4(int i) { return vec4(v2(i), v2(i+2)); }
vec4 half4(int i) { return vec4(unpackHalf2x16(u(i)), unpackHalf2x16(u(i+1))); }
vec4 cliprect(int i) { int n=i*8; return vec4(uintBitsToFloat(cw[n]),uintBitsToFloat(cw[n+1]),uintBitsToFloat(cw[n+2]),uintBitsToFloat(cw[n+3])); }
vec4 cliprad(int i) { int n=i*8+4; return vec4(uintBitsToFloat(cw[n]),uintBitsToFloat(cw[n+1]),uintBitsToFloat(cw[n+2]),uintBitsToFloat(cw[n+3])); }
bool outside(vec4 r, vec2 p) { return any(notEqual(r,vec4(0))) && (any(lessThanEqual(r.zw,vec2(0))) || any(lessThan(p,r.xy)) || any(greaterThan(p,r.xy+r.zw))); }
float rounddist(vec2 p, vec2 halfsz, float rad) {
    rad=clamp(rad,0.,min(halfsz.x,halfsz.y));
    vec2 q=abs(p)-halfsz+rad;
    return length(max(q,vec2(0)))+min(max(q.x,q.y),0.)-rad;
}
float shapeddist(vec2 p, vec2 halfsz, float rad, bool squircle) {
    float m=min(halfsz.x,halfsz.y);
    rad=clamp(rad,0.,m);
    vec2 q=abs(p)-halfsz+rad, qp=max(q,vec2(0));
    float outer=length(qp);
    if(squircle && rad>1.5 && rad<m*.95 && qp.x>0. && qp.y>0.) {
        float power=mix(2.7,2.,smoothstep(.55,.95,rad/max(m,.0001)));
        vec2 n=qp/rad;
        outer=pow(pow(n.x,power)+pow(n.y,power),1./power)*rad;
    }
    return outer+min(max(q.x,q.y),0.)-rad;
}
float radius(vec2 p,vec4 r) { return p.y<0. ? (p.x<0.?r.x:r.y) : (p.x<0.?r.w:r.z); }
float clipcov(uint ix,vec2 p) {
    if(ix==0xffffffffu || ix>=16384u) return 1.;
    vec4 r=cliprect(int(ix)); if(all(equal(r,vec4(0)))) return 1.;
    if(outside(r,p)) return 0.;
    vec4 rs=cliprad(int(ix));
    if(max(max(rs.x,rs.y),max(rs.z,rs.w))<=.01) return 1.;
    vec2 lo=r.xy, hi=r.xy+r.zw, q=max(lo-p,p-hi);
    float d=length(max(q,vec2(0)))+min(max(q.x,q.y),0.);
    if(rs.x>0. && p.x<lo.x+rs.x && p.y<lo.y+rs.x) d=max(d,length(p-lo-vec2(rs.x))-rs.x);
    if(rs.y>0. && p.x>hi.x-rs.y && p.y<lo.y+rs.y) d=max(d,length(p-vec2(hi.x-rs.y,lo.y+rs.y))-rs.y);
    if(rs.z>0. && p.x>hi.x-rs.z && p.y>hi.y-rs.z) d=max(d,length(p-hi+vec2(rs.z))-rs.z);
    if(rs.w>0. && p.x<lo.x+rs.w && p.y>hi.y-rs.w) d=max(d,length(p-vec2(lo.x+rs.w,hi.y-rs.w))-rs.w);
    return clamp(.5-d*max(scale,1.),0.,1.);
}
float erf1(float x) {
    float a=abs(x), t=1./(1.+.3275911*a);
    return sign(x)*(1.-(((((1.061405429*t-1.453152027)*t+1.421413741)*t-.284496736)*t+.254829592)*t)*exp(-a*a));
}
vec2 corner(int v) { const vec2 c[6]=vec2[6](vec2(0,0),vec2(1,0),vec2(0,1),vec2(1,0),vec2(1,1),vec2(0,1)); return c[v]; }
