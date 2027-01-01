package aseer
{
    import flash.display.DisplayObject;
    import flash.display.Graphics;
    import flash.display.InteractiveObject;
    import flash.display.Sprite;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.events.TextEvent;
    import flash.events.TimerEvent;
    import flash.text.TextField;
    import flash.text.TextFieldType;
    import flash.text.TextFormat;
    import flash.text.TextFormatAlign;
    import flash.utils.Timer;

    /**
     * 游戏内虚拟键盘。按下按键时向游戏当前焦点派发 KEY_DOWN / KEY_UP，
     * 焦点若是输入框，则同时模拟文本输入。
     * 只覆盖屏幕下半部分，可随时收起；不改变 Android 系统输入法。
     */
    public class VirtualKeyboard extends Sprite
    {
        private static const FONT:String = "AseerCJK";
        private static const W:Number = 920;
        private static const H:Number = 248;
        private static const PAD_X:Number = 12;
        private static const GAP:Number = 4;
        private static const KEY_H:Number = 34;
        private static const TOP:Number = 46;

        public var onVisibilityChange:Function;
        public var targetProvider:Function;

        private var _keyLayer:Sprite;
        private var _keySprites:Array = [];
        private var _upTimers:Array = [];
        private var _keyLogs:int = 0;
        private var _page:int = 0;
        private var _shift:Boolean = false;

        public function VirtualKeyboard()
        {
            super();
            visible = false;
            mouseEnabled = true;
            x = (960 - W) / 2;
            y = 560 - H - 12;
            buildFrame();
            rebuildKeys();
            addEventListener(MouseEvent.CLICK, stopMouse);
            addEventListener(MouseEvent.MOUSE_DOWN, stopMouse);
            addEventListener(MouseEvent.MOUSE_UP, stopMouse);
        }

        // ------------------------------------------------------------------ //
        // 显示与隐藏
        // ------------------------------------------------------------------ //
        public function show():void
        {
            if (visible)
            {
                return;
            }
            visible = true;
            notifyVisibility(true);
        }

        public function hide():void
        {
            clearTimers();
            if (!visible)
            {
                return;
            }
            visible = false;
            notifyVisibility(false);
        }

        public function toggle():void
        {
            if (visible)
            {
                hide();
            }
            else
            {
                show();
            }
        }

        private function notifyVisibility(on:Boolean):void
        {
            if (onVisibilityChange != null)
            {
                try
                {
                    onVisibilityChange(on);
                }
                catch (e:Error)
                {
                }
            }
        }

        private function stopMouse(e:MouseEvent):void
        {
            // 键盘上的点击不再传给游戏，避免误移动角色或关闭游戏内菜单。
            e.stopPropagation();
        }

        // ------------------------------------------------------------------ //
        // 外框
        // ------------------------------------------------------------------ //
        private function buildFrame():void
        {
            graphics.beginFill(0x0B1B2C, 0.96);
            graphics.lineStyle(1.5, 0x3E7DA6, 1);
            graphics.drawRoundRect(0, 0, W, H, 16);
            graphics.endFill();

            addChild(label("虚拟键盘", 18, 0xFFFFFF, true, 120, 28, 18, 8));
            addChild(label("点击按键发送到游戏焦点；输入框获得焦点时可直接输入", 11, 0x9FC3DD, false, 600, 20, 126, 15));

            var close:Sprite = new Sprite();
            close.x = W - 80;
            close.y = 8;
            close.mouseEnabled = true;
            close.buttonMode = true;
            close.graphics.beginFill(0x1C5C8A, 1);
            close.graphics.lineStyle(1, 0x3F87B5, 1);
            close.graphics.drawRoundRect(0.5, 0.5, 63, 27, 8);
            close.graphics.endFill();
            close.addEventListener(MouseEvent.CLICK, onCloseClick);
            addChild(close);
            var ct:TextField = label("收起", 12, 0xFFFFFF, true, 64, 20, 0, 4);
            centerText(ct);
            close.addChild(ct);

            _keyLayer = new Sprite();
            addChild(_keyLayer);
        }

        private function onCloseClick(e:MouseEvent):void
        {
            hide();
        }

        // ------------------------------------------------------------------ //
        // 键位
        // ------------------------------------------------------------------ //
        private function rebuildKeys():void
        {
            while (_keyLayer.numChildren > 0)
            {
                _keyLayer.removeChildAt(0);
            }
            _keySprites = [];
            var rows:Array = buildRows();
            var y:Number = TOP;
            for each (var row:Array in rows)
            {
                var unitW:Number = (W - PAD_X * 2 - (row.length - 1) * GAP) / 10;
                var x:Number = PAD_X;
                for each (var kd:Object in row)
                {
                    var units:Number = kd["w"] == null ? 1 : Number(kd["w"]);
                    var kw:Number = units * unitW;
                    var key:Sprite = makeKey(kd, kw, KEY_H);
                    key.x = x;
                    key.y = y;
                    _keyLayer.addChild(key);
                    _keySprites.push(key);
                    x += kw + GAP;
                }
                y += KEY_H + GAP;
            }
        }

        private function buildRows():Array
        {
            var rows:Array = [];
            if (_page == 0)
            {
                rows.push([digitKey(1), digitKey(2), digitKey(3), digitKey(4), digitKey(5), digitKey(6), digitKey(7), digitKey(8), digitKey(9), digitKey(0)]);
                rows.push([letterKey("q", 81), letterKey("w", 87), letterKey("e", 69), letterKey("r", 82), letterKey("t", 84),
                    letterKey("y", 89), letterKey("u", 85), letterKey("i", 73), letterKey("o", 79), letterKey("p", 80)]);
                rows.push([letterKey("a", 65), letterKey("s", 83), letterKey("d", 68), letterKey("f", 70), letterKey("g", 71),
                    letterKey("h", 72), letterKey("j", 74), letterKey("k", 75), letterKey("l", 76), sym(";", 186, ";")]);
            }
            else
            {
                rows.push([sym("!", 49, "!"), sym("@", 50, "@"), sym("#", 51, "#"), sym("$", 52, "$"), sym("%", 53, "%"),
                    sym("^", 54, "^"), sym("&", 55, "&"), sym("*", 56, "*"), sym("(", 57, "("), sym(")", 48, ")")]);
                rows.push([sym("_", 189, "_"), sym("+", 187, "+"), sym("-", 189, "-"), sym("=", 187, "="), sym("[", 219, "["),
                    sym("]", 221, "]"), sym("{", 219, "{"), sym("}", 221, "}"), sym(";", 186, ";"), sym(":", 186, ":")]);
                rows.push([sym("'", 222, "'"), sym("\"", 222, "\""), sym(",", 188, ","), sym(".", 190, "."), sym("/", 191, "/"),
                    sym("\\", 220, "\\"), sym("|", 220, "|"), sym("~", 192, "~"), sym("`", 192, "`"), sym("?", 191, "?")]);
            }
            // 第三、四行两个页面共用。
            rows.push([
                {l: "Shift", a: "shift", w: 1.5, t: _shift ? "active" : "special"},
                letterKey("z", 90), letterKey("x", 88), letterKey("c", 67), letterKey("v", 86),
                letterKey("b", 66), letterKey("n", 78), letterKey("m", 77),
                {l: "退格", k: 8, ch: "\b", w: 1.5, t: "special"}
            ]);
            rows.push([
                {l: "Esc", k: 27, w: 1, t: "special"},
                {l: "Tab", k: 9, ch: "\t", w: 1, t: "special"},
                {l: "空格", k: 32, ch: " ", w: 2, t: "normal"},
                {l: "Enter", k: 13, ch: "\r", w: 1, t: "special"},
                {l: "←", k: 37, w: 1, t: "special"},
                {l: "↑", k: 38, w: 1, t: "special"},
                {l: "↓", k: 40, w: 1, t: "special"},
                {l: "→", k: 39, w: 1, t: "special"},
                {l: _page == 0 ? "符号" : "字母", a: "page", w: 1, t: "special"}
            ]);
            return rows;
        }

        private function digitKey(n:int):Object
        {
            var s:String = String(n);
            return {l: s, k: 48 + n, ch: s};
        }

        private function letterKey(lower:String, keyCode:int):Object
        {
            return {l: lower, k: keyCode, ch: lower, letter: true};
        }

        private function sym(labelText:String, keyCode:int, ch:String):Object
        {
            return {l: labelText, k: keyCode, ch: ch};
        }

        private function makeKey(kd:Object, w:Number, h:Number):Sprite
        {
            var b:Sprite = new Sprite();
            b.mouseEnabled = true;
            b.buttonMode = true;
            b.mouseChildren = false;
            var type:String = kd["t"] == null ? "normal" : String(kd["t"]);
            var bg:uint = 0xF1F7FD;
            var line:uint = 0xBFD3E6;
            var col:uint = 0x173A57;
            if (type == "special")
            {
                bg = 0xD3E5F4;
            }
            else if (type == "active")
            {
                bg = 0x1288C8;
                line = 0x1288C8;
                col = 0xFFFFFF;
            }
            var g:Graphics = b.graphics;
            g.beginFill(bg, 1);
            g.lineStyle(1, line, 1);
            g.drawRoundRect(0.5, 0.5, w - 1, h - 1, 7);
            g.endFill();
            var caption:String = kd["l"] == null ? "" : String(kd["l"]);
            if (kd["letter"] == true)
            {
                caption = _shift ? caption.toUpperCase() : caption.toLowerCase();
            }
            var tf:TextField = label(caption, 14, col, true, w, 22, 0, 6);
            centerText(tf);
            b.addChild(tf);
            b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
                onKeyClick(kd);
            });
            return b;
        }

        // ------------------------------------------------------------------ //
        // 按键处理
        // ------------------------------------------------------------------ //
        private function onKeyClick(kd:Object):void
        {
            var action:String = kd["a"] == null ? "" : String(kd["a"]);
            if (action == "shift")
            {
                _shift = !_shift;
                rebuildKeys();
                return;
            }
            if (action == "page")
            {
                _page = _page == 0 ? 1 : 0;
                rebuildKeys();
                return;
            }

            var keyCode:int = int(kd["k"]);
            var text:String = printableChar(kd);
            var charCode:int = 0;
            if (text != null && text != "")
            {
                charCode = text.charCodeAt(0);
            }
            else if (kd["ch"] != null && String(kd["ch"]) != "")
            {
                charCode = String(kd["ch"]).charCodeAt(0);
            }
            var shiftNow:Boolean = _shift;
            var target:InteractiveObject = resolveTarget();
            if (target != null && target != stage && stage != null && stage.focus != target)
            {
                try
                {
                    stage.focus = target;
                }
                catch (focusErr:Error)
                {
                }
            }
            dispatchKey(target, true, keyCode, charCode, shiftNow);
            scheduleKeyUp(target, keyCode, charCode, shiftNow);

            var tf:TextField = focusedInput();
            if (_keyLogs < 30)
            {
                _keyLogs++;
                AppLog.log("vk key=" + keyCode + " targetStage=" + (target == stage) +
                    " targetText=" + (target is TextField) + " input=" + (tf != null));
            }
            if (tf == null)
            {
                return;
            }
            if (keyCode == 8)
            {
                var lenBeforeBack:int = tf.length;
                deleteBackward(tf);
                if (_keyLogs < 30)
                {
                    AppLog.log("vk backspace " + lenBeforeBack + " -> " + tf.length);
                }
                return;
            }
            if (keyCode == 13 || keyCode == 27 || keyCode == 9 || (keyCode >= 37 && keyCode <= 40))
            {
                return;
            }
            if (text != null && text != "")
            {
                var lenBefore:int = tf.length;
                insertText(tf, text);
                if (_keyLogs < 30)
                {
                    AppLog.log("vk text length " + lenBefore + " -> " + tf.length);
                }
            }
        }

        private function printableChar(kd:Object):String
        {
            var s:String = kd["ch"] == null ? "" : String(kd["ch"]);
            if (s == "\r" || s == "\b" || s == "\t")
            {
                return "";
            }
            if (kd["letter"] == true)
            {
                return _shift ? s.toUpperCase() : s.toLowerCase();
            }
            return s;
        }

        private function resolveTarget():InteractiveObject
        {
            var t:InteractiveObject = null;
            if (targetProvider != null)
            {
                try
                {
                    t = targetProvider() as InteractiveObject;
                }
                catch (e:Error)
                {
                    t = null;
                }
            }
            if (t == null)
            {
                t = stage;
            }
            if (t != null)
            {
                var d:DisplayObject = t as DisplayObject;
                if (d != null && (d == this || this.contains(d)))
                {
                    t = stage;
                }
            }
            return t;
        }

        private function focusedInput():TextField
        {
            try
            {
                var f:InteractiveObject = stage == null ? null : stage.focus;
                if (f is TextField)
                {
                    var tf:TextField = f as TextField;
                    if (tf.type == TextFieldType.INPUT)
                    {
                        return tf;
                    }
                }
            }
            catch (e:Error)
            {
            }
            return null;
        }

        private function dispatchKey(target:InteractiveObject, down:Boolean, keyCode:int, charCode:int, shift:Boolean):void
        {
            if (target == null)
            {
                return;
            }
            var type:String = down ? KeyboardEvent.KEY_DOWN : KeyboardEvent.KEY_UP;
            try
            {
                target.dispatchEvent(new KeyboardEvent(type, true, true, charCode, keyCode, 0, false, false, shift, false, false));
            }
            catch (e:Error)
            {
            }
        }

        private function scheduleKeyUp(target:InteractiveObject, keyCode:int, charCode:int, shift:Boolean):void
        {
            var tm:Timer = new Timer(70, 1);
            var kb:VirtualKeyboard = this;
            tm.addEventListener(TimerEvent.TIMER, function(e:TimerEvent):void
            {
                kb.dispatchKey(target, false, keyCode, charCode, shift);
                tm.stop();
                kb.removeUpTimer(tm);
            });
            _upTimers.push(tm);
            tm.start();
        }

        private function removeUpTimer(tm:Timer):void
        {
            for (var i:int = _upTimers.length - 1; i >= 0; i--)
            {
                if (_upTimers[i] == tm)
                {
                    _upTimers.splice(i, 1);
                }
            }
        }

        private function clearTimers():void
        {
            for each (var tm:Timer in _upTimers)
            {
                if (tm != null)
                {
                    try
                    {
                        tm.stop();
                    }
                    catch (e:Error)
                    {
                    }
                }
            }
            _upTimers = [];
        }

        // ------------------------------------------------------------------ //
        // 文本框输入
        // ------------------------------------------------------------------ //
        private function insertText(tf:TextField, text:String):void
        {
            if (tf == null || text == null || text == "")
            {
                return;
            }
            var filtered:String = filterRestricted(tf, text);
            if (filtered == "")
            {
                return;
            }
            var te:TextEvent = new TextEvent(TextEvent.TEXT_INPUT, true, true, filtered);
            try
            {
                tf.dispatchEvent(te);
            }
            catch (e1:Error)
            {
            }
            if (te.isDefaultPrevented())
            {
                return;
            }
            var a:int = tf.selectionBeginIndex;
            var b:int = tf.selectionEndIndex;
            if (a < 0)
            {
                a = tf.text.length;
                b = a;
            }
            if (b < a)
            {
                b = a;
            }
            if (tf.maxChars > 0)
            {
                var room:int = tf.maxChars - tf.length + (b - a);
                if (room <= 0)
                {
                    return;
                }
                if (filtered.length > room)
                {
                    filtered = filtered.substr(0, room);
                }
            }
            var next:String = tf.text.substring(0, a) + filtered + tf.text.substring(b);
            try
            {
                tf.text = next;
                tf.setSelection(a + filtered.length, a + filtered.length);
                tf.dispatchEvent(new Event(Event.CHANGE));
            }
            catch (e2:Error)
            {
            }
        }

        private function deleteBackward(tf:TextField):void
        {
            if (tf == null)
            {
                return;
            }
            var a:int = tf.selectionBeginIndex;
            var b:int = tf.selectionEndIndex;
            if (a < 0)
            {
                a = tf.text.length;
                b = a;
            }
            if (a == b)
            {
                if (a <= 0)
                {
                    return;
                }
                a--;
            }
            if (b < a)
            {
                b = a;
            }
            try
            {
                tf.text = tf.text.substring(0, a) + tf.text.substring(b);
                tf.setSelection(a, a);
                tf.dispatchEvent(new Event(Event.CHANGE));
            }
            catch (e:Error)
            {
            }
        }

        private function filterRestricted(tf:TextField, text:String):String
        {
            var restrict:String = tf.restrict;
            if (restrict == null || restrict == "")
            {
                return text;
            }
            var neg:Boolean = restrict.charAt(0) == "^";
            var body:String = neg ? restrict.substring(1) : restrict;
            var out:String = "";
            for (var i:int = 0; i < text.length; i++)
            {
                if (charAllowed(body, neg, text.charAt(i)))
                {
                    out += text.charAt(i);
                }
            }
            return out;
        }

        private function charAllowed(body:String, negative:Boolean, ch:String):Boolean
        {
            var hit:Boolean = false;
            var code:int = ch.charCodeAt(0);
            var i:int = 0;
            while (i < body.length)
            {
                var c:String = body.charAt(i);
                if (c == "\\" && i + 1 < body.length)
                {
                    c = body.charAt(i + 1);
                    i += 2;
                    if (c == ch)
                    {
                        hit = true;
                    }
                    continue;
                }
                if (i + 2 < body.length && body.charAt(i + 1) == "-")
                {
                    var from:int = c.charCodeAt(0);
                    var to:int = body.charAt(i + 2).charCodeAt(0);
                    if (code >= from && code <= to)
                    {
                        hit = true;
                    }
                    i += 3;
                    continue;
                }
                if (c == ch)
                {
                    hit = true;
                }
                i++;
            }
            return negative ? !hit : hit;
        }

        // ------------------------------------------------------------------ //
        // 绘制辅助
        // ------------------------------------------------------------------ //
        private function label(text:String, size:Number, color:uint, bold:Boolean,
                               width:Number, height:Number, x:Number, y:Number):TextField
        {
            var tf:TextField = new TextField();
            tf.text = text;
            tf.width = width;
            tf.height = height;
            tf.x = x;
            tf.y = y;
            tf.selectable = false;
            tf.mouseEnabled = false;
            tf.tabEnabled = false;
            tf.embedFonts = true;
            var fmt:TextFormat = new TextFormat(FONT, size, color, bold);
            tf.defaultTextFormat = fmt;
            tf.setTextFormat(fmt);
            return tf;
        }

        private function centerText(tf:TextField):void
        {
            if (tf == null)
            {
                return;
            }
            var fmt:TextFormat = tf.defaultTextFormat;
            fmt.align = TextFormatAlign.CENTER;
            tf.defaultTextFormat = fmt;
            tf.setTextFormat(fmt);
        }
    }
}
