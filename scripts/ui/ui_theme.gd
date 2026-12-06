class_name UiTheme
## Gaya UI bersama. Panel memakai bingkai emas Kenney (CC0) yang dikomposit
## dengan latar gelap agar teks selalu terbaca.

const PANEL_BORDER: Texture2D = preload("res://assets/external/kenney_fantasy-ui-borders/PNG/Default/Border/panel-border-000.png")


static func panel_texture() -> Texture2D:
	var img := PANEL_BORDER.get_image()
	var out := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Color("11180f"))
	out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return ImageTexture.create_from_image(out)


static func panel_style(content_margin := 26.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = panel_texture()
	s.texture_margin_left = 16.0
	s.texture_margin_top = 16.0
	s.texture_margin_right = 16.0
	s.texture_margin_bottom = 16.0
	s.content_margin_left = content_margin
	s.content_margin_right = content_margin
	s.content_margin_top = content_margin * 0.8
	s.content_margin_bottom = content_margin * 0.8
	return s


static func flat(bg: Color, border: Color, radius := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


static func style_button(b: Button) -> void:
	b.add_theme_stylebox_override("normal", flat(Color("1d2b1f"), Color("4f9e4a")))
	b.add_theme_stylebox_override("hover", flat(Color("2a3d2c"), Color("63c74d")))
	b.add_theme_stylebox_override("pressed", flat(Color("141d15"), Color("3e8948")))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color("e8f0dc"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.focus_mode = Control.FOCUS_NONE
