package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.effects.particles.FlxEmitter;
import flixel.input.keyboard.FlxKey;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;

private typedef ONote = {
	var t:Float;
	var dir:Int;
	var hit:Bool;
	var spr:FlxSprite;
}

/**
 * Modo orbbox: as notas giram ao redor de um circulo e voce toca
 * quando elas passam pela zona de precisao (topo do anel).
 */
class OrbState extends FlxState {
	static inline var CX:Float = 640;
	static inline var CY:Float = 370;
	static inline var R:Float = 235;
	static inline var ZONE:Float = -90;
	static inline var NOTE_SIZE = 56;

	var song:SongInfo;
	var chart:OrbData;
	var inst:FlxSound;
	var pos:Float = -2500;
	var started = false;
	var finished = false;
	var failed = false;
	var next = 0;
	var live:Array<ONote> = [];
	var pool:Array<Array<FlxSprite>> = [[], []];
	var tpl:Array<FlxSprite> = [];
	var zone:FlxSprite;
	var disc:FlxSprite;
	var hud:Hud;
	var audio:AudioEnv;
	var level:Float = 0;
	var video:BgVideo;
	var fx:FlxEmitter;

	public function new(song:SongInfo) {
		super();
		this.song = song;
	}

	function makeOrb(size:Int, fill:Int, line:Int, thick:Float):FlxSprite {
		var s = new FlxSprite().makeGraphic(size, size, FlxColor.TRANSPARENT, true);
		FlxSpriteUtil.drawCircle(s, -1, -1, size / 2 - thick, fill, {thickness: thick, color: line});
		return s;
	}

	override public function create():Void {
		super.create();
		bgColor = 0xFF0B0B14;
		try {
			chart = OrbChart.load(song.dir + song.orbChart);
			audio = new AudioEnv(song.dir + song.inst);
			inst = FlxG.sound.load(audio.sound);
		} catch (e:Dynamic) {
			failed = true;
			add(new FlxText(40, 300, 1200, "Erro ao carregar a musica:\n" + Std.string(e) + "\n\nToque para voltar", 26));
			return;
		}
		inst.onComplete = finish;
		video = new BgVideo(this, song, 0.55);

		var ring = new FlxSprite(CX - R - 6, CY - R - 6).makeGraphic(Std.int(R * 2 + 12), Std.int(R * 2 + 12), FlxColor.TRANSPARENT, true);
		FlxSpriteUtil.drawCircle(ring, -1, -1, R, FlxColor.TRANSPARENT, {thickness: 6, color: 0xFF3B3B7A});
		add(ring);

		disc = makeOrb(300, 0xFF14142A, 0xFF2A2A5A, 4);
		disc.setPosition(CX - 150, CY - 150);
		add(disc);
		var title = new FlxText(CX - 130, CY - 40, 260, chart.title != "" ? chart.title : song.name, 28);
		title.alignment = CENTER;
		add(title);
		if (chart.artist != "") {
			var art = new FlxText(CX - 130, CY + 30, 260, chart.artist, 18);
			art.alignment = CENTER;
			art.alpha = 0.7;
			add(art);
		}

		zone = makeOrb(124, 0x33FFFFFF, FlxColor.WHITE, 5);
		zone.setPosition(CX - 62, CY - R - 62);
		add(zone);

		tpl.push(makeOrb(NOTE_SIZE, 0xFF35E0FF, FlxColor.WHITE, 3)); // horario
		tpl.push(makeOrb(NOTE_SIZE, 0xFFFF4FD8, FlxColor.WHITE, 3)); // anti-horario

		fx = Fx.hitEmitter();
		add(fx);
		hud = new Hud(CY + R + 5 - 70);
		add(hud);
		var hint = new FlxText(0, 690, 1280, "Toque na tela / ESPACO quando a bolinha passar pela zona", 18);
		hint.alignment = CENTER;
		hint.alpha = 0.5;
		add(hint);
		add(new UiButton(10, 10, 110, 46, "SAIR", 22, 0xFF2B2B52, toMenu));
	}

	function toMenu():Void {
		FlxG.switchState(new MenuState());
	}

	function finish():Void {
		if (finished)
			return;
		finished = true;
		FlxG.switchState(new ResultState(song.name, "ORBBOX", hud, function() return new OrbState(song)));
	}

