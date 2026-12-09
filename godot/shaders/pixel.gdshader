shader_type canvas_item;

// 일반 Sprite2D용 도트 샘플링(바닥). 노드 texture_filter는 LINEAR여야 한다.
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
	tint = COLOR;
}

void fragment() {
	COLOR = texture(TEXTURE, pixel_uv(UV, vec2(textureSize(TEXTURE, 0)))) * tint;
}
