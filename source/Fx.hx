package;

import flixel.FlxState;
import flixel.effects.particles.FlxEmitter;
import flixel.effects.particles.FlxParticle;
import openfl.display.BitmapData;
import openfl.display.BlendMode;
import openfl.display.Shape;

/** Efeitos visuais do HaxeFlixel (so o que ja vem no flixel: FlxEmitter, camera e tweens). */
class Fx {
	/** Cores do logo do Haxe: amarelo, vermelho, ciano, azul, verde. */
	public static var HAXE:Array<Int> = [0xFFFFC233, 0xFFF5274D, 0xFF00D1FC, 0xFF3944FF, 0xFF00B822];

	/** Bitmap branco (redondo ou retangulo) para tingir pelas cores do emissor. */
	static function shape(w:Int, h:Int, round:Bool):BitmapData {
		var sh = new Shape();
		sh.graphics.beginFill(0xFFFFFF, 1);
		if (round)
			sh.graphics.drawCircle(w / 2, h / 2, Math.min(w, h) / 2 - 1);
		else
			sh.graphics.drawRect(0, 0, w, h);
		sh.graphics.endFill();
		var bd = new BitmapData(w, h, true, 0x00000000);
		bd.draw(sh, null, null, null, null, true);
		return bd;
	}

	public static function emitter(x:Float, y:Float, count:Int, glow:Bool = true, round:Bool = true):FlxEmitter {
		var e = new FlxEmitter(x, y, count);
		var bd = round ? shape(16, 16, true) : shape(14, 8, false);
		for (i in 0...count) {
			var p = new FlxParticle();
			p.loadGraphic(bd);
			p.exists = false;
			e.add(p);
		}
		if (glow)
			e.blend = BlendMode.ADD;
		return e;
	}

	/** Bolinhas suaves subindo no fundo (menu). */
	public static function floaters(state:FlxState, w:Float, h:Float):Void {
		for (c in HAXE) {
			var e = emitter(0, h + 20, 12);
			e.width = w;
			e.launchMode = CIRCLE;
			e.launchAngle.set(-105, -75);
			e.speed.set(25, 70);
			e.lifespan.set(8, 13);
			e.alpha.set(0.10, 0.25, 0, 0);
			e.scale.set(0.8, 0.8, 2.2, 2.2);
			e.color.set(c, c);
			state.add(e);
			e.start(false, 1.6);
		}
	}

	/** Rastro que segue um ponto (use setPosition a cada frame). */
	public static function trail(color:Int):FlxEmitter {
		var e = emitter(0, 0, 24);
		e.launchMode = CIRCLE;
		e.launchAngle.set(-180, 180);
		e.speed.set(5, 20);
		e.lifespan.set(0.4, 0.6);
		e.alpha.set(0.8, 0.8, 0, 0);
		e.scale.set(0.7, 0.7, 0.7, 0.7, 0.1, 0.1, 0.1, 0.1);
		e.color.set(color, color);
		e.start(false, 0.03);
		return e;
	}

	/** Emissor para explosoes ao acertar uma nota (use burst). */
	public static function hitEmitter():FlxEmitter {
		var e = emitter(0, 0, 60);
		e.launchMode = CIRCLE;
		e.launchAngle.set(-180, 180);
		e.speed.set(120, 320);
		e.lifespan.set(0.3, 0.55);
		e.alpha.set(1, 1, 0, 0);
		e.scale.set(0.9, 0.9, 1.3, 1.3, 0.1, 0.1, 0.2, 0.2);
		return e;
	}

	public static function burst(e:FlxEmitter, x:Float, y:Float, color:Int, n:Int = 10):Void {
		e.setPosition(x, y);
		e.color.set(color, color);
		e.start(true, 0, n);
	}

	/** Chuva de confete nas cores do Haxe (tela de resultado). */
	public static function confetti(state:FlxState, w:Float):Void {
		for (c in HAXE) {
			var e = emitter(0, -20, 60, false, false);
			e.width = w;
			e.launchMode = CIRCLE;
			e.launchAngle.set(65, 115);
			e.speed.set(180, 380);
			e.lifespan.set(3, 4.5);
			e.angularVelocity.set(-240, 240);
			e.color.set(c, c);
			state.add(e);
			e.start(false, 0.1, 40);
		}
	}
}
