// try and use bezier curves for a cursor shader in ghostty

// get current cursor position
// get previous cursor position
// compute/draw the curve

const float DURATION = 0.15;
const float CURVE_STRENGTH = 0.25;

vec2 cursor_center(vec4 cursor){
  return vec2( cursor.x + (cursor.z*0.5), cursor.y-(cursor.w*0.5) );
}

vec2 cubic_bezier(vec2 p0, vec2 p1, vec2 p2, vec2 p3, float t){
  float u = 1.0-t;
  return (u*u*u*p0) + (3.0*u*u*t*p1) + (3.0*u*t*t*p2) + (t*t*t*p3);
}

void mainImage(out vec4 frag_color, in vec2 frag_coord  ){
  vec2 P3 = cursor_center(iCurrentCursor);
  vec2 P0 = cursor_center(iPreviousCursor);

  vec2 movement = P3 - P0;
  float distance = length(movement);

  vec2 direction = normalize(movement);
  vec2 perpendicular = vec2(-direction.y, direction.x );
  float bend = CURVE_STRENGTH * distance;

  // control points

  vec2 P1 = P0 + (0.20 * movement) + perpendicular * distance;
  vec2 P2 = P3 - (0.20 * movement) + perpendicular * distance;

  float t = clamp( (iTime-iTimeCursorChange)/DURATION, 0.0, 1.0);

  vec2 curve_position = cubic_bezier(P0,P1,P2,P3,t);

  // calculate how far a point is from the curve
}
