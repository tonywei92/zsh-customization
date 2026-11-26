// Glowing trail from the previous cursor position to the current one, fading out.
float sdSegment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 col = texture(iChannel0, uv);

    // Cursor xy = top-left corner, zw = size; take centers.
    vec2 cur  = iCurrentCursor.xy  + vec2(iCurrentCursor.z,  -iCurrentCursor.w)  * 0.5;
    vec2 prev = iPreviousCursor.xy + vec2(iPreviousCursor.z, -iPreviousCursor.w) * 0.5;

    const float DURATION = 0.28;
    float t = clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    float ease = 1.0 - pow(1.0 - t, 3.0);          // ease-out cubic
    vec2 tail = mix(prev, cur, ease);               // tail catches up to cursor

    float alpha = 0.0;
    if (distance(tail, cur) > 1.0) {
        float radius = max(iCurrentCursor.w * 0.35, 3.0);
        float d = sdSegment(fragCoord, tail, cur);
        alpha = (1.0 - smoothstep(radius * 0.3, radius, d)) * (1.0 - t);
    }

    vec3 trail = iCurrentCursorColor.rgb;
    fragColor = vec4(mix(col.rgb, trail, alpha * 0.65), col.a);
}
