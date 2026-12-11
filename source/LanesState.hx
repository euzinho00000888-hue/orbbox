package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.effects.particles.FlxEmitter;
import flixel.group.FlxGroup;
import flixel.input.keyboard.FlxKey;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;
import openfl.media.Sound;

class LaneNote extends FlxSprite {
	public var t:Float = 0;
	public var lane:Int = 0;
	public var len:Float = 0;
	public var hit:Bool = false;
	public var tail:FlxSprite;
}

/**
 * Modo lanes: 4 colunas estilo FNF, usando inst.ogg + voices.ogg + chart da Psych Engine.
 * As lanes ficam no centro; o toque e feito nas 4 barras coloridas que cobrem a tela.
 */
class LanesState extends FlxState {
	static inline var LANE_W = 150;
	static inline var SIZE = 110;
	static inline var REC_Y:Float = 590;
	static inline var BAR_IDLE:Float = 0.10;
	static inline var BAR_LIT:Float = 0.38;
	static var COLORS:Array<Int> = [0xFFC24B99, 0xFF00FFFF, 0xFF12FA05, 0xFFF9393F];
	static var KEYS:Array<Array<FlxKey>> = [[FlxKey.D, FlxKey.LEFT], [FlxKey.F, FlxKey.DOWN], [FlxKey.J, FlxKey.UP], [FlxKey.K, FlxKey.RIGHT]];

	var song:SongInfo;
	var chart:LaneChart;
	var x0:Float;
	var pxPerMs:Float;
	var next = 0;
	var live:Array<LaneNote> = [];
	var templates:Array<FlxSprite> = [];
	var receptors:Array<FlxSprite> = [];
	/** 4 barras de toque cobrindo a tela inteira (independentes das lanes). */
	var bars:Array<FlxSprite> = [];
	var video:BgVideo;
	var tails:FlxGroup;
	var heads:FlxGroup;
	var inst:FlxSound;
	var voices:FlxSound;
	var pos:Float = -2500;
	var started = false;
	var finished = false;
	var failed = false;
	var hud:Hud;
	var fx:FlxEmitter;

	public function new(song:SongInfo) {
		super();
		this.song = song;
	}

	override public function create():Void {
		super.create();
		bgColor = 0xFF0B0B14;
		x0 = (1280 - LANE_W * 4) / 2;
		try {
			chart = PsychChart.load(song.dir + song.lanesChart);
			inst = FlxG.sound.load(Sound.fromFile(song.dir + song.inst));
			if (song.voices != null)
				voices = FlxG.sound.load(Sound.fromFile(song.dir + song.voices));
		} catch (e:Dynamic) {
			failed = true;
			add(new FlxText(40, 300, 1200, "Erro ao carregar a musica:\n" + Std.string(e) + "\n\nToque para voltar", 26));
			return;
		}
		pxPerMs = 0.45 * chart.speed;
		inst.onComplete = finish;
		video = new BgVideo(this, song, 0.6);

		// barras de toque: cada uma ocupa 1/4 da tela, de ponta a ponta
		var bw = FlxG.width / 4;
		for (i in 0...4) {
			var bar = new FlxSprite(i * bw, 0).makeGraphic(Std.int(Math.ceil(bw)), FlxG.height, COLORS[i]);
			bar.alpha = BAR_IDLE;
			bars.push(bar);
			add(bar);
		}

		for (i in 0...4) {
			var lane = new FlxSprite(x0 + i * LANE_W, 0).makeGraphic(LANE_W - 6, 720, FlxColor.WHITE);
			lane.alpha = 0.05;
			add(lane);
		}
		for (i in 0...4) {
			var tpl = new FlxSprite().makeGraphic(SIZE, SIZE, FlxColor.TRANSPARENT, true);
			FlxSpriteUtil.drawRoundRect(tpl, 4, 4, SIZE - 8, SIZE - 8, 36, 36, COLORS[i], {thickness: 4, color: FlxColor.WHITE});
			templates.push(tpl);

			var r = new FlxSprite(x0 + i * LANE_W + (LANE_W - 6 - SIZE) / 2, REC_Y - SIZE / 2).makeGraphic(SIZE, SIZE, FlxColor.TRANSPARENT, true);
			FlxSpriteUtil.drawRoundRect(r, 4, 4, SIZE - 8, SIZE - 8, 36, 36, 0x22FFFFFF, {thickness: 5, color: COLORS[i]});
			receptors.push(r);
			add(r);
		}
		tails = new FlxGroup();
		heads = new FlxGroup();
		add(tails);
		add(heads);
		fx = Fx.hitEmitter();
		add(fx);
		hud = new Hud(280);
		add(hud);
		var back = new UiButton(10, 10, 110, 46, "SAIR", 22, 0xFF2B2B52, toMenu);
		add(back);
	}

