flat out int idx;
out vec2 pt;
out vec2 uv;
out vec4 ink;
out vec2 cell;
flat out vec2 fracpos;
flat out vec2 glyphsize;
flat out uint clipid;
void main() {
    idx=first+gl_InstanceID;
    vec2 o=corner(gl_VertexID), lo, hi;
    int n=idx*(kind==0?20:kind==1?8:16);
    uv=vec2(0); ink=vec4(0); cell=vec2(0); fracpos=vec2(0); glyphsize=vec2(0); clipid=0xffffffffu;
    if(kind==0) {
        vec4 r=v4(n), sh=half4(n+18);
        float pad=(u(n+8)==0u && sh.x>.01 && sh.w>.001)?sh.x*2.4+abs(sh.y)+2.:1.5;
        lo=r.xy-pad; hi=r.xy+r.zw+pad;
    } else if(kind==1) {
        vec2 pos=v2(n); vec2 sz=unpackHalf2x16(u(n+4)); vec2 frac=fract(pos);
        vec2 grow=ceil(frac);
        cell=o*(sz+grow); pt=(floor(pos)+cell)/max(scale,.0001);
        uv=unpackHalf2x16(u(n+5))+o*unpackHalf2x16(u(n+6))+o*grow*unpackHalf2x16(u(n+6))/max(sz,vec2(1));
        ink=half4(n+2); clipid=u(n+7); fracpos=frac; glyphsize=sz;
        gl_Position=vec4(pt.x/viewport.x*2.-1.,1.-pt.y/viewport.y*2.,0,1); return;
    } else if(kind==2) {
        vec4 c=v4(n), e=v4(n+4); float pad=e.z+2.;
        if(u(n+15)==2u) { lo=c.xy-e.x-pad; hi=c.xy+e.x+pad; }
        else { lo=min(c.xy,min(c.zw,e.xy))-pad; hi=max(c.xy,max(c.zw,e.xy))+pad; }
    } else if(kind==3) {
        vec4 r=v4(n); lo=r.xy; hi=r.xy+r.zw;
        uv=mix(v2(n+8),v2(n+10),o);
    } else {
        int v=gl_VertexID;
        pt=v2(n+v*2); ink=half4(n+6+v*2); clipid=u(n+12);
        gl_Position=vec4(pt.x/viewport.x*2.-1.,1.-pt.y/viewport.y*2.,0,1); return;
    }
    pt=mix(lo,hi,o);
    gl_Position=vec4(pt.x/viewport.x*2.-1.,1.-pt.y/viewport.y*2.,0,1);
}
