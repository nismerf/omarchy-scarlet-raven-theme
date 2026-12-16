#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(binding=1) uniform sampler2D cloth;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float phase;
    float power;
    float breeze;
    vec4 pigment;
};

void main() {
    // Texture and mast share 320 x 900 local coordinates. Pin both the vertical
    // lacing and the crossbar, allowing a larger wake at the tattered end.
    vec2 p = qt_TexCoord0 * vec2(320.,900.);
    vec2 uv = (p-vec2(65.,60.))/vec2(166.,520.);
    float flap = smoothstep(-.01,.55,uv.x)*smoothstep(0.,.32,uv.y);
    float tip = smoothstep(.04,1.08,uv.y);
    float t = phase;
    float a = t - 2.8*uv.x - 5.2*uv.y;
    float b = 2.*t - 6.*uv.x - 9.*uv.y;
    float c = 3.*t - 5.*uv.y + 5.*uv.x;
    float movement = breeze*power*flap;
    vec2 curl = vec2((7.+12.*tip)*sin(a)+2.6*cos(b)+1.6*sin(c),
                     (6.+12.*tip)*cos(a)+3.*sin(b)+tip*5.*sin(c));
    p -= movement*curl;
    vec4 result = texture(cloth,p/vec2(320.,900.));
    float shear = 0.075*sin(a+.9) + .085*cos(b+.6) + .05*sin(c);
    result.rgb *= 1.+movement*shear;
    result.rgb += result.a * vec3(1.,.94,.87)*movement*.055*smoothstep(.65,1.,cos(b));
    // Tint the bright crest only. Vermilion, the mast and the ground stay still.
    float seal = 1.-smoothstep(58.,72.,length(p-vec2(149.,192.)));
    float mask = smoothstep(.3,.7,result.g)*seal*power;
    result.rgb = mix(result.rgb,pigment.rgb*result.a,.72*mask);
    result.rgb += vec3(.045,.012,.005)*power*result.a*smoothstep(.15,.5,result.r-result.g);
    fragColor = result*qt_Opacity;
}
