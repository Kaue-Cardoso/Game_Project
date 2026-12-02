shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float effect_strength : hint_range(0.0, 1.0) = 1.0;
uniform float sepia_amount : hint_range(0.0, 1.0) = 0.5;

void fragment() {
    vec3 original = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;

    float brightness = dot(original, vec3(0.2126, 0.7152, 0.0722));
    vec3 grayscale = vec3(brightness);
    vec3 sepia = grayscale * vec3(1.12, 1.0, 0.82);

    vec3 retro = mix(grayscale, sepia, sepia_amount);
    retro = clamp(retro, vec3(0.0), vec3(1.0));

    COLOR = vec4(mix(original, retro, effect_strength), 1.0);
}
