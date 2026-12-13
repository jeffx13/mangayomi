#version 460 core

#include <flutter/runtime_effect.glsl>

// The book reader's page curl (lib/modules/novel/book_reader/book_curl.dart):
// the captured page bent round a cylinder lying across it, the point being
// turned pulled to the finger. The front darkens as it bends away, with a
// gloss where it faces the light; the back is the paper with the print
// faintly through it, mirrored; the curl and the turned-over edge cast
// shadows on the page beneath, where nothing is drawn but the shadow.
// book_curl.dart sets the uniforms in this order.

uniform vec2 uSize;      // the page, in logical pixels
uniform vec2 uCorner;    // the point of the page being turned
uniform vec2 uFinger;    // where that point is pulled to
uniform float uRadius;   // the cylinder's radius
uniform vec4 uPaper;     // the page's colour, for its back
uniform sampler2D uPage; // the page

out vec4 fragColor;

const float PI = 3.14159265;

// How lit the back of the page is where it faces the reader.
const float BACK = 0.96;

bool onPage(vec2 q) {
  return q.x >= 0.0 && q.y >= 0.0 && q.x <= uSize.x && q.y <= uSize.y;
}

// The page's front at [q], over the paper where the capture is clear.
vec3 printed(vec2 q) {
  vec4 t = texture(uPage, q / uSize);
  return t.rgb + (1.0 - t.a) * uPaper.rgb;
}

// The back of the page at [q]: the paper, the print showing through.
vec3 reverse(vec2 q) {
  return mix(uPaper.rgb, printed(q), 0.14);
}

// A bell curve's height [x] standard widths from its peak. GLSL's pow is
// undefined for a negative base, so x is squared by hand.
float bell(float x) {
  return exp(-x * x);
}

// One exit from main, no early returns: a sampler beside several returns
// can fail to compile on Windows (flutter/flutter#190809).
void main() {
  vec2 p = FlutterFragCoord().xy;
  vec2 pull = uCorner - uFinger;
  float reach = length(pull);
  // Across the fold, toward the point being turned.
  vec2 n = reach < 0.5 ? vec2(1.0, 0.0) : pull / reach;
  float r = uRadius;
  // The cylinder's axis, placed so that the point, wrapped round it, lands
  // on the finger; a pull shorter than half the cylinder's round stops it
  // short, the page bending up no further than the cylinder allows.
  vec2 axis = uFinger + n * max((reach - PI * r) * 0.5, 0.0);
  // How far p is past the axis, and its foot on the axis.
  float d = dot(p - axis, n);
  vec2 foot = p - d * n;
  // On the cylinder: the angle from its foot, and the two layers there.
  float a = asin(clamp(d / r, 0.0, 1.0));
  vec2 over = foot + n * (PI * r - d);
  vec2 top = foot + n * ((PI - a) * r);
  vec2 bottom = foot + n * (a * r);

  vec4 color;
  if (reach < 0.5) {
    // Not turned yet: the page lies flat.
    color = vec4(printed(p), 1.0);
  } else if (d < 0.0 && onPage(over)) {
    // The part turned over, lying flat with its back to the reader.
    color = vec4(reverse(over) * BACK, 1.0);
  } else if (d < 0.0) {
    // The page lies flat here: the curl's shadow on it, and the turned-over
    // edge's.
    vec2 beyond = max(max(-over, over - uSize), 0.0);
    float edge = exp(-length(beyond) / (0.1 * r + 3.0));
    float under = exp(d / (0.7 * r));
    color = vec4(printed(p) * (1.0 - 0.22 * under - 0.28 * edge), 1.0);
  } else if (d <= r && onPage(top)) {
    // The cylinder's upper half carries the back of the page, coming over:
    // as lit as the flat back at the crest, darkening to the rim, where it
    // is edge-on, with a faint sheen between.
    float lit = BACK * (0.55 + 0.45 * cos(a));
    color = vec4(reverse(top) * lit + 0.05 * bell((a - 0.5) / 0.25), 1.0);
  } else if (d <= r && onPage(bottom)) {
    // Its lower half carries the front, bending up and away from the light.
    float turned = sin(a);
    float lit = 1.0 - 0.32 * turned * turned;
    color = vec4(printed(bottom) * lit + 0.04 * bell((turned - 0.5) / 0.2), 1.0);
  } else {
    // Past the curl, the page beneath shows, shadowed near the curl's rim.
    float shadow = onPage(foot + n * (0.5 * PI * r))
        ? 0.42 * exp(-max(d - r, 0.0) / (0.45 * r + 6.0))
        : 0.0;
    color = vec4(0.0, 0.0, 0.0, shadow);
  }
  fragColor = color;
}
