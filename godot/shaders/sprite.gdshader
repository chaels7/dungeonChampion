shader_type canvas_item;

// 인스턴스 커스텀 데이터 = 아틀라스 UV 사각형(x, y, w, h). 인스턴스 색 = 틴트/알파.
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
	// 예전 셰이더는 엔진이 이미 텍스처를 곱한 COLOR에 텍스처를 한 번 더 곱했다(색·알파 제곱).
	// 지금 화면 톤과 효과 투명도가 그 값에 맞춰져 있으므로 그대로 재현한다.
	vec4 t = texture(TEXTURE, pixel_uv(UV, vec2(textureSize(TEXTURE, 0))));
	COLOR = t * t * tint;
}
