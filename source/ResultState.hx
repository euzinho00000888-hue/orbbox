package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class ResultState extends FlxState {
	var songName:String;
	var modeName:String;
	var retry:Void->FlxState;
	var score:Int;
	var acc:Float;
	var maxCombo:Int;
	var counts:Array<Int>;

	public function new(songName:String, modeName:String, hud:Hud, retry:Void->FlxState) {
		super();
		this.songName = songName;
		this.modeName = modeName;
		this.retry = retry;
		score = hud.score;
		acc = hud.accuracy();
		maxCombo = hud.maxCombo;
		counts = hud.counts.copy();
	}

	override public function create():Void {
		super.create();
		bgColor = 0xFF0B0B14;
		FlxG.mouse.visible = true;
		FlxG.camera.fade(FlxColor.BLACK, 0.25, true);
		if (acc >= 85)
			Fx.confetti(this, FlxG.width);
		var rank = acc >= 95 ? "S" : acc >= 85 ? "A" : acc >= 70 ? "B" : acc >= 55 ? "C" : "D";

		var t = new FlxText(0, 40, 1280, songName + "  -  " + modeName, 36);
		t.alignment = CENTER;
		add(t);
		var r = new FlxText(0, 110, 1280, rank, 140);
		r.alignment = CENTER;
		r.color = 0xFF6A4CFF;
		add(r);
		r.scale.set(0, 0);
		FlxTween.tween(r.scale, {x: 1, y: 1}, 0.5, {startDelay: 0.2, ease: FlxEase.backOut});
		if (rank == "S")
			FlxG.camera.flash(FlxColor.WHITE, 0.6);
		var s = new FlxText(0, 300, 1280, "Score " + score + "\nPrecisao " + Std.string(Math.round(acc * 100) / 100) + "%\nCombo maximo " + maxCombo, 32);
		s.alignment = CENTER;
		add(s);
		var lines = "";
		for (i in 0...5)
			lines += Hud.NAMES[i] + ": " + counts[i] + (i < 4 ? "   " : "");
		var c = new FlxText(0, 450, 1280, lines, 22);
		c.alignment = CENTER;
		add(c);

		add(new UiButton(380, 560, 240, 70, "REPETIR", 28, 0xFF1F8F4F, function() FlxG.switchState(retry())));
		add(new UiButton(660, 560, 240, 70, "MENU", 28, 0xFF2B2B52, function() FlxG.switchState(new MenuState())));
	}
}
