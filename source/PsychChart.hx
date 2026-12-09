package;

import haxe.Json;
import sys.io.File;

/** Le charts .json da Psych Engine / FNF (somente as notas do jogador, 4 lanes). */
class PsychChart {
	static function parse(path:String):Dynamic {
		var s = File.getContent(path);
		if (s.length > 0 && s.charCodeAt(0) == 0xFEFF)
			s = s.substr(1);
		s = s.substr(0, s.lastIndexOf("}") + 1); // charts do FNF costumam ter lixo no final
		return Json.parse(s);
	}

	static function songOf(j:Dynamic):Dynamic {
		return (j.song != null && !Std.isOfType(j.song, String)) ? j.song : j;
	}

	static function num(x:Dynamic):Float {
		if (x == null)
			return 0;
		var f = Std.parseFloat(Std.string(x));
		return Math.isNaN(f) ? 0 : f;
	}

	public static function isValid(path:String):Bool {
		try {
			var s:Dynamic = songOf(parse(path));
			return Std.isOfType(s.notes, Array);
		} catch (e:Dynamic) {
			return false;
		}
	}

	public static function songName(path:String):Null<String> {
		try {
			var j:Dynamic = parse(path);
			var s:Dynamic = songOf(j);
			if (Std.isOfType(s.song, String))
				return s.song;
			if (Std.isOfType(j.song, String))
				return j.song;
		} catch (e:Dynamic) {}
		return null;
	}

	public static function load(path:String):LaneChart {
		var s:Dynamic = songOf(parse(path));
		var notes:Array<ChartNote> = [];
		var secs:Array<Dynamic> = s.notes;
		for (sec in secs) {
			var must:Bool = sec.mustHitSection == true;
			var sn:Array<Dynamic> = sec.sectionNotes;
			if (sn == null)
				continue;
			for (nn in sn) {
				var arr:Array<Dynamic> = nn;
				var t = num(arr[0]);
				var d = Std.int(num(arr[1]));
				var len = num(arr[2]);
				if (d < 0)
					continue; // eventos
				var k = d % 8;
				var mine = must ? (k < 4) : (k >= 4);
				if (!mine)
					continue;
				notes.push({t: t, lane: d % 4, len: len < 0 ? 0 : len});
			}
		}
		notes.sort(function(a, b) return a.t < b.t ? -1 : (a.t > b.t ? 1 : 0));
		var speed = s.speed != null ? num(s.speed) : 1.5;
		if (speed <= 0)
			speed = 1.5;
		return {name: Std.isOfType(s.song, String) ? s.song : "", speed: speed, notes: notes};
	}
}
