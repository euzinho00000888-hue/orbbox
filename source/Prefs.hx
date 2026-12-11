package;

import flixel.FlxG;

/** Opcoes salvas do jogo. */
class Prefs {
	public static var showFps:Bool = false;
	public static var debugger:Bool = false;
	public static var video:Bool = true;

	public static function load():Void {
		var d = FlxG.save.data;
		if (d.showFps != null) showFps = d.showFps;
		if (d.debugger != null) debugger = d.debugger;
		if (d.video != null) video = d.video;
		apply();
	}

	public static function save():Void {
		FlxG.save.data.showFps = showFps;
		FlxG.save.data.debugger = debugger;
		FlxG.save.data.video = video;
		FlxG.save.flush();
		apply();
	}

	public static function apply():Void {
		if (Main.fps != null)
			Main.fps.visible = showFps;
		#if FLX_DEBUG
		FlxG.debugger.visible = debugger;
		#end
	}

	public static inline function hasDebugger():Bool {
		#if FLX_DEBUG
		return true;
		#else
		return false;
		#end
	}
}
