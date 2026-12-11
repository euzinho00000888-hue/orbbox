package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;

class OptionsState extends FlxState {
	var bFps:UiButton;
	var bDbg:UiButton;
	var bVid:UiButton;

	override public function create():Void {
		super.create();
		bgColor = 0xFF0B0B14;
		var title = new FlxText(50, 40, 600, "opcoes", 64);
		title.setBorderStyle(OUTLINE, 0xFF6A4CFF, 3);
		add(title);

		bFps = new UiButton(50, 170, 620, 64, "", 26, 0xFF1E1E3A, function() {
			Prefs.showFps = !Prefs.showFps;
			refresh();
		});
		bDbg = new UiButton(50, 250, 620, 64, "", 26, 0xFF1E1E3A, function() {
			Prefs.debugger = !Prefs.debugger;
			refresh();
		});
		bVid = new UiButton(50, 330, 620, 64, "", 26, 0xFF1E1E3A, function() {
			Prefs.video = !Prefs.video;
			refresh();
		});
		add(bFps);
		add(bDbg);
		add(bVid);
		var help = new FlxText(50, 420, 1180,
			"Debugger: com teclado, aperte ' (ou \\) para abrir/fechar.\nMostra FPS, memoria, objetos, logs e o console do HaxeFlixel.", 20);
		help.color = 0xFF9A9AB8;
		add(help);
		add(new UiButton(50, 640, 260, 56, "VOLTAR", 24, 0xFF6A4CFF, back));
		refresh();
	}

	function onOff(b:Bool):String
		return b ? "LIGADO" : "DESLIGADO";

	function refresh():Void {
		bFps.setText("Mostrar FPS: " + onOff(Prefs.showFps));
		bDbg.setText(Prefs.hasDebugger() ? "Debugger HaxeFlixel: " + onOff(Prefs.debugger) : "Debugger: indisponivel");
		bVid.setText("Video de fundo: " + onOff(Prefs.video));
		Prefs.save();
	}

	function back():Void
		FlxG.switchState(new MenuState());

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		if (Tap.back())
			back();
	}
}
