#version 330 core

uniform sampler2D image;

in vec2 fragmentTexCoord;
out vec4 color;

const float CURVE_STRENGTH = 2.5;
const float ABERRATION = 0.002;
const float GLOW_SPREAD = 0.0015;
const float GLOW_K = 0.0875;
const float SCANLINE_FREQ = 400.0;
const float SCANLINE_AMP = 0.08;
const float PHOSPHOR_X_FREQ = 400.0;
const float PHOSPHOR_Y_FREQ = 1200.0;
const float PHOSPHOR_K = 0.025;
const float VIGNETTE_SCALE = 16.0;
const float VIGNETTE_POWER = 0.3;
const float BRIGHTNESS = 1.1;

const vec2 ABERRATION_OFFSET = vec2(ABERRATION, 0.0);
const vec2 GLOW_X = vec2(GLOW_SPREAD, 0.0);
const vec2 GLOW_Y = vec2(0.0, GLOW_SPREAD);

vec3 sampleWithGlow(vec2 uv) {
    vec3 glow = texture(image, uv + GLOW_X).rgb
              + texture(image, uv - GLOW_X).rgb
              + texture(image, uv + GLOW_Y).rgb
              + texture(image, uv - GLOW_Y).rgb;
    return texture(image, uv).rgb + glow * GLOW_K;
}

void main() {
    vec2 o = fragmentTexCoord - 0.5;
    vec2 p = abs(o.yx);
    vec2 p2 = p * p;
    o *= 1.0 + CURVE_STRENGTH * (p2 * p2 * p * sqrt(p));
    if (abs(o).x > 0.5 || abs(o).y > 0.5) {
        color = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }
    vec2 uv = o + 0.5;
    vec3 col = vec3(
        sampleWithGlow(uv + ABERRATION_OFFSET).r,
        sampleWithGlow(uv).g,
        sampleWithGlow(uv - ABERRATION_OFFSET).b
    );
    col -= sin(uv.y * SCANLINE_FREQ) * SCANLINE_AMP
         + (sin(uv.x * PHOSPHOR_X_FREQ) + sin(uv.y * PHOSPHOR_Y_FREQ)) * PHOSPHOR_K;
    float vignette = uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y);
    col *= pow(vignette * VIGNETTE_SCALE, VIGNETTE_POWER) * BRIGHTNESS;
    color = vec4(clamp(col, 0.0, 1.0), 1.0);
}
