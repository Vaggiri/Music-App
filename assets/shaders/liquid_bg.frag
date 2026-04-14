#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uColor1;
uniform vec3 uColor2;

out vec4 fragColor;

void main() {
    vec2 uv = FlutterFragCoord().xy / uSize;
    
    // Liquid noise effect
    float t = uTime * 0.5;
    vec2 p = uv * 2.0 - 1.0;
    p.x *= uSize.x / uSize.y;
    
    for(int i = 1; i < 5; i++) {
        p.x += 0.3 / float(i) * sin(float(i) * 3.0 * p.y + t);
        p.y += 0.3 / float(i) * cos(float(i) * 3.0 * p.x + t);
    }
    
    float mask = sin(p.x + p.y) * 0.5 + 0.5;
    vec3 color = mix(uColor1, uColor2, mask);
    
    // Vignette
    float d = length(uv - 0.5);
    color *= 1.0 - d * 0.5;
    
    fragColor = vec4(color, 1.0);
}
