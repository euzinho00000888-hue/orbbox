package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import openfl.display.BitmapData;
import openfl.display.GradientType;
import openfl.display.Shape;
import openfl.display.SpreadMethod;
import openfl.geom.Matrix;
import openfl.utils.Assets;

/**
 * Tela de carregamento do Haxe (Update 0.0.4).
 * Fundo azul escuro com vinheta, logo do Haxe no centro e barra roxa no rodape.
 * Quando a barra enche toca o som do Flixel e o jogo abre o menu.
 */
class SplashState extends FlxState {
	// cores do logo do Haxe: amarelo, vermelho, ciano, azul, verde
	static var PIECES = [0xFFFFC233, 0xFFF5274D, 0xFF00D1FC, 0xFF3944FF];
	static inline var GREEN = 0xFF00B822;
	static inline var BAR_COLOR = 0xFF5C65E8;
	static inline var BAR_H = 16;
	static inline var LOAD_TIME = 9.9; // segundos ate a barra encher
	static inline var HOLD_TIME = 0.7; // pausa com a barra cheia (deixa o som tocar)

	var bar:FlxSprite;
	var t:Float = 0;
	var finished = false;
	var leaving = false;
	var holdT:Float = 0;

	override public function create():Void {
		super.create();
		bgColor = 0xFF000B14;
		FlxG.save.bind("orbbox");
		Prefs.load();

		// fundo: gradiente radial azul com vinheta escura
		var bg = new FlxSprite().loadGraphic(makeBackground(FlxG.width, FlxG.height), false, 0, 0, true);
		bg.antialiasing = true;
		add(bg);

		// logo do Haxe (4 pecas + losango verde), centralizado
		var size = 360; // tamanho do logo na tela
		var canvas = size + 16;
		var cx = FlxG.width / 2 - canvas / 2;
		var cy = FlxG.height / 2 - canvas / 2;
		for (i in 0...4) {
			var p = new FlxSprite(cx, cy).loadGraphic(drawPiece(canvas, size, i), false, 0, 0, true);
			pop(p, 0.15 + i * 0.12);
		}
		var mid = new FlxSprite(cx, cy).loadGraphic(drawCenter(canvas, size), false, 0, 0, true);
		pop(mid, 0.65);

		// barra de carregamento no rodape
		bar = new FlxSprite(0, FlxG.height - BAR_H).makeGraphic(FlxG.width, BAR_H, BAR_COLOR);
		bar.origin.x = 0;
		bar.scale.x = 0;
		add(bar);
	}

	function pop(s:FlxSprite, delay:Float):Void {
		s.antialiasing = true;
		s.scale.set(0, 0);
		add(s);
		FlxTween.tween(s.scale, {x: 1, y: 1}, 0.35, {startDelay: delay, ease: FlxEase.backOut});
	}

	/** Fundo azul com centro mais claro e bordas quase pretas. */
	static function makeBackground(w:Int, h:Int):BitmapData {
		var sh = new Shape();
		var m = new Matrix();
		m.createGradientBox(w * 1.35, h * 1.6, 0, w / 2 - w * 1.35 / 2, h / 2 - h * 1.6 / 2);
		sh.graphics.beginGradientFill(GradientType.RADIAL, [0x014A83, 0x013765, 0x00203C, 0x000B14], [1, 1, 1, 1], [0, 90, 170, 255], m,
			SpreadMethod.PAD);
		sh.graphics.drawRect(0, 0, w, h);
		sh.graphics.endFill();
		var bd = new BitmapData(w, h, false, 0xFF000B14);
		bd.draw(sh, null, null, null, null, true);
		return bd;
	}

	// ---- logo do Haxe ----
	// Coordenadas em unidades onde a metade do logo = 139 (centro em 0,0).
	// Peca do canto superior esquerdo; as outras sao a mesma peca girada em 90 graus.
	static inline var U = 139.0;
	static inline var D = 98.0; // meia-diagonal do losango central

	static function rot(i:Int, x:Float, y:Float):{x:Float, y:Float} {
		var px = x, py = y;
		for (_ in 0...i) {
			var nx = -py;
			py = px;
			px = nx;
		}
		return {x: px, y: py};
	}

	static function drawPiece(canvas:Int, size:Int, i:Int):BitmapData {
		var k = (size / 2) / U;
		var c = canvas / 2;
		var sh = new Shape();
		var g = sh.graphics;
		inline function pt(x:Float, y:Float)
			return rot(i, x, y);
		var a = pt(-U, -U);
		var b = pt(-80, -U);
		var cc = pt(-35, -U + 2);
		var d = pt(0, -D);
		var e = pt(-D, 0);
		var f = pt(-U + 2, -35);
		var h = pt(-U, -80);
		g.beginFill(PIECES[i] & 0xFFFFFF, 1);
		g.moveTo(c + a.x * k, c + a.y * k);
		g.lineTo(c + b.x * k, c + b.y * k);
		g.curveTo(c + cc.x * k, c + cc.y * k, c + d.x * k, c + d.y * k);
		g.lineTo(c + e.x * k, c + e.y * k);
		g.curveTo(c + f.x * k, c + f.y * k, c + h.x * k, c + h.y * k);
		g.lineTo(c + a.x * k, c + a.y * k);
		g.endFill();
		var bd = new BitmapData(canvas, canvas, true, 0x00000000);
		bd.draw(sh, null, null, null, null, true);
		return bd;
	}

	static function drawCenter(canvas:Int, size:Int):BitmapData {
		var k = (size / 2) / U;
		var c = canvas / 2;
		var r = (D + 1) * k; // 1 unidade a mais para nao deixar fresta entre as pecas
		var sh = new Shape();
		sh.graphics.beginFill(GREEN & 0xFFFFFF, 1);
		sh.graphics.moveTo(c, c - r);
		sh.graphics.lineTo(c + r, c);
		sh.graphics.lineTo(c, c + r);
		sh.graphics.lineTo(c - r, c);
		sh.graphics.lineTo(c, c - r);
		sh.graphics.endFill();
		var bd = new BitmapData(canvas, canvas, true, 0x00000000);
		bd.draw(sh, null, null, null, null, true);
		return bd;
	}

	/**
	 * Toca o flixel.ogg do HaxeFlixel. O id do asset leva a extensao
	 * (flixel/sounds/flixel.ogg = assets/flixel/sounds/ no APK), por isso testa alguns nomes.
	 */
	function playFlixelSound():Void {
		var ids = [
			"flixel/sounds/flixel.ogg",
			"flixel/sounds/flixel",
			"assets/flixel/sounds/flixel.ogg",
			"assets/sounds/flixel.ogg",
			"flixel/sounds/flixel.mp3"
		];
		for (id in ids) {
			if (!Assets.exists(id))
				continue;
			try {
				var snd = FlxG.sound.load(id);
				snd.persist = true; // nao corta o som quando troca de tela
				snd.play();
			} catch (e:Dynamic) {}
			return;
		}
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		t += elapsed;

		// pula direto para o fim se tocar na tela
		if (!finished && t > 0.5 && t < LOAD_TIME && Tap.any())
			t = LOAD_TIME;

		var p = Math.min(1, t / LOAD_TIME);
		bar.scale.x = FlxEase.quadInOut(p);

		if (p >= 1 && !finished) {
			finished = true;
			playFlixelSound(); // terminou de carregar
		}
		if (finished && !leaving) {
			holdT += elapsed;
			if (holdT >= HOLD_TIME) {
				leaving = true;
				FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() FlxG.switchState(new MenuState()));
			}
		}
	}
}
