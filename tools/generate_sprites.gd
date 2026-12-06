extends SceneTree
## Generator aset pixel art BURU.
## Jalankan: godot --headless --path . --script res://tools/generate_sprites.gd
## Semua sprite digambar dari peta karakter ASCII + palet, lalu disimpan sebagai PNG.

const OUT := "res://assets/sprites/"

const PAL := {
	"k": Color("1a1c2c"), # outline / hitam kebiruan
	"m": Color("2e222f"), # hitam hangat
	"w": Color("f4f4f4"), # putih
	"e": Color("c0c8d4"), # baja terang
	"g": Color("8b93a7"), # abu
	"d": Color("5a5a66"), # abu gelap
	"s": Color("f2c48d"), # kulit
	"h": Color("6b3e26"), # rambut coklat
	"b": Color("8a4b2a"), # kulit / ikat pinggang
	"G": Color("2e6b3a"), # hijau gelap
	"L": Color("4f9e4a"), # hijau terang
	"y": Color("f6d04d"), # emas
	"o": Color("e07b30"), # oranye
	"r": Color("e43b44"), # merah
	"R": Color("8f2d3a"), # merah gelap
	"p": Color("c98a4e"), # bulu terang
	"P": Color("8a5a2e"), # bulu gelap
	"c": Color("efe4c8"), # gading
	"u": Color("29366f"), # biru gelap
	"U": Color("3b5dc9"), # biru
	"n": Color("124e89"), # air gelap
	"N": Color("3aa9c9"), # air terang
	"1": Color("2f5d33"), # rumput gelap
	"2": Color("447a3d"), # rumput sedang
	"3": Color("5d9a4c"), # rumput terang
	"4": Color("7a5a35"), # tanah
	"5": Color("9a7448"), # tanah terang
	"6": Color("4a3a28"), # tanah gelap
	"7": Color("6e6e78"), # batu
	"8": Color("9a9aa4"), # batu terang
}

var _warned := 0


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_player()
	_boar()
	_lizard()
	_wolf()
	_boss()
	_tiles()
	_props()
	_fx()
	_npcs()
	_icons()
	_app_icon()
	print("Selesai: semua sprite dibuat di ", OUT, " (", _warned, " peringatan lebar baris)")
	quit()


# ---------------------------------------------------------------- helpers

