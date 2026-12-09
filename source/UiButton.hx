package;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class UiButton extends FlxSpriteGroup {
	public var onClick:Void->Void;
	public var enabled(default, set):Bool = true;
	public var selected(default, set):Bool = false;

	var bg:FlxSprite;
	var label:FlxText;
	var baseCol:Int;

	public function new(x:Float, y:Float, w:Int, h:Int, text:String, size:Int = 24, col:Int = 0xFF2B2B52, ?cb:Void->Void) {
		super(x, y);
		baseCol = col;
		onClick = cb;
		bg = new FlxSprite(0, 0).makeGraphic(w, h, FlxColor.WHITE);
		bg.color = col;
		add(bg);
		label = new FlxText(0, (h - size) / 2 - 2, w, text, size);
		label.alignment = CENTER;
		label.color = FlxColor.WHITE;
		add(label);
	}

	public function setText(t:String):Void {
		label.text = t;
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
		if (enabled && exists && visible && onClick != null && Tap.on(bg))
			onClick();
	}

	function refresh():Void {
		bg.color = !enabled ? 0xFF1A1A2A : (selected ? 0xFF6A4CFF : baseCol);
		label.alpha = enabled ? 1 : 0.4;
	}

	function set_enabled(v:Bool):Bool {
		enabled = v;
		refresh();
		return v;
	}

	function set_selected(v:Bool):Bool {
		selected = v;
		refresh();
		return v;
	}
}
