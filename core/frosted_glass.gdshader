// Buzlu cam (yön A kartları): arkadaki ekranı bulanıklaştırıp sütlü beyazla karıştırır.
// Kenar ve dolgu glass.png 9-patch dokusundan gelir; dolgu yarı saydam, kenarlar opak.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float radius = 9.0;
uniform vec3 milk = vec3(1.0, 0.97, 0.92);
uniform float milk_amount = 0.22;

void fragment() {
	vec4 t = texture(TEXTURE, UV) * COLOR;
	vec2 px = SCREEN_PIXEL_SIZE * radius;
	vec3 b = vec3(0.0);
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			b += texture(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * px * 0.5).rgb;
		}
	}
	b /= 25.0;
	b = mix(b, milk, milk_amount);
	vec3 rgb = mix(b, t.rgb, t.a);
	COLOR = vec4(rgb, clamp(t.a * 6.0, 0.0, 1.0));
}
