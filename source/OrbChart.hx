package;

import sys.io.File;

/** Le o chart .xml do modo orbbox. Veja docs no README. */
class OrbChart {
	static function attrF(x:Xml, n:String, d:Float):Float {
		var v = x.get(n);
		if (v == null)
			return d;
		var f = Std.parseFloat(v);
		return Math.isNaN(f) ? d : f;
	}

	static function rootOf(path:String):Xml {
		var s = File.getContent(path);
		if (s.length > 0 && s.charCodeAt(0) == 0xFEFF)
			s = s.substr(1);
		return Xml.parse(s).firstElement();
	}

	public static function isOrb(path:String):Null<Xml> {
		try {
			var r = rootOf(path);
			if (r != null && r.nodeName == "orbbox")
				return r;
		} catch (e:Dynamic) {}
		return null;
	}

	public static function load(path:String):OrbData {
		var root = rootOf(path);
		var offset = attrF(root, "offset", 0);
		var notes:Array<OrbNoteData> = [];
		for (e in root.elements()) {
			if (e.nodeName != "n" && e.nodeName != "note")
				continue;
			var v = e.get("t") ?? e.get("time");
			if (v == null)
				continue;
			var t = Std.parseFloat(v);
			if (Math.isNaN(t))
				continue;
			var d = e.get("d") ?? e.get("dir");
			notes.push({t: t + offset, dir: (d == "ccw" || d == "-1") ? -1 : 1});
		}
		notes.sort(function(a, b) return a.t < b.t ? -1 : (a.t > b.t ? 1 : 0));
		var lap = attrF(root, "lap", 1800);
		if (lap < 400)
			lap = 400;
		return {
			title: root.get("title") ?? "",
			artist: root.get("artist") ?? "",
			bpm: attrF(root, "bpm", 120),
			lap: lap,
			notes: notes
		};
	}
}
