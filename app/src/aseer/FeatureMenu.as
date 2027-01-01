package aseer
{
    import flash.display.GradientType;
    import flash.display.Graphics;
    import flash.display.DisplayObject;
    import flash.display.InteractiveObject;
    import flash.display.Shape;
    import flash.display.Sprite;
    import flash.desktop.Clipboard;
    import flash.desktop.ClipboardFormats;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.events.TimerEvent;
    import flash.filters.DropShadowFilter;
    import flash.geom.Matrix;
    import flash.geom.Point;
    import flash.text.TextField;
    import flash.text.TextFieldType;
    import flash.text.TextFormat;
    import flash.text.TextFormatAlign;
    import flash.utils.Timer;

    /**
     * 进入游戏后的悬浮“游戏助手”。
     * 位于 960×560 的主舞台坐标系内，随后台舞台一起等比缩放。
     */
    public class FeatureMenu extends Sprite
    {
        private static const FONT:String = "AseerCJK";
        private static const SW:Number = 960;
        private static const SH:Number = 560;
        private static const BTN_SIZE:Number = 46;
        private static const PANEL_W:Number = 460;
        private static const PANEL_H:Number = 508;

        private static const C_PANEL:uint = 0xF7FBFF;
        private static const C_TEXT:uint = 0x102238;
        private static const C_MUTED:uint = 0x60768D;
        private static const C_ACCENT:uint = 0x14A5C6;
        private static const C_ACCENT2:uint = 0x1787F1;
        private static const C_OFF:uint = 0xCCD9E5;
        private static const C_ROW:uint = 0xEEF5FC;
        private static const C_ERROR:uint = 0xC94A4A;

        public var onToggle:Function;
        public var onSpeed:Function;
        public var onJump:Function;
        public var onMove:Function;
        public var onRefresh:Function;
        public var onKeyboard:Function;
        public var onMenuClose:Function;

        private var _settings:Object;
        private var _button:Sprite;
        private var _buttonLabel:TextField;
        private var _dim:Sprite;
        private var _panel:Sprite;
        private var _open:Boolean = false;
        private var _switches:Object = {};
        private var _speedButtons:Array = [];
        private var _jumpTf:TextField;
        private var _jumpPh:TextField;
        private var _hintTf:TextField;
        private var _down:Boolean = false;
        private var _dragging:Boolean = false;
        private var _downPoint:Point;
        private var _origX:Number = 0;
        private var _origY:Number = 0;
        private var _refreshBtn:Sprite;
        private var _keyboardBtn:Sprite;
        private var _keyboardBtnLabel:TextField;
        private var _keyboardOn:Boolean = false;
        private var _previousFocus:InteractiveObject;
        private var _inputBox:Sprite;
        private var _pastePopup:Sprite;
        private var _jumpPressTimer:Timer;
        private var _jumpPressPoint:Point;
        private var _jumpPasteReplacesAll:Boolean = false;

        public function FeatureMenu(settings:Object)
        {
            super();
            _settings = settings;
            mouseEnabled = true;
            buildButton();
            buildPanel();
            addEventListener(MouseEvent.CLICK, stopRootEvent);
            addEventListener(MouseEvent.MOUSE_DOWN, stopRootEvent);
            addEventListener(MouseEvent.MOUSE_UP, stopRootEvent);
            addEventListener(MouseEvent.MOUSE_DOWN, onMenuMouseDown, true);
            x = clampX(Number(_settings["menuX"]));
            y = clampY(Number(_settings["menuY"]));
            refresh();
        }

        public function refresh():void
        {
            for (var key:String in _switches)
            {
                paintSwitch(key);
            }
            paintSpeedButtons();
        }

        public function closeMenu():void
        {
            cancelJumpLongPress();
            hidePastePopup();
            _open = false;
            if (_dim != null)
            {
                _dim.visible = false;
            }
            if (_panel != null)
            {
                _panel.visible = false;
            }
            performMenuFocusRestore();
            // 恢复悬浮按钮到用户拖拽保存的位置。
            x = clampX(Number(_settings["menuX"]));
            y = clampY(Number(_settings["menuY"]));
            if (onMenuClose != null)
            {
                onMenuClose();
            }
        }

        public function openMenu():void
        {
            cancelJumpLongPress();
            hidePastePopup();
            rememberFocusBeforeMenu();
            // 面板和遮罩使用完整舞台坐标，打开时先取消悬浮按钮的位移。
            x = 0;
            y = 0;
            _open = true;
            refresh();
            _dim.visible = true;
            _panel.visible = true;
            _hintTf.text = "开关即时生效；透明选项下一场战斗生效。刷新会重启并回到登录界面。";
            _hintTf.textColor = C_MUTED;
            _jumpTf.text = _settings["jumpCode"] == null ? "" : String(_settings["jumpCode"]);
            _jumpPasteReplacesAll = false;
            updateJumpPlaceholder();
        }

        private function rememberFocusBeforeMenu():void
        {
            _previousFocus = null;
            if (stage == null)
            {
                return;
            }
            var f:InteractiveObject = stage.focus;
            if (f is DisplayObject && this.contains(f as DisplayObject))
            {
                return;
            }
            _previousFocus = f;
        }

        private function performMenuFocusRestore():void
        {
            if (stage == null)
            {
                _previousFocus = null;
                return;
            }
            var cf:InteractiveObject = stage.focus;
            if (!(cf is DisplayObject) || !this.contains(cf as DisplayObject))
            {
                _previousFocus = null;
                return;
            }
            var pf:InteractiveObject = _previousFocus;
            _previousFocus = null;
            if (pf == null)
            {
                stage.focus = null;
                return;
            }
            var pdo:DisplayObject = pf as DisplayObject;
            if (pdo != null && pdo.stage == null)
            {
                stage.focus = null;
                return;
            }
            stage.focus = pf;
        }

        // ------------------------------------------------------------------ //
        // 构建
        // ------------------------------------------------------------------ //
        private function buildButton():void
        {
            _button = new Sprite();
            _button.mouseEnabled = true;
            _button.buttonMode = true;
            _button.mouseChildren = false;
            var g:Graphics = _button.graphics;
            var m:Matrix = new Matrix();
            m.createGradientBox(BTN_SIZE, BTN_SIZE, -Math.PI / 4, 0, 0);
            g.beginFill(0x0A1728, 0.92);
            g.drawCircle(BTN_SIZE / 2, BTN_SIZE / 2, 24);
            g.endFill();
            g.beginGradientFill(GradientType.LINEAR, [0x2BD4EC, 0x1580EB], [1, 1], [0, 255], m);
            g.lineStyle(1.5, 0x6BE6F8, 0.85);
            g.drawCircle(BTN_SIZE / 2, BTN_SIZE / 2, 21);
            g.endFill();
            _button.filters = [new DropShadowFilter(8, 90, 0x00101F, 0.55, 10, 10, 1, 2, false, false, false)];
            _buttonLabel = label("辅", 19, 0xFFFFFF, true, BTN_SIZE, 26, 0, 9);
            _buttonLabel.mouseEnabled = false;
            _button.addChild(_buttonLabel);
            _button.addEventListener(MouseEvent.MOUSE_DOWN, onButtonDown);
            _button.addEventListener(MouseEvent.CLICK, stopRootEvent);
            addChild(_button);
        }

        private function buildPanel():void
        {
            _dim = new Sprite();
            _dim.mouseEnabled = true;
            _dim.graphics.beginFill(0x02070D, 0.62);
            _dim.graphics.drawRect(0, 0, SW, SH);
            _dim.graphics.endFill();
            _dim.addEventListener(MouseEvent.CLICK, onDimClick);
            _dim.visible = false;
            addChild(_dim);

            _panel = new Sprite();
            _panel.x = (SW - PANEL_W) / 2;
            _panel.y = 26;
            _panel.mouseEnabled = true;
            _panel.mouseChildren = true;
            _panel.visible = false;
            _panel.graphics.beginFill(C_PANEL, 1);
            _panel.graphics.drawRoundRect(0, 0, PANEL_W, PANEL_H, 22);
            _panel.graphics.endFill();
            _panel.filters = [new DropShadowFilter(24, 90, 0x000000, 0.4, 30, 30, 1, 2, false, false, false)];
            addChild(_panel);

            _panel.addChild(label("游戏助手", 24, C_TEXT, true, 190, 36, 28, 16));
            _panel.addChild(label("ZLflash 本地增强", 12, C_MUTED, false, 200, 20, 28, 48));

            // 头部快捷按钮：刷新当前画面 / 虚拟键盘
            _refreshBtn = headerButton("刷新", 228, 16, 78);
            _refreshBtn.addEventListener(MouseEvent.CLICK, onRefreshClick);
            _keyboardBtn = headerButton("键盘", 312, 16, 78);
            _keyboardBtn.addEventListener(MouseEvent.CLICK, onKeyboardClick);
            _keyboardBtnLabel = _keyboardBtn.getChildAt(0) as TextField;
            paintKeyboardButton();

            // 关闭按钮
            var close:Sprite = new Sprite();
            close.x = PANEL_W - 50;
            close.y = 16;
            close.mouseEnabled = true;
            close.buttonMode = true;
            close.graphics.beginFill(0xE9F1F8, 1);
            close.graphics.drawCircle(16, 16, 16);
            close.graphics.endFill();
            close.addEventListener(MouseEvent.CLICK, onCloseClick);
            _panel.addChild(close);
            close.addChild(label("×", 22, 0x4B637C, false, 32, 28, 0, 2));

            addToggle("hideUsers", "隐藏其他用户", 64);
            addToggle("skillClear", "技能透明（下一场战斗）", 108);
            addToggle("petClear", "精灵透明（下一场战斗）", 152);
            addToggle("autoRecover", "战斗后自动恢复全队", 196);
            addToggle("autoConfirm", "自动确认弹窗 / 结算", 240);

            _panel.addChild(label("游戏倍速", 14, C_TEXT, true, 200, 22, 28, 294));
            addSpeedButton(1.0, 28, "1.0x");
            addSpeedButton(1.5, 154, "1.5x");
            addSpeedButton(2.0, 280, "2.0x");

            _panel.addChild(label("活动 / 地图直达", 14, C_TEXT, true, 260, 22, 28, 374));
            _panel.addChild(label("输入活动代码或地图 ID；长按粘贴会替换旧内容", 12, C_MUTED, false, 340, 18, 28, 396));

            _inputBox = new Sprite();
            _inputBox.x = 28;
            _inputBox.y = 420;
            _inputBox.mouseEnabled = true;
            _panel.addChild(_inputBox);
            _inputBox.graphics.beginFill(0xEEF5FC, 1);
            _inputBox.graphics.lineStyle(1, 0xD5E2F0, 1);
            _inputBox.graphics.drawRoundRect(0.5, 0.5, 290, 41, 11);
            _inputBox.graphics.endFill();
            _jumpTf = new TextField();
            _jumpTf.type = TextFieldType.INPUT;
            _jumpTf.multiline = false;
            _jumpTf.wordWrap = false;
            _jumpTf.background = false;
            _jumpTf.border = false;
            _jumpTf.embedFonts = true;
            _jumpTf.x = 12;
            _jumpTf.y = 9;
            _jumpTf.width = 266;
            _jumpTf.height = 26;
            _jumpTf.maxChars = 120;
            var jf:TextFormat = new TextFormat(FONT, 14, C_TEXT);
            _jumpTf.defaultTextFormat = jf;
            _jumpTf.setTextFormat(jf);
            _jumpTf.addEventListener(Event.CHANGE, onJumpTextChanged);
            _jumpTf.addEventListener(KeyboardEvent.KEY_DOWN, onJumpKeyDown);
            _inputBox.addChild(_jumpTf);
            _jumpPh = label("活动代码 / 地图 ID，例如 1", 13, 0x98ADC1, false, 270, 22, 12, 11);
            _inputBox.addChild(_jumpPh);
            _inputBox.swapChildren(_jumpPh, _jumpTf);
            _inputBox.addEventListener(MouseEvent.MOUSE_DOWN, onJumpPointerDown);

            // 手机端没有可用的系统长按菜单，长按输入框后在上方弹出“粘贴”按钮。
            _pastePopup = new Sprite();
            _pastePopup.x = 131;
            _pastePopup.y = 376;
            _pastePopup.mouseEnabled = true;
            _pastePopup.buttonMode = true;
            _pastePopup.visible = false;
            _pastePopup.graphics.beginFill(0x132B42, 0.98);
            _pastePopup.graphics.drawRoundRect(0, 0, 84, 34, 10);
            _pastePopup.graphics.endFill();
            _pastePopup.graphics.beginFill(0x132B42, 0.98);
            _pastePopup.graphics.moveTo(35, 33);
            _pastePopup.graphics.lineTo(49, 33);
            _pastePopup.graphics.lineTo(42, 41);
            _pastePopup.graphics.lineTo(35, 33);
            _pastePopup.graphics.endFill();
            _pastePopup.filters = [new DropShadowFilter(7, 90, 0x000000, 0.38, 10, 10, 1, 2, false, false, false)];
            var pasteLabel:TextField = label("粘贴", 13, 0xFFFFFF, true, 84, 22, 0, 6);
            var pasteFmt:TextFormat = pasteLabel.defaultTextFormat;
            pasteFmt.align = TextFormatAlign.CENTER;
            pasteLabel.defaultTextFormat = pasteFmt;
            pasteLabel.setTextFormat(pasteFmt);
            _pastePopup.addChild(pasteLabel);
            _pastePopup.addEventListener(MouseEvent.MOUSE_DOWN, stopRootEvent);
            _pastePopup.addEventListener(MouseEvent.CLICK, onPasteClick);
            _panel.addChild(_pastePopup);

            var go:Sprite = new Sprite();
            go.x = 330;
            go.y = 420;
            go.mouseEnabled = true;
            go.buttonMode = true;
            go.graphics.beginFill(0x1288C8, 1);
            go.graphics.drawRoundRect(0, 0, 102, 42, 11);
            go.graphics.endFill();
            go.addEventListener(MouseEvent.CLICK, onJumpClick);
            _panel.addChild(go);
            var goLabel:TextField = label("打开", 15, 0xFFFFFF, true, 102, 22, 0, 10);
            goLabel.mouseEnabled = false;
            go.addChild(goLabel);

            _hintTf = label("", 12, C_MUTED, false, 404, 32, 28, 470);
            _hintTf.multiline = true;
            _hintTf.wordWrap = true;
            _panel.addChild(_hintTf);
        }

        private function headerButton(caption:String, x:Number, y:Number, width:Number):Sprite
        {
            var b:Sprite = new Sprite();
            b.x = x;
            b.y = y;
            b.mouseEnabled = true;
            b.buttonMode = true;
            b.graphics.beginFill(0xE6F1FB, 1);
            b.graphics.lineStyle(1, 0xBFD4E8, 1);
            b.graphics.drawRoundRect(0.5, 0.5, width - 1, 33, 9);
            b.graphics.endFill();
            var t:TextField = label(caption, 13, C_TEXT, true, width, 22, 0, 7);
            t.mouseEnabled = false;
            var fmt:TextFormat = t.defaultTextFormat;
            fmt.align = TextFormatAlign.CENTER;
            t.defaultTextFormat = fmt;
            t.setTextFormat(fmt);
            b.addChild(t);
            _panel.addChild(b);
            return b;
        }

        private function paintKeyboardButton():void
        {
            if (_keyboardBtn == null)
            {
                return;
            }
            var g:Graphics = _keyboardBtn.graphics;
            g.clear();
            g.beginFill(_keyboardOn ? C_ACCENT2 : 0xE6F1FB, 1);
            g.lineStyle(1, _keyboardOn ? C_ACCENT2 : 0xBFD4E8, 1);
            g.drawRoundRect(0.5, 0.5, 77, 33, 9);
            g.endFill();
            if (_keyboardBtnLabel != null)
            {
                var color:uint = _keyboardOn ? 0xFFFFFF : C_TEXT;
                _keyboardBtnLabel.textColor = color;
                var fmt:TextFormat = _keyboardBtnLabel.defaultTextFormat;
                fmt.color = color;
                _keyboardBtnLabel.defaultTextFormat = fmt;
                _keyboardBtnLabel.setTextFormat(fmt);
            }
        }

        public function setKeyboardState(on:Boolean):void
        {
            _keyboardOn = on;
            paintKeyboardButton();
        }

        private function onRefreshClick(e:MouseEvent):void
        {
            var ok:Boolean = false;
            if (onRefresh != null)
            {
                ok = Boolean(onRefresh());
            }
            if (ok)
            {
                closeMenu();
            }
            else if (_hintTf != null)
            {
                _hintTf.text = "刷新失败：请手动关闭应用后重新打开。";
                _hintTf.textColor = C_ERROR;
            }
        }

        private function onKeyboardClick(e:MouseEvent):void
        {
            if (onKeyboard != null)
            {
                onKeyboard();
            }
            closeMenu();
        }

        private function addToggle(key:String, caption:String, rowY:Number):void
        {
            var row:Sprite = new Sprite();
            row.x = 20;
            row.y = rowY;
            row.mouseEnabled = true;
            row.buttonMode = true;
            row.graphics.beginFill(C_ROW, 1);
            row.graphics.drawRoundRect(0, 0, PANEL_W - 40, 40, 10);
            row.graphics.endFill();
            row.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void { toggleSetting(key); });
            _panel.addChild(row);

            var lbl:TextField = label(caption, 15, C_TEXT, false, 310, 24, 14, 8);
            lbl.mouseEnabled = false;
            row.addChild(lbl);

            var sw:Sprite = new Sprite();
            sw.x = PANEL_W - 40 - 68;
            sw.y = 5;
            sw.mouseEnabled = false;
            row.addChild(sw);
            _switches[key] = sw;
            paintSwitch(key);
        }

        private function addSpeedButton(value:Number, x:Number, caption:String):void
        {
            var b:Sprite = new Sprite();
            b.x = x;
            b.y = 318;
            b.mouseEnabled = true;
            b.buttonMode = true;
            b.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void { pickSpeed(value); });
            _panel.addChild(b);
            var t:TextField = label(caption, 14, C_TEXT, true, 112, 24, 0, 8);
            var tfAlign:TextFormat = t.defaultTextFormat;
            tfAlign.align = TextFormatAlign.CENTER;
            t.defaultTextFormat = tfAlign;
            t.setTextFormat(tfAlign);
            b.addChild(t);
            _speedButtons.push({sprite:b, text:t, value:value});
            paintSpeedButtons();
        }

        private function paintSwitch(key:String):void
        {
            var sw:Sprite = _switches[key];
            if (sw == null)
            {
                return;
            }
            var on:Boolean = Boolean(_settings[key]);
            var g:Graphics = sw.graphics;
            g.clear();
            g.beginFill(on ? C_ACCENT : C_OFF, 1);
            g.drawRoundRect(0, 0, 56, 30, 15);
            g.endFill();
            var knobX:Number = on ? 41 : 15;
            g.beginFill(0xFFFFFF, 0.98);
            g.drawCircle(knobX, 15, 10.5);
            g.endFill();
            sw.filters = [new DropShadowFilter(2, 90, 0x163A52, on ? 0.25 : 0.12, 4, 4, 1, 2, false, false, false)];
        }

        private function paintSpeedButtons():void
        {
            var selected:Number = Number(_settings["speed"]);
            for each (var item:Object in _speedButtons)
            {
                var b:Sprite = item["sprite"];
                var t:TextField = item["text"];
                var value:Number = Number(item["value"]);
                var on:Boolean = Math.abs(value - selected) < 0.01;
                var g:Graphics = b.graphics;
                g.clear();
                g.beginFill(on ? C_ACCENT2 : 0xEAF2FA, 1);
                g.lineStyle(1, on ? C_ACCENT2 : 0xD5E2F0, 1);
                g.drawRoundRect(0.5, 0.5, 111, 37, 10);
                g.endFill();
                t.textColor = on ? 0xFFFFFF : 0x46617C;
                var fmt:TextFormat = t.defaultTextFormat;
                fmt.color = t.textColor;
                t.defaultTextFormat = fmt;
                t.setTextFormat(fmt);
            }
        }

        // ------------------------------------------------------------------ //
        // 交互
        // ------------------------------------------------------------------ //
        private function toggleSetting(key:String):void
        {
            if (_settings == null)
            {
                return;
            }
            _settings[key] = !Boolean(_settings[key]);
            paintSwitch(key);
            if (onToggle != null)
            {
                onToggle(key, Boolean(_settings[key]));
            }
        }

        private function pickSpeed(value:Number):void
        {
            _settings["speed"] = value;
            paintSpeedButtons();
            if (onSpeed != null)
            {
                onSpeed(value);
            }
        }

        private function updateJumpPlaceholder(e:Event = null):void
        {
            if (_jumpPh != null && _jumpTf != null)
            {
                _jumpPh.visible = _jumpTf.text == "";
            }
        }

        private function onJumpTextChanged(e:Event = null):void
        {
            hidePastePopup();
            updateJumpPlaceholder(e);
        }

        private function onJumpPointerDown(e:MouseEvent):void
        {
            cancelJumpLongPress();
            _jumpPasteReplacesAll = false;
            hidePastePopup();
            _jumpPressPoint = new Point(e.stageX, e.stageY);
            if (stage != null && _jumpTf.mouseEnabled)
            {
                // 普通点按照常使用系统输入法；长按会在计时结束后暂时抑制输入法。
                _jumpTf.needsSoftKeyboard = true;
                stage.focus = _jumpTf;
                stage.addEventListener(MouseEvent.MOUSE_MOVE, onJumpPointerMove, true);
                stage.addEventListener(MouseEvent.MOUSE_UP, onJumpPointerUp, true);
            }
            _jumpPressTimer = new Timer(450, 1);
            _jumpPressTimer.addEventListener(TimerEvent.TIMER, onJumpLongPressTimer);
            _jumpPressTimer.start();
        }

        private function onJumpPointerMove(e:MouseEvent):void
        {
            if (_jumpPressPoint == null)
            {
                return;
            }
            var dx:Number = e.stageX - _jumpPressPoint.x;
            var dy:Number = e.stageY - _jumpPressPoint.y;
            if (Math.sqrt(dx * dx + dy * dy) > 10)
            {
                // 手指移动视为调整光标或选择文字，不弹出粘贴按钮。
                cancelJumpLongPress();
                hidePastePopup();
            }
        }

        private function onJumpPointerUp(e:MouseEvent):void
        {
            stopJumpPressTracking();
            _jumpPressPoint = null;
        }

        private function onJumpLongPressTimer(e:TimerEvent):void
        {
            if (_jumpPressPoint == null || _pastePopup == null)
            {
                return;
            }
            // 长按是粘贴手势：先收起/阻止系统键盘，保证“粘贴”气泡紧贴输入框且不被遮挡。
            _jumpTf.needsSoftKeyboard = false;
            if (stage != null)
            {
                stage.focus = null;
                stage.focus = _jumpTf;
            }
            _jumpPasteReplacesAll = true;
            showPastePopup();
        }

        private function showPastePopup():void
        {
            if (_pastePopup != null)
            {
                _pastePopup.visible = true;
            }
        }

        private function hidePastePopup():void
        {
            if (_pastePopup != null)
            {
                _pastePopup.visible = false;
            }
        }

        private function stopJumpPressTracking():void
        {
            if (_jumpPressTimer != null)
            {
                _jumpPressTimer.removeEventListener(TimerEvent.TIMER, onJumpLongPressTimer);
                _jumpPressTimer.stop();
                _jumpPressTimer = null;
            }
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, onJumpPointerMove, true);
                stage.removeEventListener(MouseEvent.MOUSE_UP, onJumpPointerUp, true);
            }
        }

        private function cancelJumpLongPress():void
        {
            stopJumpPressTracking();
            _jumpPressPoint = null;
        }

        private function onMenuMouseDown(e:MouseEvent):void
        {
            if (_pastePopup == null || !_pastePopup.visible)
            {
                return;
            }
            var target:DisplayObject = e.target as DisplayObject;
            if (target == null)
            {
                hidePastePopup();
                return;
            }
            if (!_pastePopup.contains(target) && (_inputBox == null || !_inputBox.contains(target)))
            {
                hidePastePopup();
            }
        }

        private function onPasteClick(e:MouseEvent):void
        {
            e.stopPropagation();
            hidePastePopup();
            cancelJumpLongPress();

            var clipText:String = "";
            var readError:Boolean = false;
            try
            {
                var clip:Clipboard = Clipboard.generalClipboard;
                if (clip != null && clip.hasFormat(ClipboardFormats.TEXT_FORMAT))
                {
                    var raw:Object = clip.getData(ClipboardFormats.TEXT_FORMAT);
                    if (raw != null)
                    {
                        clipText = String(raw);
                    }
                }
            }
            catch (err:Error)
            {
                readError = true;
                AppLog.log("jump paste clipboard read failed: " + err.name);
            }

            if (readError)
            {
                _hintTf.text = "无法读取剪贴板，请确认系统允许粘贴后再试。";
                _hintTf.textColor = C_ERROR;
                focusJumpFieldAtEnd();
                return;
            }

            // 单行输入框：把多行或制表符压成空格，并去掉首尾空白。
            clipText = clipText.replace(/[\r\n\t]+/g, " ").replace(/^\s+|\s+$/g, "");
            if (clipText == "")
            {
                _hintTf.text = "剪贴板中没有可粘贴的文本。";
                _hintTf.textColor = C_ERROR;
                focusJumpFieldAtEnd();
                return;
            }

            var current:String = _jumpTf.text;
            var replacedAll:Boolean = _jumpPasteReplacesAll;
            var start:int;
            var end:int;
            if (replacedAll)
            {
                // 长按粘贴是替换手势：无论旧选区是否被系统点按折叠，
                // 都替换整段旧码，避免和上一次的活动码拼接。
                start = 0;
                end = current.length;
            }
            else
            {
                start = _jumpTf.selectionBeginIndex;
                end = _jumpTf.selectionEndIndex;
            }
            if (start < 0 || start > current.length)
            {
                start = current.length;
            }
            if (end < 0 || end > current.length)
            {
                end = current.length;
            }
            if (start > end)
            {
                var swap:int = start;
                start = end;
                end = swap;
            }

            var available:int = _jumpTf.maxChars - (current.length - (end - start));
            if (available <= 0)
            {
                _hintTf.text = "输入内容已达到 120 个字符上限。";
                _hintTf.textColor = C_ERROR;
                focusJumpFieldAtEnd();
                return;
            }
            if (clipText.length > available)
            {
                clipText = clipText.substr(0, available);
            }

            try
            {
                _jumpTf.replaceText(start, end, clipText);
                var caret:int = start + clipText.length;
                _jumpTf.setSelection(caret, caret);
                updateJumpPlaceholder();
                // 粘贴已完成，收起系统键盘，让输入框和“打开”按钮重新可见。
                if (stage != null)
                {
                    stage.focus = null;
                }
                _jumpTf.needsSoftKeyboard = true;
                _jumpPasteReplacesAll = false;
                _hintTf.text = "已粘贴，点击“打开”即可跳转。";
                _hintTf.textColor = C_MUTED;
                AppLog.log("jump paste inserted; length=" + clipText.length + "; replacedAll=" + replacedAll);
            }
            catch (pasteErr:Error)
            {
                AppLog.log("jump paste insert failed: " + pasteErr.name);
                _hintTf.text = "粘贴失败，请重试或改用虚拟键盘输入。";
                _hintTf.textColor = C_ERROR;
            }
        }

        private function focusJumpFieldAtEnd():void
        {
            if (_jumpTf == null)
            {
                return;
            }
            if (stage != null)
            {
                stage.focus = _jumpTf;
            }
            try
            {
                _jumpTf.setSelection(_jumpTf.length, _jumpTf.length);
            }
            catch (focusErr:Error)
            {
            }
        }

        private function onJumpKeyDown(e:KeyboardEvent):void
        {
            hidePastePopup();
            if (e.keyCode == 13)
            {
                doJump();
            }
        }

        private function onJumpClick(e:MouseEvent):void
        {
            doJump();
        }

        private function doJump():void
        {
            cancelJumpLongPress();
            hidePastePopup();
            var code:String = _jumpTf.text.replace(/^\s+|\s+$/g, "");
            if (code == "")
            {
                _hintTf.text = "请输入活动代码、地图 ID 或模块地址。";
                _hintTf.textColor = C_ERROR;
                if (stage != null)
                {
                    stage.focus = _jumpTf;
                }
                return;
            }
            if (stage != null)
            {
                stage.focus = null;
            }
            var ok:Boolean = onJump == null ? false : Boolean(onJump(code));
            if (ok)
            {
                // 一次跳转完成后清空，避免下一次输入沿用旧码。
                _jumpTf.text = "";
                updateJumpPlaceholder();
                closeMenu();
            }
            else
            {
                _hintTf.text = "当前游戏组件尚未准备好，请稍后再试。";
                _hintTf.textColor = C_ERROR;
            }
        }

        private function onCloseClick(e:MouseEvent):void
        {
            closeMenu();
        }

        private function onDimClick(e:MouseEvent):void
        {
            closeMenu();
        }

        private function onButtonDown(e:MouseEvent):void
        {
            e.stopPropagation();
            _down = true;
            _dragging = false;
            _origX = x;
            _origY = y;
            _downPoint = pointerLocal();
            if (stage != null)
            {
                stage.addEventListener(MouseEvent.MOUSE_MOVE, onDragMove, true);
                stage.addEventListener(MouseEvent.MOUSE_UP, onDragUp, true);
            }
        }

        private function pointerLocal():Point
        {
            var px:Number = stage == null ? 0 : stage.mouseX;
            var py:Number = stage == null ? 0 : stage.mouseY;
            return globalToLocal(new Point(px, py));
        }

        private function onDragMove(e:MouseEvent):void
        {
            if (!_down)
            {
                return;
            }
            var p:Point = pointerLocal();
            if (!_dragging && Point.distance(p, _downPoint) > 6)
            {
                _dragging = true;
            }
            if (_dragging)
            {
                x = clampX(_origX + p.x - _downPoint.x);
                y = clampY(_origY + p.y - _downPoint.y);
            }
        }

        private function onDragUp(e:MouseEvent):void
        {
            if (!_down)
            {
                return;
            }
            _down = false;
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, onDragMove, true);
                stage.removeEventListener(MouseEvent.MOUSE_UP, onDragUp, true);
            }
            if (_dragging)
            {
                _dragging = false;
                _settings["menuX"] = x;
                _settings["menuY"] = y;
                if (onMove != null)
                {
                    onMove(x, y);
                }
            }
            else
            {
                if (_open)
                {
                    closeMenu();
                }
                else
                {
                    openMenu();
                }
            }
            e.stopPropagation();
        }

        private function stopRootEvent(e:MouseEvent):void
        {
            e.stopPropagation();
        }

        private function clampX(v:Number):Number
        {
            if (isNaN(v))
            {
                v = SW - BTN_SIZE - 10;
            }
            return Math.max(0, Math.min(SW - BTN_SIZE, v));
        }

        private function clampY(v:Number):Number
        {
            if (isNaN(v))
            {
                v = 8;
            }
            return Math.max(0, Math.min(SH - BTN_SIZE, v));
        }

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
            tf.embedFonts = true;
            var fmt:TextFormat = new TextFormat(FONT, size, color, bold);
            tf.defaultTextFormat = fmt;
            tf.setTextFormat(fmt);
            return tf;
        }
    }
}
