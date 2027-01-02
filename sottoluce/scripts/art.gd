extends RefCounted
## Pixel art originale: ogni sprite è metà disegno, specchiato e contornato dal codice.

const PAL := {
	"k": "000000", "w": "ffffff", "s": "ffd9b0", "e": "1a1030", "r": "c0304a", "R": "7a1f33",
	"b": "4fd8ff", "B": "2269b8", "o": "ffb347", "O": "b5651d", "p": "d68bff", "P": "6c3fa8",
	"g": "7fae6d", "G": "3f6b45", "y": "ffe36b", "Y": "d9a520", "a": "c7ced8", "A": "6d7788",
	"n": "9a6a45", "N": "5c3a28", "i": "6f7bff", "I": "333a9a", "c": "f0e6c8", "C": "b5a67e",
	"t": "72d6c3", "T": "347e80", "v": "c89bff", "V": "7251a3",
}

const SPRITES := {
	"Nina": ["....BBBB", "..BBbbbb", ".BbbbbbB", ".BbBssss", ".BBsssss", ".Bssesss", ".Bssesss", ".BBsssss",
		"..Brrrrr", "..bbrrrr", ".bbbbbbb", ".sbbbbbB", ".sBbbbbB", "..BBBBBB", "...BBB..", "...BBB..", "..NNNN..", "........"],
	"Bruno": ["....OOOO", "..OOoooo", ".Ooooooo", ".OOOOOOO", ".OOsssss", "..Ssesss", "..ssesss", "..NNssss",
		".aaNNNNN", "aaaoNNoo", "aAooooaa", "sAOoooaa", "ssOOOOYY", "..OOOOOO", "..NNNN..", "..NNNN..", ".NNNNN..", "........"],
	"Pix": [".......P", "......PP", ".....PPp", "....PPpp", "...PPppp", "PPPPPPPP", ".PPccccc", "..ccecec",
		"..cceccc", "...ccccc", "..pppyyy", ".ppppppy", ".cpppppp", "..PppppP", "..PPPPPP", "....cc..", "...PPP..", "........"],
	"Ada": ["........", "....aaaa", "...aaaaa", "..aaaaaa", "..aassss", "..asssss", "..aseess", "..assssr",
		"...GGccc", "..gggGcc", ".gggggcc", ".sgggccc", ".sgggccc", "..gggccc", "..GGGGGG", "..GGGGGG", "...NNN..", "........"],
	"Tilde": ["....pppp", "...ppppp", "..pppppp", "..ppssss", "..pssess", "..psssss", "...ccccc", "..cYcccc",
		".ccYYccc", ".ccccccc", "..cccccY", "...ccccc", "...ccccc", "..YYYYYY", "..YNNYY.", "...NNN..", "...NN...", "........"],
	"Oreste": ["........", "...NNNNN", "..NNNNNN", ".NNNNNNN", "..ssssss", "..ssesss", "..ssesss", "..NNNNNN",
		"..yNNNNN", ".rrrwwww", "rrrrwwww", "srrrwwww", "srRrwwww", "..RRwwww", "..RRRRRR", "..NNNN..", ".NNNNN..", "........"],
	"Madama Filanda": ["..........", "..c.......", "...c......", "....c.PPPP", ".....PPppp", "....Pppppp", "...PppPppp", "..PppppPwe",
		"..PpPpppPp", "..PppPpppp", "..PpppPPpr", "...PppppPP", "....PPpppp", "......PPPP", ".......c..", "......c...", ".....NN...", ".........."],
	"Corvo Postino": ["..........", "......rrrr", ".....rrrrr", ".....rrYrr", "......kkkk", ".....kkkkk", ".....kkwek", "..k..kkkoo",
		".kk.kkkkko", "kkkkkkkkkk", "kkkkkkkccc", "kk.kkkkcrc", "k..kkkkccc", "....kkkkkk", ".....kkkkk", "......o...", ".....ooo..", ".........."],
	"Fornace": ["........aa", "........AA", "........AA", "..AAAAAAAA", "..Aaaaaaaa", "..Aaawwaaa", "..Aaaweaaa", "..Aaaaaaaa",
		"..Aakkkkkk", "..Aakyoyoy", "..Aakooooo", "..Aakroror", "..Aakkkkkk", "..Aaaaaaaa", "..AAAAAAAA", "..AA......", ".AAA......", ".........."],
	"Carillon": [".........w", "........ww", ".......pss", ".......pse", "........ss", "......pppp", "....pppppp", ".........s",
		"..YYYYYYYY", "..YyyyyyyY", "..YyweyyyY", "..YyyyyyyY", "..YyykkkkY", "..YyyyyyyY", "..YYYYYYYY", "..NNNNNNNN", "...NN.....", ".........."],
	"Riflesso": ["......YYYY", "....YYyyyy", "...Yyyiiii", "..Yyiiiiii", "..Yyiwiiii", ".Yyiiwiiii", ".Yyiwweiii", ".Yyiiweiii",
		".Yyiiiiiii", ".Yyiiiiiii", ".Yyiiikkkk", "..Yyiiiiii", "..Yyiiiiii", "...Yyyiiii", "....YYyyyy", "......YYYY", "........YY", "......YYYY"],
	"Goccia": [".........i", ".........i", "........ii", ".......iii", "......iiii", ".....iiiii", "....iiiiii", "...iiwiiii",
		"..iiwiiiii", "..iiiiwwii", ".iiiiiweii", ".iiiiiwwii", ".iiiiiiiii", ".Iiiiiikkk", ".IIiiiiiik", "..IIiiiiii", "...IIIIIII", "IIIIIIIIII"],
	"Falena": ["..........", ".......N..", "CC......N.", "CCCC.....N", "CccCC...NN", "Ccccc..NNN", "CccwcC.Nyy", "CcwwcccNye",
		"CccwccCNNN", "CcccccCNnn", ".CCccCCNNN", "..CCCC.Nnn", "..CccC.NNN", ".CcccC.Nnn", ".CccC...NN", ".CCC.....N", "..........", ".........."],
	"Tomo": ["..........", "..RRRRRRRR", "..Rrrrrrrr", "..RrccccccR", "..Rrcwwccc", "..Rrcwecc.", "..Rrccccccc", "..Rrrrrrrr",
		"..Rrkkkkkk", "..Rrkwkwkw", "..Rrkkkkkk", "..Rrkkrrrr", "..Rrkwkwkw", "..Rrrrrrrr", "..RYrrrrrr", "..RRRRRRRR", "....NN....", "...NNN...."],
	"Ragno": ["..........", "..........", "I.........", "II....IIII", ".I...IIIII", ".II.IIrIrI", "..IIIIIIII", "III.IIrIrI",
		"I..IIIIIII", "..IIIIIIII", ".II.IIIwII", ".I..IIIwII", "II...IIIII", "I...II.III", "...II.....", "...I......", "..........", ".........."],
	"Candelotto": [".........y", "........yo", ".......yoo", ".......ooo", "........oo", ".........k", "....cccccc", "....cccccc",
		"....cCcccc", "....ccwecc", "....ccweCc", "....cccccc", "..ccccccck", "..c.cCcccc", "....cccccc", "....CCCCCC", "..YYYYYYYY", "...YYYYYYY"],
	"Pipistrello": ["..........", ".......P..", "......PP..", "P.....PPPP", "PP....PPPP", "PPP...PryP", "PPPP..PPPP", "PPPPP.PPkk",
		"PPPPPPPPwk", "PPPPPPPPPP", "PP.PPPPPPP", "P..PP.PPPP", "...P...PPP", "........PP", "........N.", "..........", "..........", ".........."],
	"Archivista": ["......RRRR", ".....Rrrrr", ".....Rrrrr", "....RRRRRR", "....cccccc", "...cYYYccc", "...cYweYcc", "...ccYYYcc",
		"....cccccC", "..NNCCCCCC", ".NnnnnCCCC", ".NncnnnCCn", "NncccnnnCn", "NnccccnnnY", "NnncnnnnnY", ".NNNNNNNNN", "..NNNNNNNN", "NNNNNNNNNN"],
	"Talpone": ["..........", "......yyyy", ".....yYYYY", "....YYYYYw", "..NNNNNNNN", ".Nnnnnnnnn", ".Nnnwennnn", ".Nnneennnn",
		"Nnnnnnnrrr", "NnnnnNrrrr", "Nnncnnnnnn", "Nnnccnkwkw", "ssNnnnnccc", "sssNnnnccc", "s.sNnnnccc", "..NNnnnccc", "...NNNNNNN", "..sss....."],
	"Custode": [".........Y", "......YYYY", "....YY....", "...Y.PPPPP", "...YPPkkkk", "...YPkkkkk", "....PkkwYk", "....PkkkYk",
		"....PPkkkk", "...PPPPcCc", "..PPPPPPcC", ".PPPIPPPPc", ".PIPPPPyPP", "ssIPPPPPPP", "ssIPPPPyPP", ".IIPPPPPPP", ".IPPPPPPPP", "IIIIIIIIII"],
	"Sentinella del Cuore": ["....aaaaaa", "...aAAAAAA", "..aAAkkAAA", ".aAAaYYaAA", ".aAayyyYAA", ".aAyywyyAA", "..aAyyyyA.", "...aYYYaa.", "...NNaaNN.", "..NNNaaNN.", "..NaaaaaN.", "...NNaaNN.", "...NaaNN..", "..NNNNNN..", ".NNNNNNNN.", "NNNNNNNNNN", "..NNNNNN..", "...NNNN..."],
	"Spettro di Cera": [".......y", "......yo", ".....yoo", "....cccc", "...ccwcc", "...ccwec", "...ccccc", "..ccyccc",
		"..cyyccc", "..cccccc", "..ccyccc", "...ccccc", "...c.c.c", "....c..c", "........", "........", "........", "........"],
	"Eco di Vetro": ["......bb", ".....bwb", "....bBBb", "...bBwwB", "..bBwbwB", "..bBwewB", "..bBBbbB", "...bBBb.",
		"...bwbB.", "..bBwwBb", ".bBwbwBb", "..bBBbbB", "...bBBb.", "....bB..", ".....b..", "........", "........", "........"],
	"Lanterna Errante": ["......AA", ".....Ayy", "....Ayyy", "...AYyyy", "..AYywyY", "..AYyweY", "..AYyyyy", "..AYyyYY",
		"..AYyoyY", "..AYoooo", "..AYyoyY", "..AYyyYY", "...AYYY.", "....AA..", ".....A..", "....AA..", "........", "........"],
	"Lucciola": ["........", "...kk...", "..keek..", ".kkkkkk.", ".kaaaak.", "kaayyaak", "kayyyyak", "kayYyyak", "kayyyyak", "kaayyaak", ".kyyyyk.", ".kkyykk.", "..kkkk..", "...kk...", "........", "........", "........", "........"],
	"Granchio di Sale": ["..........", "...t..t...", "..tttttt..", ".tTTttTTt.", "tTTttttTTt", ".tTttttTt..", "..TttttT...", ".Tt......T.", "TT........T", "..........", ".........."],
	"Medusa di Vetro": ["....v...", "...vvv..", "..vVvvv.", ".vvvwwv.", ".vvvwev.", "..vvvv..", ".v.V.v.V", "v..V..V..", "...V.V...", "...V.V...", "....V....", ".........."],
	"Riccio di Corallo": ["........", "...rr...", "..rRRr..", ".rrRRrr.", "rrRRRRrr", ".rRYYRr.", "..YYYY..", ".Y....Y.", "Y......Y", "........", "........"],
	"Nautilo Abissale": ["......bb", "....bbBB", "...bBBbb", "..bbccbb", ".bbccwbb", "bbccwecc", ".bbccbb.", "..bBBB..", "...bb...", "....b...", "........"],
	"Ombra di Marea": [".....VVV..", "....VvvvV.", "...VvvvVvV", "..VvvvwevvV", ".VvvvVvvvV.", "VvvVvvvVvvV", ".VvvvVvvvV.", "..VvvvVvvV..", "...VVVVVV...", "....VVVV....", "....vv.vv...", "...vv...vv..", "..VV.....VV."],
	"Sirena di Corallo": [".....ttt...", "....tTTTt..", "...ttttttt.", "..tTttwettTt", ".tTttttttttTt", "ttttTttTttttT", ".ttttttttttt.", "..TTtttttTT..", "...tttTttt...", "....ttttt....", "...t..t..t...", "..TT......TT.."],
}

