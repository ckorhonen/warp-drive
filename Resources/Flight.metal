#include <metal_stdlib>
using namespace metal;

// All distances below are in the optical frame of the recording. Use a single
// scale in both dimensions so circles and particle directions survive resizing.
constant float tau = 6.28318530718;
constexpr sampler profile(coord::normalized, s_address::clamp_to_edge,
                           t_address::clamp_to_edge, r_address::repeat, filter::linear);
constexpr sampler tiled(coord::normalized, address::repeat, filter::linear);
float unitScale(float4 view) {
    return max(view.x / 1120., view.y / 680.);
}
float2 focus(float4 view) {
    float t = view.z + view.w * 64.;
    float scale = unitScale(view);
    return view.xy * float2(.5, .393) + scale * float2(3.8 * sin(t * .81), 5.4 * sin(t * 1.06) + 2.2 * sin(t * 1.91));
}

vertex float4 skyVertex(uint v [[vertex_id]]) {
    return float4(float2(v == 1 ? 3. : -1., v == 2 ? 3. : -1.), 0., 1.);
}

float2 field(texture2d<float> noise, float2 x) {
    float2 f = fract(x);
    float2 uv = floor(x) + f*f*(3.-2.*f);
    return noise.sample(tiled, (uv + .5) * (1./256.)).xy - .5;
}

fragment half4 skyFragment(float4 pos [[position]], constant float4 &view [[buffer(0)]],
                           texture3d<float> horizon [[texture(0)]], texture2d<float> noise [[texture(1)]]) {
    float2 p = (pos.xy - focus(view)) / unitScale(view);
    float t = view.z + view.w * 64.;
    float2 path = p + float2(5., 21.*sign(p.y));
    float r = length(path);
    float2 dir = path / max(r, 1.);
    float d = abs(p.y);
    float x = p.x / 560.;
    float side = smoothstep(-.95, 1., x);
    float below = step(0., p.y);
    float fall = smoothstep(55., 370., d);
    // Scattered light in the exhaust is brighter on the upper side.
    float3 gas = mix(float3(31,116,181), float3(4,90,158), side*side);
    float3 deep = mix(float3(18,43,68), float3(5,33,59), side);
    float amount = mix(smoothstep(44., 372., d), smoothstep(15., 248., d), below);
    gas = mix(gas, deep, amount);
    gas *= 1. - .47 * smoothstep(225., 484., d);
    gas += mix(float3(-3.,-2.,-2.), float3(3.,1.,-.5), smoothstep(90.,160.,d)) * below;
    gas += float3(0., 3., 6.) * smoothstep(190., 275., d);
    gas += float3(-5., 2., 10.) * smoothstep(.55,1.,abs(x)) * (1.-fall);

    // Sample elongated clouds at several depths along diverging flight rays.
    float lr = log2(max(28., r) * .01);
    float2 fog = field(noise, dir*8.2 + float2(1.4*lr - view.z*4., 6.6));
    float2 veil = field(noise, dir*24. + float2(lr*3.2 - view.z*12., 22.));
    float2 dust = field(noise, dir*83. + float2(lr*5. - view.z*20., -10.));
    float2 v = fog*.64 + veil*.32 + dust*.16;
    float2 fronts = field(noise, float2(dir.x * 4. + .6*lr - 4.*view.z, 3.*dir.y - 10.));
    v += fronts * .31;
    // Blue hot spots moving through the fog behind the sharper trails.
    float scatter = powr(saturate(veil.y + .48*fog.x + .28), 5.);
    gas += float3(-11.,24.,90.) * scatter * smoothstep(50.,83.,d) * (1.-smoothstep(95.,165.,d));
    float contrast = smoothstep(30., 95., d) * (1.-.46*fall);
    // Fine, less regular scatter at grazing angles, brightest at the edge of the fog.
    float2 fringe = field(noise, dir*162. + float2(4.,lr*5. - view.z*16.));
    v += fringe * (.032+.066*abs(dir.x));
    gas += (float3(25,52,73)*v.x + float3(-18.,19.,50.)*v.y) * contrast;
    gas += float3(3.,14.,36.) * powr(max(0., veil.y + .18), 2.) * contrast;

    float3 c = gas;
    if (d < 115.) {
        // Sample the ridge's measured displacement and spectrum independently.
        // Moving the sampling location gives the waves a much longer cadence.
        float u = .5 + x * (.481 + .012*sin(.87*t)) + .006 * sin(t*.64);
        // The observed period is 140/60 seconds. 64 mod 7 = 1, so
        // reduce the epoch before multiplying to retain subframe precision.
        float phase = (view.z + fmod(view.w,7.)) * (3./7.)
                      + .021*sin(t*1.36) + .055*sin(x*4.3 + .97*t);
        float line = (horizon.sample(profile, float3(u,.5,phase)).a*255.-110.)/6.;
        float ripple = .85*sin(6.*x + 2.5*t) + .46*sin(13.*x - 2.6*t);
        float y = p.y - line - ripple;
        // Invert y = 34s + 55s^3, the profile's nonuniform vertical grid.
        float s = clamp(y/64., -1., 1.);
        for (int i=0;i<3;i++) s -= (s*(34.+55.*s*s)-y)/(34.+165.*s*s);
        float3 uvw = float3(u, .5 + (48./97.)*s, phase);
        float3 beam = horizon.sample(profile, uvw).rgb*255.;
        float3 soft = .5 * (horizon.sample(profile, uvw+float3(0,.014,0)).rgb
                          + horizon.sample(profile, uvw-float3(0,.014,0)).rgb) * 255.;
        beam += .24 * (beam-soft);
        c = mix(beam, gas, smoothstep(46., 87., abs(y)));
    }
    // Sub-LSB triangular dither helps preserve gradients in dark blue areas.
    float grain = dot(noise.read(uint2(pos.xy) & 255u).xy, float2(1.,-1.));
    return half4(half3((c + grain) / 255.), 1.);
}