	function toMenu():Void {
		FlxG.switchState(new MenuState());
	}

	function finish():Void {
		if (finished)
			return;
		finished = true;
		FlxG.switchState(new ResultState(song.name, "LANES", hud, function() return new LanesState(song)));
	}

	function spawn(n:ChartNote):LaneNote {
		var h = new LaneNote();
		h.loadGraphicFromSprite(templates[n.lane]);
		h.t = n.t;
		h.lane = n.lane;
		h.len = n.len;
		h.x = x0 + n.lane * LANE_W + (LANE_W - 6 - SIZE) / 2;
		if (n.len > 0) {
			var tl = new FlxSprite().makeGraphic(1, 1, COLORS[n.lane]);
			tl.alpha = 0.55;
			tl.origin.set(0, 0);
			tl.scale.set(36, Math.max(1, n.len * pxPerMs));
			tl.x = x0 + n.lane * LANE_W + (LANE_W - 6 - 36) / 2;
			tails.add(tl);
			h.tail = tl;
		}
		heads.add(h);
		return h;
	}

	function drop(n:LaneNote):Void {
		live.remove(n);
		heads.remove(n, true);
		n.destroy();
		if (n.tail != null) {
			tails.remove(n.tail, true);
			n.tail.destroy();
		}
	}

	function press(l:Int):Void {
		var rc = receptors[l];
		rc.scale.set(0.85, 0.85);
		bars[l].alpha = BAR_LIT;
		var best:LaneNote = null;
		var bd = 1e9;
		for (n in live) {
			if (n.lane != l || n.hit)
				continue;
			var d = Math.abs(n.t - pos);
			if (d <= Hud.WINDOW && d < bd) {
				bd = d;
				best = n;
			}
		}
		if (best == null)
			return; // toque sem nota: sem penalidade (sandbox)
		best.hit = true;
		hud.judge(Hud.ratingFor(bd));
		Fx.burst(fx, rc.x + rc.width / 2, rc.y + rc.height / 2, COLORS[l], 10);
		if (voices != null)
			voices.volume = 1;
		drop(best);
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

		// relogio
		if (!started) {
			pos += elapsed * 1000;
			if (pos >= 0) {
				started = true;
				inst.play();
				if (voices != null)
					voices.play();
				video.play();
				pos = inst.time;
			}
		} else {
			pos += elapsed * 1000;
			if (Math.abs(pos - inst.time) > 30)
				pos = inst.time;
			if (voices != null && Math.abs(voices.time - inst.time) > 60)
				voices.time = inst.time;
		}

		// spawn
		var ahead = (720 + 200) / pxPerMs;
		while (next < chart.notes.length && chart.notes[next].t - pos < ahead) {
			live.push(spawn(chart.notes[next]));
			next++;
		}

		// entrada
		for (l in 0...4)
			if (FlxG.keys.anyJustPressed(KEYS[l]))
				press(l);
		for (x in Tap.pressesX())
			for (b in 0...4)
				if (x >= bars[b].x && x < bars[b].x + bars[b].width) {
					press(b);
					break;
				}

		// receptores voltam ao tamanho normal
		for (r in receptors) {
			r.scale.x += (1 - r.scale.x) * Math.min(1, elapsed * 20);
			r.scale.y = r.scale.x;
		}
		for (b in bars)
			b.alpha += (BAR_IDLE - b.alpha) * Math.min(1, elapsed * 10);

		// notas
		var i = live.length - 1;
		while (i >= 0) {
			var n = live[i];
			var y = REC_Y - (n.t - pos) * pxPerMs;
			n.y = y - SIZE / 2;
			if (n.tail != null)
				n.tail.y = REC_Y - (n.t + n.len - pos) * pxPerMs;
			if (pos - n.t > Hud.WINDOW) {
				var lost = hud.combo >= 10;
				hud.judge(4);
				if (lost)
					FlxG.camera.shake(0.004, 0.15);
				if (voices != null)
					voices.volume = 0;
				drop(n);
			}
			i--;
		}

		// fim (caso onComplete nao dispare)
		if (started && next >= chart.notes.length && live.length == 0 && pos > inst.length - 100)
			finish();
	}

	override public function destroy():Void {
		if (inst != null)
			inst.stop();
		if (voices != null)
			voices.stop();
		super.destroy();
	}
}
