package;

import flixel.FlxG;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class Hud extends FlxGroup {
	public static inline var WINDOW:Float = 160;
	public static var NAMES:Array<String> = ["PERFECT", "GREAT", "OK", "BAD", "MISS"];
	public static var COLORS:Array<Int> = [0xFF35E0FF, 0xFF6BFF6B, 0xFFFFE04A, 0xFFFF9A3C, 0xFFFF4040];
	static var WEIGHTS:Array<Float> = [1.0, 0.8, 0.5, 0.25, 0.0];
	static var POINTS:Array<Int> = [350, 250, 100, 50, 0];

	public var score:Int = 0;
	public var combo:Int = 0;
	public var maxCombo:Int = 0;
	public var total:Int = 0;
	public var weightSum:Float = 0;
	public var counts:Array<Int> = [0, 0, 0, 0, 0];

	var scoreTxt:FlxText;
	var accTxt:FlxText;
	var comboTxt:FlxText;
	var judgeTxt:FlxText;

	public function new(judgeY:Float) {
		super();
		scoreTxt = mk(900, 14, 360, 32, RIGHT);
		accTxt = mk(900, 52, 360, 24, RIGHT);
		comboTxt = mk(0, judgeY + 60, 1280, 44, CENTER);
		judgeTxt = mk(0, judgeY, 1280, 48, CENTER);
		judgeTxt.alpha = 0;
		refresh();
	}

	function mk(x:Float, y:Float, w:Int, size:Int, al:flixel.text.FlxText.FlxTextAlign):FlxText {
		var t = new FlxText(x, y, w, "", size);
		t.alignment = al;
		t.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
		add(t);
		return t;
	}

	public static function ratingFor(absMs:Float):Int {
		if (absMs <= 40)
			return 0;
		if (absMs <= 80)
			return 1;
		if (absMs <= 120)
			return 2;
		return 3;
	}

	public function accuracy():Float {
		return total == 0 ? 100 : weightSum / total * 100;
	}

	public function judge(r:Int):Void {
		counts[r]++;
		total++;
		weightSum += WEIGHTS[r];
		if (r == 4) {
			combo = 0;
		} else {
			combo++;
			if (combo > maxCombo)
				maxCombo = combo;
			score += POINTS[r];
		}
		judgeTxt.text = NAMES[r];
		judgeTxt.color = COLORS[r];
		FlxTween.cancelTweensOf(judgeTxt);
		FlxTween.cancelTweensOf(judgeTxt.scale);
		judgeTxt.alpha = 1;
		judgeTxt.scale.set(1.25, 1.25);
		FlxTween.tween(judgeTxt.scale, {x: 1, y: 1}, 0.1);
		FlxTween.tween(judgeTxt, {alpha: 0}, 0.4, {startDelay: 0.25});
		refresh();
	}

	function refresh():Void {
		scoreTxt.text = "Score " + score;
		accTxt.text = Std.string(Math.round(accuracy() * 100) / 100) + "%";
		comboTxt.text = combo >= 5 ? Std.string(combo) : "";
	}
}
