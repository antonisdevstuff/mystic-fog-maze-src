#version 330 core

uniform sampler2D image;

in vec2 fragmentTexCoord;
out vec4 color;

const float CURVATURE_K = 0.0625;
const float ABERRATION_K = 0.006875;
const float SCANLINE_FREQ = 280.0;
const float SCANLINE_AMP = 0.045;
const float SCANLINE_BASE = 0.955;
const float VIGNETTE_K = 0.41666625;
const float LUMA_EPS = 0.0001;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

void main() {
    vec2 c = fragmentTexCoord * 2.0 - 1.0;
    c += c * c.yx * c.yx * CURVATURE_K;
    vec2 a = abs(c);
    if (a.x > 1.0 || a.y > 1.0) {
        color = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }
    vec2 uv = c * 0.5 + 0.5;
    vec2 offset = c * (dot(c, c) * ABERRATION_K);
    vec3 center = texture(image, uv).rgb;
    float r = texture(image, clamp(uv + offset, 0.0, 1.0)).r;
    float b = texture(image, clamp(uv - offset, 0.0, 1.0)).b;
    float aberrated = dot(vec3(r, center.g, b), LUMA);
    float original = max(dot(center, LUMA), LUMA_EPS);
    vec3 col = center * (aberrated / original);
    float scanline = sin(c.y * SCANLINE_FREQ) * SCANLINE_AMP + SCANLINE_BASE;
    vec2 c2 = a * a;
    float vignette = length(c2 * c2) * VIGNETTE_K;
    color = vec4(col * scanline - vignette, 1.0);
}
