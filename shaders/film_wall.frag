#version 460 core
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;
uniform vec2 uLens;
uniform float uRadius;
uniform float uZoom;
uniform vec2 uTile;
uniform float uCount;
uniform vec2 uAtlasGrid;
// x, y, age in seconds, strength
uniform vec4 uT0;
uniform vec4 uT1;
uniform vec4 uT2;
uniform vec4 uT3;
uniform vec4 uT4;
uniform vec4 uT5;
// Which way the lens is heading, its length saying how fast (0 to 1).
uniform vec2 uStretch;
uniform float uTime;
uniform sampler2D uAtlas;
// The same posters tiny, so that far-away scales do not flicker.
uniform sampler2D uSmall;

out vec4 fragColor;

// xy: how far the wave pushes this point, z: its height for the light.
vec3 ripple(vec2 p, vec4 t) {
  vec2 d = p - t.xy;
  float r = length(d) + 0.001;
  float front = r - t.z * 380.0;
  float env = t.w * exp(-t.z * 1.8) * exp(-front * front / 9000.0);
  float wave = sin(front * 0.055);
  return vec3(d / r * wave * env * 14.0, wave * env);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec2 d = p - uLens;

  // An eye-shaped bulge: wide, pointed at the ends, dragging a tail behind.
  vec2 e = d / (uRadius * vec2(1.45, 0.82));
  float speed = length(uStretch);
  if (speed > 0.001) {
    vec2 dir = uStretch / speed;
    float along = dot(e, dir);
    if (along < 0.0) e -= dir * along * (speed * 0.55);
  }
  e.y *= 1.0 + 0.45 * min(e.x * e.x, 2.0);
  // Never a clean oval.
  float a = atan(e.y, e.x);
  float t = length(e) * (1.0 + 0.07 * sin(a * 3.0 + uTime * 0.9)
                             + 0.04 * sin(a * 5.0 - uTime * 1.3));

  float k = t < 1.0 ? mix(1.0 / uZoom, 1.0, t * t * t) : 1.0;
  float away = smoothstep(0.15, 0.9, t);
  float near = exp(-(t - 1.0) * (t - 1.0) * 1.6);

  vec3 w = ripple(p, uT0) + ripple(p, uT1) + ripple(p, uT2)
         + ripple(p, uT3) + ripple(p, uT4) + ripple(p, uT5);

  vec2 q = uLens + d * k;
  // The rows bow around the bulge, and the whole skin keeps breathing.
  q.y -= (d.y / (abs(d.y) + 110.0)) * near * away * uRadius * 0.11;
  q += vec2(sin(p.y * 0.019 + uTime * 1.1),
            sin(p.x * 0.014 - uTime * 0.9 + p.y * 0.006))
       * (2.0 + 7.0 * near) * away;
  q += w.xy * away;

  // Scales: wavy rows, each shifted, with widths that vary along the row.
  float wy = q.y / uTile.y
           + 0.6 * sin(q.x / (uTile.x * 9.0))
           + 0.3 * sin(q.x / (uTile.x * 3.7) + q.y / (uTile.y * 4.0));
  float row = floor(wy);
  float wx = q.x / uTile.x + fract(row * 0.618034) * 7.0;
  wx += 0.3 * sin(wx * 2.1 + row);
  float col = floor(wx);
  vec2 f = vec2(fract(wx), fract(wy));

  float index = mod(col * 7.0 + row * 53.0, uCount);
  vec2 slot = vec2(mod(index, uAtlasGrid.x), floor(index / uAtlasGrid.x));
  vec2 uv = (slot + clamp(f, 0.04, 0.96)) / uAtlasGrid;
  float magnified = 1.0 / k;
  vec3 color = mix(texture(uSmall, uv).rgb, texture(uAtlas, uv).rgb,
                   smoothstep(1.4, 3.0, magnified));

  // Rounded scales with deep grooves: small ones are nearly pebbles.
  float big = clamp((magnified - 1.0) / (uZoom - 1.0), 0.0, 1.0);
  float corner = mix(0.46, 0.16, big);
  vec2 half_ = vec2(0.5) - vec2(mix(0.11, 0.055, big), mix(0.09, 0.04, big));
  vec2 b = abs(f - 0.5) - half_ + corner;
  float sd = length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - corner;
  float scaleMask = 1.0 - smoothstep(-0.05, 0.03, sd);
  // Each scale is domed: darker towards its edge, lit from above.
  float dome = 0.72 + 0.28 * smoothstep(0.0, -0.3, sd) + (0.5 - f.y) * 0.25;
  color *= scaleMask * dome;

  // Every third row has a deeper fold, as on the belly of the skin.
  float fold = abs(fract(wy / 3.0) - 0.5) * 2.0;
  color *= 1.0 - 0.6 * smoothstep(0.93, 1.0, fold) * smoothstep(0.25, 0.8, t);

  // Nearly black skin, a faint halo of glints, and the bright eye.
  float grain = fract(col * 0.7548777 + row * 0.5698403);
  float halo = exp(-t * t * 0.32);
  float eye = 1.0 - smoothstep(0.78, 1.04, t);
  float light = 0.085 + halo * (0.16 + 0.55 * grain * grain * grain);
  light = mix(light, 1.18, eye);
  // A shadow under the lid, and the lid catching the light.
  float lid = exp(-(t - 1.1) * (t - 1.1) * 55.0);
  light *= 1.0 - 0.7 * lid * smoothstep(-0.2, 0.6, e.y);
  light *= 1.0 + 0.9 * lid * smoothstep(0.1, -0.6, e.y);
  light *= 1.0 + w.z * 0.5 * away;

  float vignette = 1.0 - 0.75 * smoothstep(0.3, 0.8, length((p - uSize * 0.5) / uSize));
  fragColor = vec4(color * max(light, 0.0) * vignette, 1.0);
}