func _sheet(name: String, frames: Array, fw: int, fh: int, pal_override := {}) -> void:
	var pal := PAL.duplicate()
	pal.merge(pal_override, true)
	var img := Image.create(fw * frames.size(), fh, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for f in frames.size():
		var rows: Array = frames[f]
		for y in mini(fh, rows.size()):
			var line: String = rows[y]
			if line.length() != fw:
				_warned += 1
				print("  ! ", name, " frame ", f, " baris ", y, " lebar ", line.length(), " != ", fw)
			for x in mini(fw, line.length()):
				var ch := line.substr(x, 1)
				if pal.has(ch):
					img.set_pixel(f * fw + x, y, pal[ch])
	img.save_png(OUT + name + ".png")


func _tile(name: String, base: Color, specks: Array, density: float, seed_val: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 16:
			var c := base
			if (x + y) % 7 == 0:
				c = c.lightened(0.04)
			if rng.randf() < density:
				c = specks[rng.randi() % specks.size()]
			img.set_pixel(x, y, c)
	img.save_png(OUT + name + ".png")


# ---------------------------------------------------------------- player
# 16x16, urutan: idle, jalan A, jalan B, jalan C, serang 1, serang 2, hurt, mati

func _player() -> void:
	var idle := [
		"................",
		"......kkkk......",
		".....khhhhk.....",
		"....khhhhhhk....",
		"....khssshhk....",
		"....kskssksk....",
		"....kssssssk....",
		".....kssssk.....",
		"....kkGGGGkk....",
		"...kGLLLLLLGk...",
		"...kGLGGGGLGk...",
		"...kGLLLLLLGk...",
		"....kkGGGGkk....",
		".....kbbbbk.....",
		".....kb..bk.....",
		"....kmm..mmk....",
	]
	var walk_a := idle.duplicate()
	walk_a[13] = ".....kbbbbk....."
	walk_a[14] = ".....kbbk......."
	walk_a[15] = "....kmmmk......."
	var walk_b := idle.duplicate()
	var walk_c := idle.duplicate()
	walk_c[13] = ".....kbbbbk....."
	walk_c[14] = ".......kbbk....."
	walk_c[15] = ".......kmmmk...."
	var atk1 := [
		"................",
		"......kkkk......",
		".....khhhhk.....",
		"....khhhhhhk....",
		"....khssshhk....",
		"....kskssksk....",
		"....kssssssk....",
		".....kssssk..e..",
		"....kkGGGGkk.e..",
		"...kGLLLLLLGke..",
		"...kGLGGGGLGky..",
		"...kGLLLLLLGk...",
		"....kkGGGGkk....",
		".....kbbbbk.....",
		".....kb..bk.....",
		"....kmm..mmk....",
	]
	var atk2 := [
		"................",
		"......kkkk......",
		".....khhhhk.....",
		"....khhhhhhk....",
		"....khssshhk....",
		"....kskssksk....",
		"....kssssssk....",
		".....kssssk.....",
		"....kkGGGGkk....",
		"...kGLLLLLLGk...",
		"...kGLGGGGLGk.ee",
		"...kGLLLLLLGky..",
		"....kkGGGGkk....",
		".....kbbbbk.....",
		".....kb..bk.....",
		"....kmm..mmk....",
	]
	var dead := [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"...kkkk.........",
		"..khhhhkkkkkk...",
		"..khssssGGGGGkk.",
		"..ksssskbbbbkmm.",
		"...kkkk.kmmk....",
		"................",
	]
	_sheet("player", [idle, walk_a, walk_b, walk_c, atk1, atk2, idle, dead], 16, 16)


# ---------------------------------------------------------------- boar
# 20x14, urutan: idle, jalan 1, jalan 2, windup, charge, hurt, mati

func _boar() -> void:
	var idle := [
		"....................",
		"....................",
		"......PPPP..........",
		".....PPPPPP.........",
		"...PPPPPPPPPPP......",
		"..PPPPTTTTTTTTTP....",
		"..PPPTTTTTTTTTTPk...",
		"..PPTTTTTTTTTTTTk...",
		"..PPTTTTTTTTTTTTk...",
		"...PTTTTTTTTTTTTk...",
		"...TTTTT..TTTTTc....",
		"...TTTT....TTTTc....",
		"..kkkkk....kkkkk....",
		"....................",
	]
	var walk1 := idle.duplicate()
	walk1[11] = "...TTTT...TTTTTc...."
	walk1[12] = "..kkkkk....kkkkk...."
	walk1[13] = "...................."
	var walk2 := idle.duplicate()
	walk2[10] = "....TTTT..TTTTTc...."
	walk2[11] = "....TTT....TTTTc...."
	walk2[12] = "...kkkk....kkkkk...."
	var windup := idle.duplicate()
	windup[5] = "..PPPPTTTTTTTTTTP.r."
	windup[6] = "..PPPTTTTTTTTTTPk..."
	windup[7] = "..PPTTTTTTTTTTTTk..."
	windup[8] = "..PPTTTTTTTTTTTTk..."
	windup[9] = "...PTTTTTTTTTTTTk..."
	var charge := [
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"..PPPPTTTTTTTTTTTPP.",
		"..PPTTTTTTTTTTTTTTTk",
		"..PPTTTTTTTTTTTTTTTk",
		".PTTTTTTTTTTTTTTTTTk",
		".TTTTTT...TTTTTTTTc.",
		".TTTT......TTTTTTTc.",
		"kkkkkk.....kkkkkkk..",
		"....................",
	]
	var hurt := idle.duplicate()
	hurt[8] = "..PPTTTTTTTTTTTTk..."
	hurt[9] = "...PTTTTTTTTTTTTk..."
	var dead := [
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"..PPPTTTTTTTTTTT....",
		".PPPTTTTTTTTTTTTT...",
		".kkTTTTTTTTTTTTTTkk.",
		"..kkkkkkkkkkkkkkkk..",
		"....................",
	]
	_sheet("boar", [idle, walk1, walk2, windup, charge, hurt, dead], 20, 14)


# ---------------------------------------------------------------- lizard
# 20x14, urutan: idle, jalan 1, jalan 2, windup, serang, hurt, mati

func _lizard() -> void:
	var idle := [
		"....................",
		"....................",
		"....................",
		".........LLLL.......",
		"........LLLLLL......",
		".......LLLLLLLL.....",
		"...LLL.LLLLLLLLL....",
		"....LLLLLLLLLLLLL...",
		".....LLLLLLLLLLLLk..",
		"......LLLLLLLLLLLk..",
		".......LLLL..LLLL...",
		".......LLL....LLL...",
		"......kkkk....kkkk..",
		"...LLL..............",
	]
	var walk1 := idle.duplicate()
	walk1[11] = "......LLLL....LLL..."
	walk1[12] = ".....kkkk.....kkkk.."
	walk1[13] = "..LL................"
	var walk2 := idle.duplicate()
	walk2[11] = ".......LLL....LLL..."
	walk2[12] = "......kkkk....kkkk.."
	walk2[13] = "LLL................."
	var windup := idle.duplicate()
	windup[4] = "........LLLLLL.r...."
	windup[5] = ".......LLLLLLLL....."
	windup[8] = ".....LLLLLLLLLLLLk.."
	var strike := [
		"....................",
		"....................",
		"....................",
		"....................",
		"........LLLLL.......",
		".......LLLLLLL......",
		"...LL..LLLLLLLLL....",
		"....LLLLLLLLLLLLLL..",
		".....LLLLLLLLLLLLLk.",
		"......LLLLLLLLLLLLk.",
		".......LLLLLLLLLL...",
		".......LLL....LLL...",
		"......kkkk....kkkk..",
		"...LLL..............",
	]
	var hurt := idle.duplicate()
	hurt[8] = ".....LLLLLLLLLLLLk.."
	var dead := [
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"...LLLLLLLLLLLLL....",
		"..LLLLLLLLLLLLLLL...",
		"..kkLLLLLLLLLLLLLkk.",
		"...kkkkkkkkkkkkkk...",
		"....................",
		"....................",
	]
	_sheet("lizard", [idle, walk1, walk2, windup, strike, hurt, dead], 20, 14)
	# varian bara: palet lebih panas
	_sheet("lizard_fire", [idle, walk1, walk2, windup, strike, hurt, dead], 20, 14, {
		"L": Color("d95f2b"), "G": Color("5a2318"), "r": Color("ffe14d"),
	})


# ---------------------------------------------------------------- serigala
# 20x14, urutan: idle, jalan 1, jalan 2, windup, serang, hurt, mati

func _wolf() -> void:
	var idle := [
		"....................",
		"....................",
		"..............kk....",
		".............kggk...",
		"............kggggk..",
		"...........kgggggk..",
		"..kkkkkkkkkgggrgggk.",
		".kgggggggggggggggk..",
		".kggggggggggggggwk..",
		"..kgggggggggggggk...",
		"...kggk..kggk.kgk...",
		"...kggk..kggk.kgk...",
		"..kkkkk.kkkkk.kkk...",
		"....................",
	]
	var walk1 := idle.duplicate()
	walk1[11] = "..kggk....kggkkgk..."
	walk1[12] = "..kkkk....kkkkkkk..."
	var walk2 := idle.duplicate()
	walk2[11] = "....kggk.kggk.kgk..."
	walk2[12] = "...kkkk..kkkk.kkk..."
	var windup := idle.duplicate()
	windup[5] = "...........kgggggk.."
	windup[6] = "..kkkkkkkkkgggrgggk."
	windup[7] = ".kgggggggggggggggk.."
	windup[8] = ".kggggggggggggggwk.."
	windup[9] = "..kgggggggggggggk..."
	var strike := [
		"....................",
		"....................",
		".................kk.",
		"................kggk",
		"...............kgggk",
		"..kkkkkkkkkkkkkggggk",
		".kggggggggggggggggk.",
		".kgggggggggggggggggk",
		"..kggggggggggggggggk",
		"...kggggggggggggggk.",
		"....kggk..kggk.kgk..",
		"....kggk..kggk.kgk..",
		"...kkkkk.kkkkk.kkk..",
		"....................",
	]
	var hurt := idle.duplicate()
	hurt[8] = ".kgggggggggggggggk.."
	var dead := [
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....kkkkkkkkkkkk....",
		"...kgggggggggggggk..",
		"..kggggggggggggggwk.",
		".kkkkggkkggkkggkkkk.",
		"....................",
		"....................",
	]
	_sheet("wolf", [idle, walk1, walk2, windup, strike, hurt, dead], 20, 14, {
		"g": Color("8fa3b8"), "w": Color("e8f0f4"),
	})


# ---------------------------------------------------------------- boss
# 28x20, urutan: idle, idle, idle, windup, serang, idle, mati

func _boss() -> void:
	var idle := [
		"............................",
		"............................",
		"........................cc..",
		".......................kcck.",
		"......................kccck.",
		"..........cccc........kcck..",
		".........cccccc......kkkk...",
		"..ccccccLLLLcccccccLLLk.....",
		".cLLLLLLLLLLLLLLLLLLLLLk....",
		"..cLLLLLLLLLLLLLLLLLLLLk....",
		"..cLLLLLLLLLLLLLLLLLLLrk....",
		"..cLLLLLLLLLLLLLLLLLLLLk....",
		"...cLLLLLLLLLLLLLLLLLLLk....",
		"....cLLLLLLLLLLLLLLLLLk.....",
		".....cGLLLLLLLLLLLLLGk......",
		"......cGGLLGLLGLLGLLGk......",
		".......cGGc..cGGc..cGk......",
		".......cGGc..cGGc..cGk......",
		"......kkkkk.kkkkk.kkkk......",
		"............................",
	]
	var windup := [
		"............................",
		"............................",
		".....................cccc...",
		"....................kcccck..",
		".....................kcck...",
		"..........cccc.......kcck...",
		".........cccccc.....kkkk....",
		"..ccccccLLLLcccccccLLLk.....",
		".cLLLLLLLLLLLLLLLLLLLLLk....",
		"..cLLLLLLLLLLLLLLLLLLLLk....",
		"..cLLLLLLLLLLLLLLLLLLrrk....",
		"..cLLLLLLLLLLLLLLLLLLrk.....",
		"...cLLLLLLLLLLLLLLLLLLLk....",
		"....cLLLLLLLLLLLLLLLLLk.....",
		".....cGLLLLLLLLLLLLLGk......",
		"......cGGLLGLLGLLGLLGk......",
		".......cGGc..cGGc..cGk......",
		".......cGGc..cGGc..cGk......",
		"......kkkkk.kkkkk.kkkk......",
		"............................",
	]
	var attack := [
		"............................",
		"............................",
		"............................",
		"......................cccc..",
		".....................kcccck.",
		"..........cccc........kcck..",
		".........cccccc......kkkk...",
		"..ccccccLLLLcccccccLLLk.....",
		".cLLLLLLLLLLLLLLLLLLLLLk....",
		"..cLLLLLLLLLLLLLLLLLLLLk....",
		"..cLLLLLLLLLLLLLLLLLLLrk....",
		"..cLLLLLLLLLLLLLLLLLLLLk....",
		"...cLLLLLLLLLLLLLLLLLLLk....",
		"....cGLLLLLLLLLLLLLLLLk.....",
		".....cGGLLLLLLLLLLLLLGk.....",
		"......cGGLLGLLGLLGLLGk......",
		".......cGGc..cGGc..cGk......",
		".......cGGc..cGGc..cGk......",
		"......kkkkk.kkkkk.kkkk......",
		"............................",
	]
	var dead := [
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		".......cc...................",
		"......cccc..................",
		"..ccccLLLLcccccccccccc......",
		".cLLLLLLLLLLLLLLLLLLLLk.....",
		".cGGLLLLLLLLLLLLLLLLLLk.....",
		"..cGGGGcGGGGcGGGGGGGGk......",
		"...kkkkkkkkkkkkkkkkkk.......",
		"............................",
		"............................",
		"............................",
		"............................",
	]
	_sheet("dragon", [idle, idle, idle, windup, attack, idle, dead], 28, 20)
	# varian bayangan: palet gelap
	_sheet("dragon_shadow", [idle, idle, idle, windup, attack, idle, dead], 28, 20, {
		"L": Color("6b4a8f"), "G": Color("3d2a52"), "c": Color("d8c8e8"), "r": Color("ff4d6d"),
	})


# ---------------------------------------------------------------- tiles

func _tiles() -> void:
	_tile("tile_grass", PAL["2"], [PAL["1"], PAL["3"]], 0.22, 7)
	_tile("tile_grass_alt", PAL["2"], [PAL["3"]], 0.10, 12)
	_tile("tile_dirt", PAL["4"], [PAL["5"], PAL["6"]], 0.25, 3)
	_tile("tile_water", PAL["n"], [PAL["N"], PAL["u"]], 0.12, 9)
	_tile("tile_stone", PAL["7"], [PAL["8"], PAL["d"]], 0.28, 21)
	_tile("tile_lava", Color("b83322"), [Color("e67e22"), Color("f6d04d"), Color("8f2d3a")], 0.34, 55)


# ---------------------------------------------------------------- props

func _props() -> void:
	var tree := [
		"........................",
		"..........GGGG..........",
		"........GGLLLLGG........",
		".......GLLLLLLLLG.......",
		"......GLLLGLLGLLLG......",
		"......GLLLLLLLLLLG......",
		"..GGG.GLLLLLLLLLLG.GGG..",
		".GLLLG.GLLLGLLGLL.GLLLG.",
		".GLLLLGGLLLLLLLLGGLLLLG.",
		"..GLLLGGLLLLLLLLGGLLLG..",
		"...GGG.GLLLLLLLLG.GGG...",
		".......GGLLLLLLGG.......",
		".........GGLLGG.........",
		"..........GbbG..........",
		"..........GbbG..........",
		"..........GbbG..........",
		"..........GbbG..........",
		"..........GbbG..........",
		"..........GbbG..........",
		".........GGbbGG.........",
		"........GGbbbbGG........",
		"........G6bbbb6G........",
		"........G6bbbb6G........",
		".........G6666G.........",
	]
	_sheet("tree", [tree], 24, 24)

	var rock := [
		"................",
		"................",
		"................",
		".....kkkkk......",
		"....k88888k.....",
		"...k8877778k....",
		"..k88777777k....",
		"..k877777778k...",
		".k87777777778k..",
		".k77777777777k..",
		"..kkkkkkkkkkkk..",
		"................",
	]
	_sheet("rock", [rock], 16, 12)

	var bush := [
		"................",
		"................",
		"......GGGG......",
		"....GGLLLLGG....",
		"...GLLLLLLLLG...",
		"..GLLGLLLLGLLG..",
		"..GLLLLLLLLLLG..",
		"...GGLLLLLLGG...",
		".....GGGGGG.....",
		"................",
	]
	_sheet("bush", [bush], 16, 10)

	var tent := [
		"........................",
		"..........yy............",
		".........yyyy...........",
		"........yyyyyy..........",
		".......yyyyyyyy.........",
		"......yyoooooo yy.......",
		".....yyoooooooooyy......",
		"....yyoooooooooooyy.....",
		"...yyooooooooooooooyy...",
		"..yyoooooooooooooooyy...",
		"..yoooooooooooooooooy...",
		"..yoooooookkkooooooo y..",
		"..yoooooookkk ooooooy...",
		"..yoooooo kkk oooooy....",
		"..kkkkkkkkkkkkkkkkkk....",
	]
	_sheet("tent", [tent], 24, 15)

	var fire := [
		"................",
		"................",
		"......r.........",
		".....rr.........",
		".....rrr..o.....",
		"....oorr..oo....",
		"....oorrr oo....",
		"...ooyrrrooo....",
		"...ooyyyyyoo....",
		"....oyyyyyo.....",
		"...bkbbbbbk.....",
		"..bbbbbbbbbb....",
		"...bkbbbbbk.....",
		"................",
	]
	_sheet("campfire", [fire], 16, 14)

	var board := [
		"................",
		"....kkkkkkkk....",
		"...kbbbbbbbbk...",
		"...kb555555bk...",
		"...kb5kkkk5bk...",
		"...kb5k55k5bk...",
		"...kb5k55k5bk...",
		"...kb5kkkk5bk...",
		"...kb555555bk...",
		"...kbbbbbbbbk...",
		"......kbbk......",
		"......kbbk......",
		"......kbbk......",
		"......kbbk......",
		".....kkbbkk.....",
		"....k666666k....",
	]
	_sheet("board", [board], 16, 16)

	var anvil := [
		"................",
		"................",
		"................",
		"....kkkkkkkk....",
		"...kddddddddk...",
		"..kddddddddddk..",
		"...kkkddddkkk...",
		"......kddk......",
		"......kddk......",
		".....kddddk.....",
		"....kkkkkkkk....",
		"................",
	]
	_sheet("anvil", [anvil], 16, 12)

	var bomb_world := [
		"................",
		".......y........",
		"......y.........",
		".....kk.........",
		"....kkkkkkk.....",
		"...kmmmmmmmk....",
		"..kmmwwmmmmmk...",
		"..kmmwmmmmmmk...",
		"..kmmmmmmmmmk...",
		"..kmmmmmmmmmk...",
		"...kmmmmmmmk....",
		"....kkkkkkk.....",
		"................",
	]
	_sheet("bomb_world", [bomb_world], 16, 13)

	var trap_world := [
		"................",
		"................",
		"..k..........k..",
		"..kk........kk..",
		"..kkk......kkk..",
		"..kkkkkkkkkkkk..",
		"..k.k.k.k.k.k...",
		"...kkkkkkkkkk...",
		"................",
	]
	_sheet("trap_world", [trap_world], 16, 9)


# ---------------------------------------------------------------- efek

func _fx() -> void:
	var arrow := [
		"............",
		"..kkkkkkkk..",
		".kwwwwwwwwyk",
		"..kkkkkkkk..",
		"............",
		"............",
	]
	_sheet("arrow", [arrow], 12, 6)

	var spike := [
		"........",
		"...kk...",
		"..kLLk..",
		"..kLLk..",
		".kLLLLk.",
		".kLLLLk.",
		"kkLLLLkk",
		"kkkkkkkk",
	]
	_sheet("spike", [spike], 8, 8)

	var spark := [
		".ww.",
		"wwww",
		"wwww",
		".ww.",
	]
	_sheet("spark", [spark], 4, 4)


# ---------------------------------------------------------------- npc

func _npcs() -> void:
	var smith := [
		"................",
		"......kkkk......",
		".....khhhhk.....",
		"....khhhhhhk....",
		"....khsssshk....",
		"....kskssksk....",
		"....kssssssk....",
		".....kssssk.....",
		"....kkbbbbkk....",
		"...kboooooobk...",
		"...kboooooobk.e.",
		"....kkbbbbkk..e.",
		".....kbbbbk.....",
		".....kb..bk.....",
		".....kb..bk.....",
		"....kmm..mmk....",
	]
	var villager := [
		"................",
		"....kkkkkkkk....",
		".....khhhhk.....",
		"....khhhhhhk....",
		"....khsssshk....",
		"....kskssksk....",
		"....kssssssk....",
		".....kssssk.....",
		"....kkGGGGkk....",
		"...kGLLLLLLGk...",
		"...kGLLLLLLGk...",
		"....kkGGGGkk....",
		".....kbbbbk.....",
		".....kb..bk.....",
		".....kb..bk.....",
		"....kmm..mmk....",
	]
	_sheet("npcs", [smith, villager], 16, 16)


# ---------------------------------------------------------------- icons
# 12x12: pedang, hindar, ramuan, interaksi, pause, hati, stamina, koin, taring

func _icons() -> void:
	var sword := [
		"..........ek",
		".........eke",
		"........ekek",
		".......ekek.",
		"......ekek..",
		".....ekek...",
		"..y.ekek....",
		"...yek......",
		"..byy.......",
		".bby........",
		"bb..........",
		"............",
	]
	var dodge := [
		"............",
		"............",
		"......wwww..",
		".....wwwwww.",
		"..wwwwwwwwww",
		"...wwwwwwww.",
		"..wwwwww....",
		".....wwww...",
		"......wwww..",
		"............",
		"............",
		"............",
	]
	var potion := [
		"............",
		".....gg.....",
		".....gg.....",
		"....kkkk....",
		"...krrrrk...",
		"..krrrrrrk..",
		"..krrwrrrk..",
		"..krrrrrrk..",
		"..krrrrrrk..",
		"...krrrrk...",
		"....kkkk....",
		"............",
	]
	var hand := [
		"............",
		"............",
		"..s.........",
		"..ss..s.....",
		"..sss.ss....",
		"..sssssss...",
		".sssssssss..",
		".sssssssss..",
		"..sssssss...",
		"...sssss....",
		"............",
		"............",
	]
	var pause := [
		"............",
		"............",
		"............",
		"...ww..ww...",
		"...ww..ww...",
		"...ww..ww...",
		"...ww..ww...",
		"...ww..ww...",
		"............",
		"............",
		"............",
		"............",
	]
	var heart := [
		"............",
		"..rr..rr....",
		".rrrrrrrr...",
		".rrrrrrrr...",
		".rrrrrrrr...",
		"..rrrrrr....",
		"...rrrr.....",
		"....rr......",
		"............",
		"............",
		"............",
		"............",
	]
	var bolt := [
		"............",
		"......yy....",
		".....yy.....",
		"....yy......",
		"...yyyyyy...",
		"......yy....",
		".....yy.....",
		"....yy......",
		"...yy.......",
		"............",
		"............",
		"............",
	]
	var coin := [
		"............",
		"....kkkk....",
		"...kyyyyk...",
		"..kyyyyyyk..",
		"..kyykyyyk..",
		"..kyykyyyk..",
		"..kyykyyyk..",
		"..kyyyyyyk..",
		"...kyyyyk...",
		"....kkkk....",
		"............",
		"............",
	]
	var tusk := [
		"............",
		"........kk..",
		".......kcck.",
		"......kcck..",
		".....kcck...",
		"....kcck....",
		"...kcck.....",
		"...kck......",
		"...kk.......",
		"............",
		"............",
		"............",
	]
	var bomb := [
		"............",
		"......yy....",
		".....y......",
		"....kkkk....",
		"...kmmmmk...",
		"..kmmwwmmk..",
		"..kmmwwmmk..",
		"..kmmmmmmk..",
		"...kmmmmk...",
		"....kkkk....",
		"............",
		"............",
	]
	var trap := [
		"............",
		"............",
		"..k......k..",
		"..kk....kk..",
		"..kkkkkkkk..",
		".kkkkkkkkkk.",
		"..k.k.k.k...",
		"..kkkkkkkk..",
		"............",
		"............",
		"............",
		"............",
	]
	_sheet("icons", [sword, dodge, potion, hand, pause, heart, bolt, coin, tusk, bomb, trap], 12, 12)


# ---------------------------------------------------------------- app icon

func _app_icon() -> void:
	var art := [
		"................",
		"................",
		"..kkkkkkkkkkkk..",
		"..kGGGGGGGGGGk..",
		"..kGppppppppGk..",
		"..kGppkppkppGk..",
		"..kGppppppppGk..",
		"..kGpppkkpppGk..",
		"..kGcppppppcGk..",
		"..kGccpppccGGk..",
		"..kGGccccccGGk..",
		"..kGGGccccGGGk..",
		"..kGGGGGGGGGGk..",
		"..kkkkkkkkkkkk..",
		"................",
		"................",
	]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 16:
		var line: String = art[y]
		for x in 16:
			var ch := line.substr(x, 1)
			if PAL.has(ch):
				img.set_pixel(x, y, PAL[ch])
	img.resize(64, 64, Image.INTERPOLATE_NEAREST)
	img.save_png("res://icon.png")