	function acquire(dir:Int):FlxSprite {
		var p = pool[dir > 0 ? 0 : 1];
		var s:FlxSprite;
		if (p.length > 0) {
			s = p.pop();
			s.visible = true;
			s.alpha = 1;
			s.scale.set(1, 1);
		} else {
			s = new FlxSprite();
			s.loadGraphicFromSprite(tpl[dir > 0 ? 0 : 1]);
			add(s);
		}
		return s;
	}

	function release(s:FlxSprite, dir:Int):Void {
		s.visible = false;
		pool[dir > 0 ? 0 : 1].push(s);
	}

	function tap():Void {
		var best:ONote = null;
		var bd = 1e9;
		for (n in live) {
			if (n.hit)
				continue;
			var d = Math.abs(n.t - pos);
			if (d <= Hud.WINDOW && d < bd) {
				bd = d;
				best = n;
			}
		}
		zone.scale.set(1.2, 1.2);
		if (best == null)
			return; // toque sem nota: sem penalidade (sandbox)
		var r = Hud.ratingFor(bd);
		hud.judge(r);
		zone.color = Hud.COLORS[r];
		best.hit = true;
		live.remove(best);
		var spr = best.spr;
		var dir = best.dir;
		Fx.burst(fx, spr.x + spr.width / 2, spr.y + spr.height / 2, Hud.COLORS[r], r == 0 ? 14 : 9);
		FlxTween.tween(spr.scale, {x: 2.2, y: 2.2}, 0.25);
		FlxTween.tween(spr, {alpha: 0}, 0.25, {onComplete: function(_) release(spr, dir)});
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		if (failed) {
			if (Tap.any() || Tap.back())
				toMenu();
			return;
		}
		if (finished)
			return;
		if (Tap.back()) {
			toMenu();
			return;
		}

		pos += elapsed * 1000;
		if (!started) {
			if (pos >= 0) {
				started = true;
				inst.play();
				video.play();
				pos = inst.time;
			}
		} else if (Math.abs(pos - inst.time) > 30)
			pos = inst.time;

		var lap = chart.lap;
		while (next < chart.notes.length && chart.notes[next].t - pos < lap + 50) {
			var d = chart.notes[next];
			live.push({t: d.t, dir: d.dir, hit: false, spr: acquire(d.dir)});
			next++;
		}

		if (FlxG.keys.anyJustPressed([FlxKey.SPACE, FlxKey.Z, FlxKey.X, FlxKey.ENTER]) || Tap.any())
			tap();

		zone.scale.x += (1 - zone.scale.x) * Math.min(1, elapsed * 15);
		zone.scale.y = zone.scale.x;

		// pulso no ritmo da musica
		var beatLen = 60000 / chart.bpm;
		var frac = (pos / beatLen) % 1;
		if (frac < 0)
			frac += 1;
		var beat = 1 - frac;
		// cresce de acordo com o volume da musica
		var target = audio.level(pos);
		if (target < 0)
			target = beat * 0.5; // sem analise: so o pulso da batida
		level += (target - level) * Math.min(1, elapsed * (target > level ? 30 : 7));
		var s = 1 + 0.03 * beat + 0.22 * level;
		disc.scale.set(s, s);

		var i = live.length - 1;
		while (i >= 0) {
			var n = live[i];
			var dt = n.t - pos;
			if (dt < -Hud.WINDOW) {
				var lost = hud.combo >= 10;
				hud.judge(4);
				if (lost)
					FlxG.camera.shake(0.004, 0.15);
				release(n.spr, n.dir);
				live.splice(i, 1);
				i--;
				continue;
			}
			var deg = ZONE - n.dir * (dt / lap) * 360;
			var rad = deg * Math.PI / 180;
			var spr = n.spr;
			spr.x = CX + R * Math.cos(rad) - spr.width / 2;
			spr.y = CY + R * Math.sin(rad) - spr.height / 2;
			var k = Math.max(0, Math.min(1, 1 - dt / lap));
			spr.alpha = Math.min(1, (lap - dt) / 300);
			spr.scale.set(0.7 + 0.3 * k, 0.7 + 0.3 * k);
			i--;
		}

		var lastT = chart.notes.length > 0 ? chart.notes[chart.notes.length - 1].t : 0;
		if (started && next >= chart.notes.length && live.length == 0 && pos > lastT + 1500)
			finish();
	}

	override public function destroy():Void {
		if (inst != null)
			inst.stop();
		super.destroy();
	}
}
