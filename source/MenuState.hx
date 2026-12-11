package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.effects.particles.FlxEmitter;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;

class MenuState extends FlxState {
	static inline var ROWS = 6;

	var songs:Array<SongInfo> = [];
	var sel = 0;
	var scroll = 0;
	var mode = 0; // 0 = lanes, 1 = orbbox
	var rows:Array<UiButton> = [];
	var infoName:FlxText;
	var infoMeta:FlxText;
	var status:FlxText;
	var btnLanes:UiButton;
	var btnOrb:UiButton;
	var btnPlay:UiButton;
	var btnDel:UiButton;
	var orbit:FlxSprite;
	var trail:FlxEmitter;
	var leaving = false;
	var t:Float = 0;
	var delArmed:Float = 0;

	override public function create():Void {
		super.create();
		bgColor = 0xFF0B0B14;
		FlxG.mouse.visible = true;
		FlxG.camera.fade(FlxColor.BLACK, 0.25, true);
		Fx.floaters(this, FlxG.width, FlxG.height);

		var title = new FlxText(50, 40, 600, "orbbox", 72);
		title.setBorderStyle(OUTLINE, 0xFF6A4CFF, 3);
		add(title);
		add(new FlxText(54, 120, 600, "sandbox de ritmo - coloque os .zip na pasta orb", 20));

		var ring = new FlxSprite(1110, 30).makeGraphic(120, 120, FlxColor.TRANSPARENT, true);
		FlxSpriteUtil.drawCircle(ring, -1, -1, 54, FlxColor.TRANSPARENT, {thickness: 4, color: 0xFF3B3B7A});
		add(ring);
		trail = Fx.trail(0xFF35E0FF);
		add(trail);
		orbit = new FlxSprite().makeGraphic(24, 24, FlxColor.TRANSPARENT, true);
		FlxSpriteUtil.drawCircle(orbit, -1, -1, 10, 0xFF35E0FF, {thickness: 2, color: FlxColor.WHITE});
		add(orbit);

		for (i in 0...ROWS) {
			var idx = i;
			var b = new UiButton(50, 170 + i * 62, 620, 54, "", 24, 0xFF1E1E3A, function() pick(scroll + idx));
			rows.push(b);
			add(b);
		}
		add(new UiButton(682, 170, 48, 54, "^", 28, 0xFF2B2B52, function() scrollBy(-1)));
		add(new UiButton(682, 232, 48, 54, "v", 28, 0xFF2B2B52, function() scrollBy(1)));

		infoName = new FlxText(770, 170, 460, "", 32);
		infoMeta = new FlxText(770, 220, 460, "", 20);
		add(infoName);
		add(infoMeta);

		btnLanes = new UiButton(770, 330, 225, 64, "LANES", 28, 0xFF2B2B52, function() {
			mode = 0;
			refresh();
		});
		btnOrb = new UiButton(1005, 330, 225, 64, "ORBBOX", 28, 0xFF2B2B52, function() {
			mode = 1;
			refresh();
		});
		btnPlay = new UiButton(770, 410, 460, 80, "JOGAR", 36, 0xFF1F8F4F, play);
		btnDel = new UiButton(770, 506, 460, 48, "APAGAR MUSICA", 20, 0xFF8F2A2A, onDelete);
		add(btnLanes);
		add(btnOrb);
		add(btnPlay);
		add(btnDel);

		add(new UiButton(50, 640, 260, 56, "ATUALIZAR", 24, 0xFF6A4CFF, function() {
			Perm.request();
			reload();
		}));
		add(new UiButton(550, 640, 180, 56, "OPCOES", 24, 0xFF2B2B52, function() FlxG.switchState(new OptionsState())));
		add(new UiButton(330, 640, 200, 56, "SITE", 24, 0xFF2B2B52, function() FlxG.openURL(Config.SITE_URL)));

		status = new FlxText(50, 570, 1180, "", 20);
		add(status);

		Perm.request();
		FlxG.signals.focusGained.add(onGainFocus);
		reload();
	}

