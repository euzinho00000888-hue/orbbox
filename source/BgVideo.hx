package;

import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxColor;
#if hxvlc
import hxvlc.flixel.FlxVideoSprite;
#end

/** Clipe .mp4 (sem audio) passando no fundo da tela. Android e Windows. */
class BgVideo {
	public var ok(default, null) = false;

	#if hxvlc
	var v:FlxVideoSprite;
	#end

	/** dim = quanto escurecer o video (0 a 1) para as notas aparecerem. */
	public function new(state:FlxState, song:SongInfo, dim:Float) {
		#if hxvlc
		if (song.video == null || !Prefs.video)
			return;
		try {
			v = new FlxVideoSprite(0, 0);
			v.antialiasing = true;
			v.bitmap.onFormatSetup.add(function() {
				v.setGraphicSize(1280, 720);
				v.updateHitbox();
				v.screenCenter();
			});
			if (v.load(song.dir + song.video, [':no-audio', ':input-repeat=65535'])) {
				state.add(v);
				var shade = new FlxSprite().makeGraphic(1280, 720, FlxColor.BLACK);
				shade.alpha = dim;
				state.add(shade);
				ok = true;
			} else
				v.destroy();
		} catch (e:Dynamic) {
			ok = false;
		}
		#end
	}

	public function play():Void {
		#if hxvlc
		if (ok)
			v.play();
		#end
	}
}
