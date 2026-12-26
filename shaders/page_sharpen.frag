#version 460 core

#include <flutter/runtime_effect.glsl>

// A soft page drawn sharper (lib/modules/manga_reader/utils/page_sharpen.dart,
// which sets the uniforms in this order): each dot is pushed away from the
// mean of those round it, and never past the darkest or lightest of them, so
// that no halo stands along a line.

uniform vec2 uOrigin;    // where the whole picture lies, in the canvas's units
uniform vec2 uSize;      // and how large it is there
uniform vec2 uTexel;     // one pixel of the picture, in parts of it
uniform sampler2D uPage; // the picture

out vec4 fragColor;

const float STRENGTH = 1.2;

void main() {
  vec2 uv = (FlutterFragCoord().xy - uOrigin) / uSize;
  vec4 dot = texture(uPage, uv);
  vec3 left = texture(uPage, uv - vec2(uTexel.x, 0.0)).rgb;
  vec3 right = texture(uPage, uv + vec2(uTexel.x, 0.0)).rgb;
  vec3 above = texture(uPage, uv - vec2(0.0, uTexel.y)).rgb;
  vec3 below = texture(uPage, uv + vec2(0.0, uTexel.y)).rgb;
  vec3 least = min(dot.rgb, min(min(left, right), min(above, below)));
  vec3 most = max(dot.rgb, max(max(left, right), max(above, below)));
  vec3 mean = (left + right + above + below) * 0.25;
  fragColor =
      vec4(clamp(dot.rgb + STRENGTH * (dot.rgb - mean), least, most), dot.a);
}
