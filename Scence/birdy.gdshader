
shader_type canvas_item;

uniform float rainbow_speed = 1.5;
uniform bool rainbow_enabled = false;
uniform bool flash_enabled = false;

vec3 hsv_to_rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
    vec4 tex = texture(TEXTURE, UV);

    if (rainbow_enabled) {
        // Animated rainbow gradient
        float hue = fract(UV.x + TIME * rainbow_speed);
        vec3 rainbow = hsv_to_rgb(vec3(hue, 0.95, 1.0));

        // Preserve the original sprite's shading
        vec3 final_color = rainbow * (0.55 + 0.45 * tex.rgb);

        COLOR = vec4(final_color, tex.a) * COLOR;

        // Flash during the final seconds
        if (flash_enabled) {
            float blink = step(0.5, fract(TIME * 8.0));
            COLOR.a *= mix(0.15, 1.0, blink);
        }
    }
    else {
        COLOR = tex * COLOR;
    }
}
