package;

import flixel.FlxG;
import flixel.FlxObject;

/** Entrada unificada: mouse (desktop) + toque (mobile). */
class Tap {
	public static function on(o:FlxObject):Bool {
		#if !mobile
		if (FlxG.mouse.justPressed && o.overlapsPoint(FlxG.mouse.getWorldPosition()))
			return true;
		#end
		for (t in FlxG.touches.list)
			if (t.justPressed && o.overlapsPoint(t.getWorldPosition()))
				return true;
		return false;
	}

	public static function any():Bool {
		#if !mobile
		if (FlxG.mouse.justPressed)
			return true;
		#end
		for (t in FlxG.touches.list)
			if (t.justPressed)
				return true;
		return false;
	}

	/** Coordenadas X (no jogo) de todos os toques/cliques iniciados neste frame. */
	public static function pressesX():Array<Float> {
		var r:Array<Float> = [];
		#if !mobile
		if (FlxG.mouse.justPressed)
			r.push(FlxG.mouse.x);
		#end
		for (t in FlxG.touches.list)
			if (t.justPressed)
				r.push(t.x);
		return r;
	}

	public static function back():Bool {
		if (FlxG.keys.justPressed.ESCAPE)
			return true;
		#if android
		if (FlxG.android.justReleased.BACK)
			return true;
		#end
		return false;
	}
}
