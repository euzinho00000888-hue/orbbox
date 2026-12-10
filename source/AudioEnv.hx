package;

import haxe.io.Bytes;
import lime.media.AudioBuffer;
import openfl.media.Sound;

/** Carrega a musica e calcula o volume dela ao longo do tempo (para animar o circulo). */
class AudioEnv {
	static inline var STEP_MS:Float = 20;

	public var sound:Sound;

	var env:Array<Float> = [];

	public function new(path:String) {
		var buf:AudioBuffer = null;
		try {
			buf = AudioBuffer.fromFile(path);
		} catch (e:Dynamic) {}
		if (buf == null || buf.data == null) {
			sound = Sound.fromFile(path);
			return;
		}
		sound = Sound.fromAudioBuffer(buf);
		try {
			analyze(buf);
		} catch (e:Dynamic) {
			env = [];
		}
	}

	function analyze(buf:AudioBuffer):Void {
		if (buf.bitsPerSample != 16 || buf.channels < 1)
			return;
		var b:Bytes = buf.data.buffer;
		var off = buf.data.byteOffset;
		var frames = Std.int(buf.data.byteLength / (2 * buf.channels));
		var perBin = Std.int(buf.sampleRate * STEP_MS / 1000);
		var stride = 4; // le 1 de cada 4 amostras (rapido e suficiente)
		var max = 0.0001;
		var f = 0;
		while (f < frames) {
			var end = Std.int(Math.min(frames, f + perBin));
			var sum = 0.0;
			var n = 0;
			var k = f;
			while (k < end) {
				var s = b.getUInt16(off + k * 2 * buf.channels);
				if (s > 32767)
					s -= 65536;
				sum += s * s;
				n++;
				k += stride;
			}
			var rms = n > 0 ? Math.sqrt(sum / n) : 0;
			env.push(rms);
			if (rms > max)
				max = rms;
			f = end;
		}
		for (i in 0...env.length)
			env[i] /= max;
	}

	/** Volume (0 a 1) no tempo t em ms. Retorna -1 se nao deu para analisar. */
	public function level(t:Float):Float {
		if (env.length == 0)
			return -1;
		var i = Std.int(t / STEP_MS);
		if (i < 0 || i >= env.length)
			return 0;
		return env[i];
	}
}
