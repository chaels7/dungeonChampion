shader_type canvas_item;
render_mode blend_add;

// 그림 모양(알파)만 쓰고 색은 인스턴스 색 하나로 칠한다. 주인공 장비 빛 테두리용.
// 화면 배율이 정수가 아니어서(약 1.6배) nearest로 찍으면 도트가 줄마다 1칸/2칸으로 달라진다.
// 텍스처는 linear로 두고 UV를 텍셀 중심에 붙였다가 도트 경계만 SOFT 화면 픽셀 폭으로 섞는다.
// SOFT 1.0 = 면적 비례(가장 고름, 약간 부드러움), 작을수록 또렷하다.
const float SOFT = 0.6;

vec2 pixel_uv(vec2 uv, vec2 tsize) {
	vec2 px = uv * tsize;
	vec2 fw = max(fwidth(px) * SOFT, vec2(1e-4));
	vec2 seam = floor(px + 0.5);
	px = seam + clamp((px - seam) / fw, -0.5, 0.5);
	return px / tsize;
}

varying vec4 tint;

void vertex() {
	UV = INSTANCE_CUSTOM.xy + UV * INSTANCE_CUSTOM.zw;
	tint = COLOR;
}

void fragment() {
	// 예전 결과(색 = 인스턴스 색 × 텍스처 색, 알파 제곱)를 그대로 재현한다.
	vec4 t = texture(TEXTURE, pixel_uv(UV, vec2(textureSize(TEXTURE, 0))));
	COLOR = vec4(tint.rgb * t.rgb, t.a * t.a * tint.a);
}
