#version 460 core
#include <flutter/runtime_effect.glsl>
precision highp float;

// A board of soft 3D blocks seen from above at an angle. They breathe, rise
// under the pointer and, here and there, light up like pieces in play.
uniform vec2 uSize;
uniform vec2 uPointer;   // over the board, 0 to 1; the light goes with it
uniform float uTime;
uniform float uDark;     // 1 dark, 0 light
uniform vec3 uGround;
uniform vec3 uBlock;
uniform vec3 uGlow;

out vec4 fragColor;

float rand(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 gHand;

float tall(vec2 cell) {
  float wave = sin(cell.x * 0.55 + uTime * 0.7) * cos(cell.y * 0.5 - uTime * 0.5);
  vec2 d = cell - gHand;
  float lift = exp(-dot(d, d) * 0.16);
  return 0.35 + 0.3 * wave + 0.35 * rand(cell) + 1.1 * lift;
}

// Rounded blocks on a grid; looks at the nearest cells only.
float board(vec3 p, out vec2 hit) {
  vec2 cell = floor(p.xz + 0.5);
  float best = 1e5;
  hit = cell;
  for (int i = -1; i <= 1; i++) {
    for (int j = -1; j <= 1; j++) {
      vec2 c = cell + vec2(float(i), float(j));
      float h = tall(c);
      vec3 q = abs(vec3(p.x - c.x, p.y - h * 0.5 + 1.0, p.z - c.y))
             - vec3(0.36, h * 0.5 + 1.0, 0.36) + 0.12;
      float d = length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - 0.12;
      if (d < best) { best = d; hit = c; }
    }
  }
  return best;
}

void main() {
  vec2 uv = (FlutterFragCoord().xy - 0.5 * uSize) / min(uSize.x, uSize.y);
  uv.y = -uv.y;
  gHand = vec2((uPointer.x - 0.5) * 11.0, (0.5 - uPointer.y) * 9.0 + 1.0);

  vec3 eye = vec3(sin(uTime * 0.11) * 1.2, 7.2, -7.4);
  vec3 look = normalize(vec3(0.0, 0.0, 0.8) - eye);
  vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), look));
  vec3 up = cross(look, side);
  vec3 ray = normalize(look * 1.55 + uv.x * side + uv.y * up);

  // Straight to just above the tallest block.
  float t = max(0.0, (eye.y - 2.6) / -ray.y);
  vec2 cell;
  float d = 1.0;
  float steps = 0.0;
  for (int i = 0; i < 72; i++) {
    d = board(eye + ray * t, cell);
    if (d < 0.004 || t > 34.0) break;
    t += d * 0.82;
    steps += 1.0;
  }

  // Where the ray is lost between two blocks it is dark, not the page.
  float ground = (eye.y + 0.3) / -ray.y;
  vec3 color = mix(uBlock * 0.34, uGround, smoothstep(9.0, 21.0, min(t, ground)));
  if (d < 0.05 && t < ground) {
    vec3 p = eye + ray * t;
    vec2 skip;
    vec2 e = vec2(0.012, 0.0);
    float here = board(p, skip);
    vec3 n = normalize(vec3(board(p + e.xyy, skip) - here,
                            board(p + e.yxy, skip) - here,
                            board(p + e.yyx, skip) - here));
    vec3 lamp = normalize(vec3(gHand.x - p.x, 5.5, gHand.y - p.z));
    vec3 sun = normalize(vec3(-0.45, 0.8, -0.35));
    float lit = 0.32 + 0.5 * max(dot(n, sun), 0.0) + 0.35 * max(dot(n, lamp), 0.0);
    float shine = pow(max(dot(reflect(ray, n), sun), 0.0), 28.0);
    // Deep between the blocks, less light arrives.
    float crowd = 1.0 - 0.55 * clamp(steps / 72.0, 0.0, 1.0);

    float pick = rand(cell + 7.3);
    float on = step(0.86, pick) * (0.5 + 0.5 * sin(uTime * (0.6 + pick) + pick * 40.0));
    vec3 base = mix(uBlock, uBlock * 1.25, rand(cell + 2.1));
    vec3 d2 = vec3(cell.x - gHand.x, 0.0, cell.y - gHand.y);
    float near = exp(-dot(d2, d2) * 0.2);
    base = mix(base, uGlow, clamp(on * 0.75 + near * 0.55, 0.0, 1.0));
    color = base * lit * crowd + shine * mix(0.10, 0.25, uDark);
    color += uGlow * on * 0.12 * uDark;
    color = mix(color, uGround, smoothstep(9.0, 21.0, t));
  }
  // The edges fall back into the page.
  vec2 rim = FlutterFragCoord().xy / uSize;
  float fade = smoothstep(0.0, 0.16, rim.x) * smoothstep(1.0, 0.84, rim.x)
             * smoothstep(0.0, 0.2, rim.y) * smoothstep(1.0, 0.66, rim.y);
  fragColor = vec4(mix(uGround, color, fade), 1.0);
}
