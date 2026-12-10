package;

import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.io.Path;
import haxe.zip.Reader;
import lime.system.System;
import sys.FileSystem;
import sys.io.File;

using StringTools;

/**
 * As musicas ficam como .zip na pasta ".orb" (Android: armazenamento interno)
 * ou "orb" (PC: pasta Downloads). O jogo extrai cada zip para um cache privado.
 */
class SongStore {
	/** Mensagens de zips que nao puderam ser importados (nesta sessao). */
	public static var errors:Map<String, String> = new Map();

	static function mkdirs(p:String):Void {
		var cur = "";
		for (s in p.replace("\\", "/").split("/")) {
			if (s == "") {
				if (cur == "")
					cur = "/";
				continue;
			}
			cur += s + "/";
			if (!FileSystem.exists(cur))
				FileSystem.createDirectory(cur);
		}
	}

	static function appBase():String {
		return Path.addTrailingSlash(System.applicationStorageDirectory.replace("\\", "/"));
	}

	static function cacheRoot():String {
		var p = appBase() + "cache/";
		mkdirs(p);
		return p;
	}

	/** Pasta onde o usuario coloca os .zip. */
	public static function orbDir():String {
		#if android
		var p = "/storage/emulated/0/.orb/";
		if (!FileSystem.exists("/storage/emulated/0/") && FileSystem.exists("/sdcard/"))
			p = "/sdcard/.orb/";
		#else
		var home = Sys.getEnv("USERPROFILE");
		if (home == null || home == "")
			home = Sys.getEnv("HOME");
		if (home == null || home == "")
			home = System.userDirectory;
		var p = Path.addTrailingSlash(home.replace("\\", "/")) + "Downloads/orb/";
		#end
		try {
			mkdirs(p);
		} catch (e:Dynamic) {}
		return p;
	}

	static function safeId(zipName:String, size:Int):String {
		var n = ~/[^A-Za-z0-9_-]/g.replace(Path.withoutExtension(zipName), "_");
		return n + "_" + size;
	}

	static function extract(bytes:Bytes, dir:String):Bool {
		var entries:List<haxe.zip.Entry>;
		try {
			entries = Reader.readZip(new BytesInput(bytes));
		} catch (e:Dynamic) {
			return false;
		}
		mkdirs(dir);
		var allowed = ["ogg", "json", "xml", "png", "jpg", "txt", "mp4"];
		for (e in entries) {
			var fn = e.fileName.replace("\\", "/");
			if (fn.endsWith("/") || fn.indexOf("__MACOSX") >= 0)
				continue;
			var b = fn.substr(fn.lastIndexOf("/") + 1);
			if (b == "" || b.startsWith("."))
				continue;
			if (allowed.indexOf(Path.extension(b).toLowerCase()) < 0)
				continue;
			try {
				File.saveBytes(dir + b, Reader.unzip(e));
			} catch (e:Dynamic) {}
		}
		return true;
	}

	/** Le a pasta orb, importa zips novos, remove cache de zips apagados. */
	public static function list():Array<SongInfo> {
		var r:Array<SongInfo> = [];
		var od = orbDir();
		var cr = cacheRoot();
		var keep:Map<String, Bool> = new Map();
		var files:Array<String> = [];
		try {
			files = FileSystem.readDirectory(od);
		} catch (e:Dynamic) {}
		for (f in files) {
			if (!f.toLowerCase().endsWith(".zip"))
				continue;
			var zp = od + f;
			try {
				var size = FileSystem.stat(zp).size;
				var id = safeId(f, size);
				keep[id] = true;
				var dir = cr + id + "/";
				if (!FileSystem.exists(dir)) {
					if (errors.exists(id))
						continue;
					if (!extract(File.getBytes(zp), dir)) {
						errors[id] = f + ": zip invalido";
						continue;
					}
				}
				var info = scan(dir, id);
				if (info != null && info.inst != null && (info.lanesChart != null || info.orbChart != null)) {
					info.zip = zp;
					if (info.name == id)
						info.name = Path.withoutExtension(f);
					r.push(info);
				} else {
					removeDir(dir);
					errors[id] = f + ": sem .ogg ou sem chart (.json Psych / .xml orbbox)";
				}
			} catch (e:Dynamic) {
				errors[f] = f + ": erro ao ler";
			}
		}
		// limpa cache de zips que sumiram
		try {
			for (d in FileSystem.readDirectory(cr))
				if (!keep.exists(d))
					removeDir(cr + d + "/");
		} catch (e:Dynamic) {}
		r.sort(function(a, b) return Reflect.compare(a.name.toLowerCase(), b.name.toLowerCase()));
		return r;
	}

	public static function scan(dir:String, id:String):Null<SongInfo> {
		if (!FileSystem.isDirectory(dir))
			return null;
		var info:SongInfo = {
			id: id,
			dir: dir,
			zip: "",
			name: id,
			artist: "",
			inst: null,
			voices: null,
			lanesChart: null,
			orbChart: null,
			video: null
		};
		var oggs:Array<String> = [];
		var jsons:Array<String> = [];
		for (f in FileSystem.readDirectory(dir)) {
			var lf = f.toLowerCase();
			if (lf.endsWith(".mp4") && info.video == null)
				info.video = f;
			else if (lf.endsWith(".ogg"))
				oggs.push(f);
			else if (lf.endsWith(".xml")) {
				var r = OrbChart.isOrb(dir + f);
				if (r != null && info.orbChart == null) {
					info.orbChart = f;
					if (r.get("title") != null && r.get("title") != "")
						info.name = r.get("title");
					info.artist = r.get("artist") ?? "";
				}
			} else if (lf.endsWith(".json"))
				jsons.push(f);
		}
		for (o in oggs) {
			var lo = o.toLowerCase();
			if (info.voices == null && lo.startsWith("voices"))
				info.voices = o;
			if (lo == "inst.ogg")
				info.inst = o;
		}
		if (info.inst == null)
			for (pref in ["song.ogg", "music.ogg", "audio.ogg"])
				for (o in oggs)
					if (info.inst == null && o.toLowerCase() == pref)
						info.inst = o;
		if (info.inst == null)
			for (o in oggs)
				if (info.inst == null && !o.toLowerCase().startsWith("voices"))
					info.inst = o;

		var valid = jsons.filter(function(j) {
			var l = j.toLowerCase();
			return l.indexOf("events") < 0 && l.indexOf("metadata") < 0 && PsychChart.isValid(dir + j);
		});
		for (pref in ["hard", "normal", "easy"])
			for (j in valid)
				if (info.lanesChart == null && j.toLowerCase().indexOf(pref) >= 0)
					info.lanesChart = j;
		if (info.lanesChart == null && valid.length > 0)
			info.lanesChart = valid[0];
		if (info.lanesChart != null && info.orbChart == null) {
			var n = PsychChart.songName(dir + info.lanesChart);
			if (n != null && n != "")
				info.name = n;
		}
		return info;
	}

	/** Apaga o .zip da pasta orb e o cache. */
	public static function delete(s:SongInfo):Void {
		try {
			if (s.zip != "" && FileSystem.exists(s.zip))
				FileSystem.deleteFile(s.zip);
		} catch (e:Dynamic) {}
		removeDir(s.dir);
	}

	static function removeDir(dir:String):Void {
		try {
			for (f in FileSystem.readDirectory(dir))
				FileSystem.deleteFile(dir + f);
			FileSystem.deleteDirectory(dir);
		} catch (e:Dynamic) {}
	}
}
