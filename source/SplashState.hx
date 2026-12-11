package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;
import flixel.math.FlxPoint;

/** Tela de carregamento no estilo HaxeFlixel, mostrada ao abrir o jogo. */
class SplashState extends FlxState {
	static var COLORS = [0xFF00B922, 0xFFFFC132, 0xFFF5274E, 0xFF3641FF];

	var bar:FlxSprite;
	var t:Float = 0;
	var leaving = false;

	override public function create():Void {
		super.create();
		bgColor = 0xFF0B0B14;
		FlxG.save.bind("orbbox");
		Prefs.load();

		var cx = FlxG.width / 2 - 100;
		var cy = 190;
		// 4 pecas do logo (mesmo desenho girado) + losango no meio
		var top = [FlxPoint.get(0, 0), FlxPoint.get(200, 0), FlxPoint.get(122.5, 77.5), FlxPoint.get(100, 55), FlxPoint.get(77.5, 77.5)];
		for (i in 0...4) {
			var p = new FlxSprite(cx, cy).makeGraphic(200, 200, FlxColor.TRANSPARENT, true);
			FlxSpriteUtil.drawPolygon(p, top, COLORS[i]);
			p.angle = i * 90;
			pop(p, 0.15 + i * 0.12);
		}
		var mid = new FlxSprite(cx, cy).makeGraphic(200, 200, FlxColor.TRANSPARENT, true);
		FlxSpriteUtil.drawPolygon(mid, [FlxPoint.get(100, 55), FlxPoint.get(145, 100), FlxPoint.get(100, 145), FlxPoint.get(55, 100)], 0xFF04CDFB);
		pop(mid, 0.7);

		var name = new FlxText(0, 420, FlxG.width, "HaxeFlixel", 40);
		name.alignment = CENTER;
		name.alpha = 0;
		add(name);
		FlxTween.tween(name, {alpha: 1}, 0.4, {startDelay: 0.9});

		var sub = new FlxText(0, 470, FlxG.width, "orbbox", 22);
		sub.alignment = CENTER;
		sub.color = 0xFF9A8CFF;
		add(sub);

		add(new FlxSprite(440, 540).makeGraphic(400, 8, 0xFF1E1E3A));
		bar = new FlxSprite(440, 540).makeGraphic(400, 8, 0xFF6A4CFF);
		bar.origin.x = 0;
		bar.scale.x = 0;
		add(bar);
	}

	function pop(s:FlxSprite, delay:Float):Void {
		s.scale.set(0, 0);
		add(s);
		FlxTween.tween(s.scale, {x: 1, y: 1}, 0.35, {startDelay: delay, ease: FlxEase.backOut});
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		t += elapsed;
		bar.scale.x = Math.min(1, t / 2.2);
		if (!leaving && (t >= 2.5 || (t > 0.5 && Tap.any()))) {
			leaving = true;
			FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() FlxG.switchState(new MenuState()));
		}
	}
}