uint scramble(uint n) {
    n ^= n >> 16; n *= 0x7feb352du;
    n ^= n >> 15; n *= 0x846ca68bu;
    return n ^ (n >> 16);
}
float randomUnit(uint n) {
    return float(scramble(n) >> 8) * (1. / 16777216.);
}

struct Trail {
    float4 position [[position]];
    float2 coord;
    float3 tint [[flat]];
    float intensity [[flat]];
    float4 shape [[flat]];
};

vertex Trail starVertex(uint v [[vertex_id]], uint id [[instance_id]], constant float4 &view [[buffer(0)]]) {
    // Parallel travel in z. Project both the current and earlier position
    // through the same pinhole. A new trajectory begins behind the fog.
    float rate = 72. + floor(randomUnit(id+49u)*46.);
    float cycle = view.z * (rate / 64.) + randomUnit(id+97u);
    uint birth = uint(cycle) + uint(view.w)*uint(rate);
    uint key = scramble(id*0x64923c1du + birth*0x78da12efu);
    float a = randomUnit(key) * tau;
    float2 ray = float2(cos(a),sin(a));
    float z = 1. - fract(cycle);
    float impact = mix(20., 50., randomUnit(key+1));
    float head = impact / max(.001,z);
    float exposure = mix(.039,.166,randomUnit(key+2));
    float tail = impact / (z + exposure);
    float span = head - tail;
    float kind = randomUnit(key+3);
    bool cloud = kind > .895;
    bool silk = kind > .61;
    float strength = randomUnit(key+4);
    float base = mix(.47, 1.48, powr(randomUnit(key+5), 1.7));
    if (silk) base *= 2.6;
    if (cloud) base *= 3.8;
    float center = (head + tail)*.5;
    float width = base * (.64 + min(center,520.) * .0028);
    float spread = width*5.5;
    float2 point = float2(v & 1, v >> 1)*2.-1.;
    float f = point.x * (span*.5 + width*2.);
    // The two banks converge behind the ribbon, just across its opposite edge.
    float2 offset = float2(-5. + 6.*(randomUnit(key+12)-.5), -sign(ray.y) * (21.+7.*randomUnit(key+13)));
    float2 pixel = focus(view) + (offset + ray*(center+f) + float2(-ray.y,ray.x)*spread*point.y)*unitScale(view);

    float hue = randomUnit(key+7);
    float3 tint;
    if (hue < .33) tint = mix(float3(1.,.19,.08), float3(1.,.55,.12), randomUnit(key+8));
    else if (hue < .46) tint = float3(1.,.72,.72);
    else if (hue < .63) tint = mix(float3(.02,.17,1.), float3(.03,.78,1.),randomUnit(key+8));
    else tint = mix(float3(.25,.44,1.), float3(.81,.85,1.),randomUnit(key+8));
    float gain = .063 + 1.062 * powr(strength, 6.2);
    // Loose groups, with a mix of faint and hot particles inside each.
    float t = view.z + view.w*64.;
    gain *= 1. + .23*sin(a*11.+t*3.) + .14*sin(a*5.-t*5.2);
    gain *= 1. + .085*cos(t*5.385) + .068*sin(t*8.078-1.2);
    if (silk) gain *= .49;
    if (cloud) gain *= .54;
    if (cloud || (silk && hue < .32)) tint = float3(.19,.46,1.);
    gain *= smoothstep(49.,132.,center) * smoothstep(.07,.345,abs(ray.y));
    gain *= mix(.96,.885,step(0.,ray.y));
    if (ray.y < 0. && !silk) gain *= .925;
    gain *= 1. - smoothstep(770., 1470., head);
    float px = 1./unitScale(view);
    Trail out;
    out.position = float4((pixel/view.xy*2.-1.)*float2(1.,-1.),0.,1.);
    out.coord = float2(f, point.y * spread);
    out.tint = tint;
    out.intensity = gain;
    out.shape = float4(span, width, px, randomUnit(key+6));
    // Degenerate triangles keep far-away and fully occluded stars cheap.
    if (gain < .002 || head*abs(ray.y)<42.) out.position = float4(0.,0.,0.,1.);
    return out;
}

fragment half4 starFragment(Trail in [[stage_in]], constant float4 &view [[buffer(0)]]) {
    float span = in.shape.x;
    float t = .5 + in.coord.x/max(.01,span);
    float dy = abs(in.position.y - focus(view).y) / unitScale(view);
    float fog = smoothstep(46., mix(111.,128.,step(focus(view).y,in.position.y)), dy);
    float w = in.shape.y * (.68+.51*saturate(t));
    float sigma = sqrt(w*w + in.shape.z*in.shape.z*.19 + .235);
    float x = in.coord.y/sigma;
    float falloff = (t - (.5 + .18*in.shape.w));
    float opacity = exp2(-falloff*falloff*9.) * smoothstep(0.,.17,t) * (1.-smoothstep(.78,1.,t));
    float core = exp2(-.82*x*x);
    float halo = exp2(-.09*x*x);
    // A softer envelope blooms beyond the comparatively short exposure core.
    float bloom = .153*halo * exp2(-falloff*falloff*5.5) * smoothstep(0.,.15,t) * (1.-smoothstep(.84,1.,t));
    float light = in.intensity * fog * (.935*opacity*core*w/sigma + bloom);
    float3 color = in.tint + max(light-.65,0.) * float3(.21,.36,.4);
    return half4(half3(color * light), half(min(1.,light*.60)));
}