const ICONS := {
	"ATTACCA": ["........w", ".......ww", "......ww.", ".....ww..", ".O..ww...", "..Oww....", "..OO.....", ".NOOO....", "NN......."],
	"AGISCI": ["....y....", "....y....", "...yyy...", "yyyyyyyyy", "..yyyyy..", "...yyy...", "..yy.yy..", ".yy...yy.", "........."],
	"ABILITÀ": ["..p......", ".ppp...p.", "..p...ppp", "...w...p.", "..www....", ".wwwww...", "..www..p.", "...w..ppp", ".......p."],
	"OGGETTO": ["...nnn...", "..n...n..", ".NNNNNNN.", "nnnnnnnnn", "nnnYYYnnn", "nnnnnnnnn", "nnnnnnnnn", ".nnnnnnn.", "........."],
	"PIETÀ": [".......ww", ".....wwww", "...wwwwaw", "..wwwaww.", ".wwawwww.", ".wawww...", ".aww.....", "a........", "........."],
	"DIFENDI": ["aaaaaaaaa", "abbbbbbba", "abbbwbbba", "abbwwwbba", "abbbwbbba", ".abbbbba.", "..abbba..", "...aba...", "....a...."],
}

static var _cache := {}


static func _make(rows: Array, mirror: bool, outline: bool) -> ImageTexture:
	var half := 0
	for r in rows:
		half = maxi(half, r.length())
	if mirror:
		half = 10 if half > 8 else 8
	var w := half * 2 if mirror else half
	var img := Image.create_empty(w + 2, rows.size() + 2, false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var line: String = rows[y].substr(0, half)
		for x in line.length():
			var ch := line[x].to_lower() if line[x] == "S" else line[x]
			if PAL.has(ch):
				img.set_pixel(x + 1, y + 1, Color(PAL[ch]))
				if mirror:
					img.set_pixel(w - x, y + 1, Color(PAL[ch]))
	if outline:
		var src := img.duplicate() as Image
		for y in img.get_height():
			for x in img.get_width():
				if src.get_pixel(x, y).a > 0.0:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q: Vector2i = Vector2i(x, y) + d
					if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and src.get_pixel(q.x, q.y).a > 0.0:
						img.set_pixel(x, y, Color("0b0714"))
						break
	return ImageTexture.create_from_image(img)


static func sprite(n: String, frame := 0) -> ImageTexture:
	var key := "%s%d" % [n, frame]
	if not _cache.has(key):
		var tex := _make(SPRITES[n], true, true)
		if frame > 0:
			# Passo: solleva di un pixel la gamba sinistra o destra.
			var img := tex.get_image()
			var w := img.get_width()
			var h := img.get_height()
			var x0 := 0 if frame == 1 else w / 2
			var part := img.get_region(Rect2i(x0, h - 5, w / 2, 5))
			img.fill_rect(Rect2i(x0, h - 5, w / 2, 5), Color(0, 0, 0, 0))
			img.blit_rect(part, Rect2i(0, 0, w / 2, 5), Vector2i(x0, h - 6))
			tex = ImageTexture.create_from_image(img)
		_cache[key] = tex
	return _cache[key]


static func icon(n: String) -> ImageTexture:
	var key := "icona_" + n
	if not _cache.has(key):
		_cache[key] = _make(ICONS[n], false, false)
	return _cache[key]
