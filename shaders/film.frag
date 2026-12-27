#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;
uniform float uPart;
uniform float uReach;
uniform sampler2D uHere;
uniform sampler2D uNext;
uniform sampler2D uMove;

out vec4 color;

vec2 motion(vec2 at, float row) {
  vec2 inside = clamp(at, 0.004, 0.996);
  vec2 stored = texture(uMove, vec2(inside.x, (inside.y + row) * 0.5)).rg;
  return (stored * 255.0 - 128.0) / 127.0 * uReach;
}

vec2 source(vec2 at, float row, float share) {
  vec2 from = at;
  for (int i = 0; i < 3; i++) {
    from = at - share * motion(from, row);
  }
  return clamp(from, 0.0, 1.0);
}

void main() {
  vec2 at = FlutterFragCoord().xy / uSize;
  vec4 here = texture(uHere, source(at, 0.0, uPart));
  vec4 next = texture(uNext, source(at, 1.0, 1.0 - uPart));
  color = mix(here, next, uPart);
}
