package;

import flixel.FlxGame;
import openfl.display.FPS;
import openfl.display.Sprite;

class Main extends Sprite {
	public static var fps:FPS;

	public function new() {
		super();
		addChild(new FlxGame(1280, 720, SplashState, 60, 60, true));
		fps = new FPS(10, 6, 0xFFFFFF);
		fps.visible = false;
		addChild(fps);
	}
}
