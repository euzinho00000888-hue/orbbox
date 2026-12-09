package;

/** Pede a permissao de armazenamento no Android (necessaria para ler a pasta .orb). */
class Perm {
	public static function request():Void {
		#if android
		try {
			var f = lime.system.JNI.createStaticMethod("com/orbbox/game/Perm", "request", "()V");
			f();
		} catch (e:Dynamic) {}
		#end
	}
}
