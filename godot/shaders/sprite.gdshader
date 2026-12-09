shader_type canvas_item;

// 인스턴스 커스텀 데이터 = 아틀라스 UV 사각형(x, y, w, h). 인스턴스 색 = 틴트/알파.
void vertex() {
	UV = INSTANCE_CUSTOM.xy + UV * INSTANCE_CUSTOM.zw;
}

void fragment() {
	COLOR = texture(TEXTURE, UV) * COLOR;
}