	function setStatus(s:String):Void {
		status.text = s;
	}

	function onGainFocus():Void {
		reload();
	}

	override public function destroy():Void {
		FlxG.signals.focusGained.remove(onGainFocus);
		super.destroy();
	}

	function reload():Void {
		songs = SongStore.list();
		var errs = [for (e in SongStore.errors) e];
		setStatus(errs.length > 0 ? errs.join(" | ") : "Pasta: " + SongStore.orbDir());
		if (sel >= songs.length)
			sel = songs.length - 1;
		if (sel < 0)
			sel = 0;
		refresh();
	}

	function pick(idx:Int):Void {
		if (idx < songs.length) {
			sel = idx;
			refresh();
		}
	}

	function scrollBy(d:Int):Void {
		scroll = Std.int(Math.max(0, Math.min(Math.max(0, songs.length - ROWS), scroll + d)));
		refresh();
	}

	function trunc(s:String, n:Int):String {
		return s.length > n ? s.substr(0, n - 1) + "~" : s;
	}

	function refresh():Void {
		for (i in 0...ROWS) {
			var idx = scroll + i;
			var r = rows[i];
			if (idx < songs.length) {
				var s = songs[idx];
				var tags = (s.lanesChart != null ? " [L]" : "") + (s.orbChart != null ? " [O]" : "");
				r.setText(trunc(s.name, 30) + tags);
				r.visible = true;
				r.enabled = true;
				r.selected = idx == sel;
			} else {
				r.visible = false;
				r.enabled = false;
			}
		}
		if (songs.length == 0) {
			infoName.text = "Nenhuma musica";
			infoMeta.text = "Coloque os .zip na pasta:\n" + SongStore.orbDir() + "\n\nBaixe musicas no SITE e\ntoque em ATUALIZAR.";
			btnLanes.enabled = btnOrb.enabled = btnPlay.enabled = btnDel.enabled = false;
			btnLanes.selected = btnOrb.selected = false;
			return;
		}
		var s = songs[sel];
		infoName.text = trunc(s.name, 22);
		infoMeta.text = (s.artist != "" ? s.artist + "\n" : "") + "Lanes (FNF): " + (s.lanesChart != null ? "sim" : "nao") + "\nOrbbox: "
			+ (s.orbChart != null ? "sim" : "nao");
		btnLanes.enabled = s.lanesChart != null;
		btnOrb.enabled = s.orbChart != null;
		if (mode == 0 && s.lanesChart == null)
			mode = 1;
		if (mode == 1 && s.orbChart == null)
			mode = 0;
		btnLanes.selected = mode == 0;
		btnOrb.selected = mode == 1;
		btnPlay.enabled = true;
		btnDel.enabled = true;
	}

	function play():Void {
		if (songs.length == 0)
			return;
		if (leaving)
			return;
		leaving = true;
		var s = songs[sel];
		FlxG.camera.fade(FlxColor.BLACK, 0.2, false, function() {
			if (mode == 0)
				FlxG.switchState(new LanesState(s));
			else
				FlxG.switchState(new OrbState(s));
		});
	}

	function onDelete():Void {
		if (songs.length == 0)
			return;
		if (delArmed > 0) {
			SongStore.delete(songs[sel]);
			delArmed = 0;
			btnDel.setText("APAGAR MUSICA");
			setStatus("Musica apagada");
			reload();
		} else {
			delArmed = 3;
			btnDel.setText("TOQUE DE NOVO PARA CONFIRMAR");
		}
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		t += elapsed;
		orbit.x = 1170 + Math.cos(t * 2) * 54 - 12;
		orbit.y = 90 + Math.sin(t * 2) * 54 - 12;
		trail.setPosition(orbit.x + 12, orbit.y + 12);
		if (FlxG.mouse.wheel != 0)
			scrollBy(-FlxG.mouse.wheel);
		if (delArmed > 0) {
			delArmed -= elapsed;
			if (delArmed <= 0)
				btnDel.setText("APAGAR MUSICA");
		}
	}
}
