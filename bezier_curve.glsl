// try and use bezier curves for a cursor shader in ghostty

// get current cursor position
// get previous cursor position
// compute/draw the curve

const float DURATION = 0.15;
const float CURVE_STRENGTH = 0.25;
const int SEGMENTS = 16;
const float THICKNESS = 5.0;

vec2 cursor_center(vec4 cursor){
  return vec2( cursor.x + (cursor.z*0.5), cursor.y-(cursor.w*0.5) );
}

vec2 cubic_bezier(vec2 p0, vec2 p1, vec2 p2, vec2 p3, float t){
  float u = 1.0-t;
  return (u*u*u*p0) + (3.0*u*u*t*p1) + (3.0*u*t*t*p2) + (t*t*t*p3);
}

float segment_distance(vec2 p, vec2 a, vec2 b){
  vec2 ab = b - a;
  if(dot(ab,ab)<0.000001){
    return length(p-a);
  }
  float t = clamp(
      dot(p-a,ab)/dot(ab,ab),
      0.0,
      1.0
      );

  vec2 closest_point = a+t*ab;
  return length(p-closest_point);
}

float is_in_trail(vec2 px, vec2 p0, vec2 p1, vec2 p2, vec2 p3){
  float min_distance = 100000.0;

  for(int i = 0; i<SEGMENTS; i++){
    float t0 = float(i)/float(SEGMENTS);
    float t1 = float(i+1)/float(SEGMENTS);

    vec2 a = cubic_bezier(p0,p1,p2,p3,t0);
    vec2 b = cubic_bezier(p0,p1,p2,p3,t1);

    float d = segment_distance(px,a,b);

    min_distance = min(min_distance,d);
  }
  return min_distance < THICKNESS? 1.0 : 0.0;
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

  vec2 P1 = P0 + (0.20 * movement) + perpendicular * bend;
  vec2 P2 = P3 - (0.20 * movement) + perpendicular * bend;

  float inside = is_in_trail(frag_coord,P0,P1,P2,P3);

  float t = clamp( (iTime-iTimeCursorChange)/DURATION, 0.0, 1.0);

  vec2 curve_position = cubic_bezier(P0,P1,P2,P3,t);

  // calculate how far a point is from the curve
  vec2 uv = frag_coord / iResolution.xy;
  vec4 original = texture(iChannel0, uv);
  vec3 trail_color = vec3(1.0);

  frag_color = vec4(
      mix(original.rgb, trail_color, inside),
      original.a
  );
}
