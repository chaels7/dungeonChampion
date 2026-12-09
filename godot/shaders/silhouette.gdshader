shader_type canvas_item;
render_mode blend_add;

// 그림 모양(알파)만 쓰고 색은 인스턴스 색 하나로 칠한다. 주인공 장비 빛 테두리용.
void vertex() {
	UV = INSTANCE_CUSTOM.xy + UV * INSTANCE_CUSTOM.zw;
}

void fragment() {
	COLOR = vec4(COLOR.rgb, texture(TEXTURE, UV).a * COLOR.a);
}
