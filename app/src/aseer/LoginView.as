package aseer
{
    import flash.display.GradientType;
    import flash.display.Graphics;
    import flash.display.Shape;
    import flash.display.Sprite;
    import flash.events.Event;
    import flash.events.FocusEvent;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.filters.DropShadowFilter;
    import flash.geom.Matrix;
    import flash.net.SharedObject;
    import flash.text.TextField;
    import flash.text.TextFieldType;
    import flash.text.TextFormat;
    import flash.text.TextFormatAlign;

    /**
     * 全屏登录界面。设计稿为 960×560，按实际舞台等比缩放。
     * 这个界面属于 Aseer 自己，不依赖官方 Client 的登录页。
     */
    public class LoginView extends Sprite
    {
        private static const DW:Number = 960;
        private static const DH:Number = 560;
        private static const SO_NAME:String = "AseerLogin";
        private static const FONT:String = "AseerCJK";

        private static const C_TEXT:uint = 0xF2F8FF;
        private static const C_MUTED:uint = 0x8EABC8;
        private static const C_CARD_TEXT:uint = 0x102238;
        private static const C_CARD_MUTED:uint = 0x61788F;
        private static const C_ACCENT:uint = 0x14A7C9;
        private static const C_ERROR:uint = 0xD24B4B;
        private static const C_OK:uint = 0x148FB2;
        private static const C_PLACEHOLDER:uint = 0x9CAFC3;

        public var onSubmit:Function;

        private var _bg:Sprite;
        private var _content:Sprite;
        private var _decor:Sprite;
        private var _acctBox:Sprite;
        private var _pwdBox:Sprite;
        private var _acctTf:TextField;
        private var _pwdTf:TextField;
        private var _acctPh:TextField;
        private var _pwdPh:TextField;
        private var _pwdToggle:Sprite;
        private var _pwdToggleTf:TextField;
        private var _rememberHit:Sprite;
        private var _rememberCheck:Shape;
        private var _remember:Boolean = true;
        private var _btn:Sprite;
        private var _btnLabel:TextField;
        private var _statusTf:TextField;
        private var _busy:Boolean = false;
        private var _ready:Boolean = false;
        private var _hover:Boolean = false;
        private var _showPassword:Boolean = false;
        private var _stageW:Number = 960;
        private var _stageH:Number = 560;
        private var _version:String = "1.0.6";
        private var _notice:NoticeDialog;

        public function LoginView(version:String = "1.0.6")
        {
            super();
            _version = version;
            _bg = new Sprite();
            _bg.mouseEnabled = true;
            addChild(_bg);
            _content = new Sprite();
            addChild(_content);
            _decor = new Sprite();
            _decor.mouseEnabled = false;
            _content.addChild(_decor);
            build();
            loadAccountPreference();
            layout(960, 560);
            maybeShowNotice();
        }

        // ------------------------------------------------------------------ //
        // 公共接口：由 App 调用
        // ------------------------------------------------------------------ //
        public function layout(stageW:Number, stageH:Number):void
        {
            if (stageW <= 0 || stageH <= 0)
            {
                return;
            }
            _stageW = stageW;
            _stageH = stageH;
            drawBackground(stageW, stageH);
            var fit:Number = Math.min(stageW / DW, stageH / DH);
            _content.scaleX = fit;
            _content.scaleY = fit;
            _content.x = Math.round((stageW - DW * fit) / 2);
            _content.y = Math.round((stageH - DH * fit) / 2);
            if (_notice != null)
            {
                _notice.layout(stageW, stageH);
            }
        }

        public function setReady(ready:Boolean, message:String = null):void
        {
            _ready = ready;
            if (message != null)
            {
                setStatus(message, ready ? C_OK : C_MUTED);
            }
            paintButton();
        }

        public function showBusy(message:String):void
        {
            _busy = true;
            setEditable(false);
            if (stage != null)
            {
                stage.focus = null;
            }
            setStatus(message, C_OK);
            paintButton();
        }

        public function showError(message:String):void
        {
            _busy = false;
            setEditable(true);
            setStatus(message, C_ERROR);
            paintButton();
        }

        public function showInfo(message:String):void
        {
            _busy = false;
            setEditable(true);
            setStatus(message, C_OK);
            paintButton();
        }

        public function clearPassword():void
        {
            _pwdTf.text = "";
            updatePlaceholders();
        }

        public function focusAccount():void
        {
            if (!_busy && stage != null)
            {
                stage.focus = _acctTf;
            }
        }

        // ------------------------------------------------------------------ //
        // 界面搭建
        // ------------------------------------------------------------------ //
        private function build():void
        {
            // 很淡的轨道装饰，给左侧标题增加太空感。
            _decor.graphics.lineStyle(1, 0x45C6E8, 0.10);
            _decor.graphics.drawEllipse(150, 78, 340, 340);
            _decor.graphics.lineStyle(1, 0x45C6E8, 0.055);
            _decor.graphics.drawEllipse(110, 38, 420, 420);
            _decor.graphics.beginFill(0x1A7DA6, 0.12);
            _decor.graphics.drawCircle(130, 410, 120);
            _decor.graphics.endFill();

            // 品牌标识
            var logo:Sprite = new Sprite();
            logo.x = 68;
            logo.y = 64;
            _content.addChild(logo);
            var lg:Graphics = logo.graphics;
            var lgM:Matrix = new Matrix();
            lgM.createGradientBox(56, 56, Math.PI / 4, 0, 0);
            lg.beginGradientFill(GradientType.LINEAR, [0x27D4EE, 0x1077E8], [1, 1], [0, 255], lgM);
            lg.drawRoundRect(0, 0, 56, 56, 16);
            lg.endFill();
            logo.addChild(label("赛", 27, 0xFFFFFF, true, 56, 38, 0, 8));
            logo.filters = [new DropShadowFilter(10, 90, 0x0A74B8, 0.45, 10, 10, 1, 2, false, false, false)];

            _content.addChild(label("ZLFLASH", 13, 0x58D4EE, true, 160, 20, 138, 68));
            _content.addChild(label("大陆服 · 本地登录器", 14, 0xA9C7E3, false, 250, 22, 138, 92));

            _content.addChild(label("赛尔号", 62, C_TEXT, true, 380, 88, 66, 146));
            _content.addChild(label("米米号登录 · 大陆服", 20, 0x9CCDE8, false, 420, 30, 70, 234));
            _content.addChild(label("真实的 Flash 内核，无需浏览器，直接在手机上畅玩。", 14, C_MUTED, false, 420, 24, 70, 276));

            // 功能标签
            chip("真实 Flash 内核", 68, 334, 148);
            chip("倍速 / 透明", 228, 334, 122);
            chip("隐藏其他用户", 68, 376, 116);
            chip("自动确认 / 恢复", 196, 376, 172);
            chip("记住账号密码", 68, 418, 138);
            chip("Android 深度适配", 218, 418, 170);

            _content.addChild(label("ZLflash " + _version + "  ·  作者：纸折纸鸾", 12, 0x647F99, false, 380, 20, 68, 514));

            // 登录卡片
            var card:Sprite = new Sprite();
            card.x = 508;
            card.y = 46;
            card.mouseEnabled = true;
            _content.addChild(card);
            var cg:Graphics = card.graphics;
            cg.beginFill(0xF7FBFF, 1);
            cg.drawRoundRect(0, 0, 404, 470, 24);
            cg.endFill();
            card.filters = [new DropShadowFilter(24, 90, 0x020A14, 0.35, 28, 28, 1, 2, false, false, false)];

            card.addChild(label("米米号登录", 26, C_CARD_TEXT, true, 300, 36, 28, 26));
            card.addChild(label("使用淘米米米号和密码进入大陆服", 13, C_CARD_MUTED, false, 340, 20, 28, 66));

            card.addChild(label("米米号", 13, 0x536B83, true, 200, 18, 28, 100));
            _acctBox = inputBox(card, 28, 124, 348, "请输入米米号", false);
            card.addChild(label("密码", 13, 0x536B83, true, 200, 18, 28, 188));
            _pwdBox = inputBox(card, 28, 212, 348, "请输入密码", true);

            _rememberHit = new Sprite();
            _rememberHit.x = 22;
            _rememberHit.y = 270;
            _rememberHit.mouseEnabled = true;
            _rememberHit.buttonMode = true;
            _rememberHit.graphics.beginFill(0xFFFFFF, 0);
            _rememberHit.graphics.drawRect(0, 0, 190, 34);
            _rememberHit.graphics.endFill();
            _rememberHit.addEventListener(MouseEvent.CLICK, onRememberClick);
            card.addChild(_rememberHit);
            _rememberCheck = new Shape();
            _rememberCheck.x = 6;
            _rememberCheck.y = 7;
            _rememberHit.addChild(_rememberCheck);
            var rmLabel:TextField = label("记住账号", 13, 0x48627D, false, 120, 22, 32, 6);
            _rememberHit.addChild(rmLabel);
            paintRemember();

            _btn = new Sprite();
            _btn.x = 28;
            _btn.y = 308;
            _btn.mouseEnabled = true;
            _btn.buttonMode = true;
            _btn.addEventListener(MouseEvent.CLICK, onLoginClick);
            _btn.addEventListener(MouseEvent.MOUSE_OVER, onBtnOver);
            _btn.addEventListener(MouseEvent.MOUSE_OUT, onBtnOut);
            _btn.addEventListener(MouseEvent.MOUSE_DOWN, onBtnDown);
            _btn.addEventListener(MouseEvent.MOUSE_UP, onBtnUp);
            card.addChild(_btn);
            _btnLabel = label("正在加载游戏内核…", 18, 0xFFFFFF, true, 348, 26, 0, 13);
            _btnLabel.mouseEnabled = false;
            _btn.addChild(_btnLabel);

            _statusTf = label("", 13, C_CARD_MUTED, false, 348, 40, 28, 370);
            _statusTf.multiline = true;
            _statusTf.wordWrap = true;
            var stFmt:TextFormat = new TextFormat(FONT, 13, C_CARD_MUTED);
            stFmt.align = TextFormatAlign.CENTER;
            stFmt.leading = 4;
            _statusTf.defaultTextFormat = stFmt;
            _statusTf.setTextFormat(stFmt);
            card.addChild(_statusTf);

            card.addChild(label("账号和密码仅保存在本机，请勿在公用设备使用", 12, 0x8095AC, false, 380, 18, 28, 424));
            paintButton();
        }

        private function inputBox(parent:Sprite, x:Number, y:Number, width:Number, placeholder:String, password:Boolean):Sprite
        {
            var box:Sprite = new Sprite();
            box.x = x;
            box.y = y;
            box.mouseEnabled = true;
            parent.addChild(box);

            var tf:TextField = new TextField();
            tf.type = TextFieldType.INPUT;
            tf.multiline = false;
            tf.wordWrap = false;
            tf.background = false;
            tf.border = false;
            tf.selectable = true;
            tf.embedFonts = true;
            tf.displayAsPassword = password;
            tf.restrict = password ? null : "0-9";
            tf.maxChars = password ? 64 : 10;
            tf.x = 14;
            tf.y = 12;
            tf.height = 28;
            tf.width = width - 28 - (password ? 58 : 0);
            var fmt:TextFormat = new TextFormat(FONT, 17, C_CARD_TEXT);
            tf.defaultTextFormat = fmt;
            tf.setTextFormat(fmt);
            tf.addEventListener(KeyboardEvent.KEY_DOWN, onTextFieldKey);
            tf.addEventListener(Event.CHANGE, onTextChange);
            tf.addEventListener(FocusEvent.FOCUS_IN, function(e:FocusEvent):void { paintInput(box, width, true); });
            tf.addEventListener(FocusEvent.FOCUS_OUT, function(e:FocusEvent):void { paintInput(box, width, false); });
            var ph:TextField = label(placeholder, 16, C_PLACEHOLDER, false, width - 28, 24, 14, 13);
            ph.mouseEnabled = false;
            ph.selectable = false;
            box.addChild(ph);
            box.addChild(tf);

            box.addEventListener(MouseEvent.MOUSE_DOWN, function(e:MouseEvent):void
            {
                if (stage != null && tf.mouseEnabled)
                {
                    stage.focus = tf;
                    e.stopPropagation();
                }
            });
            paintInput(box, width, false);

            if (password)
            {
                _pwdTf = tf;
                _pwdPh = ph;
                _pwdToggle = new Sprite();
                _pwdToggle.x = width - 60;
                _pwdToggle.y = 0;
                _pwdToggle.mouseEnabled = true;
                _pwdToggle.buttonMode = true;
                _pwdToggle.graphics.beginFill(0xFFFFFF, 0);
                _pwdToggle.graphics.drawRect(0, 0, 60, 50);
                _pwdToggle.graphics.endFill();
                _pwdToggle.addEventListener(MouseEvent.CLICK, onTogglePassword);
                box.addChild(_pwdToggle);
                _pwdToggleTf = label("显示", 13, 0x1689B5, false, 50, 22, 8, 14);
                var toggleFmt:TextFormat = _pwdToggleTf.defaultTextFormat;
                toggleFmt.align = TextFormatAlign.RIGHT;
                _pwdToggleTf.defaultTextFormat = toggleFmt;
                _pwdToggleTf.setTextFormat(toggleFmt);
                _pwdToggleTf.mouseEnabled = false;
                _pwdToggle.addChild(_pwdToggleTf);
                paintInput(box, width, false);
            }
            else
            {
                _acctTf = tf;
                _acctPh = ph;
            }
            return box;
        }

        private function paintInput(box:Sprite, width:Number, focused:Boolean):void
        {
            var g:Graphics = box.graphics;
            g.clear();
            g.beginFill(0xEEF5FC, 1);
            g.drawRoundRect(0, 0, width, 50, 12);
            g.endFill();
            if (focused)
            {
                g.lineStyle(1.5, 0x18A8C8, 1);
                g.drawRoundRect(0.75, 0.75, width - 1.5, 48.5, 12);
            }
            else
            {
                g.lineStyle(1, 0xD6E3F1, 1);
                g.drawRoundRect(0.5, 0.5, width - 1, 49, 12);
            }
        }

        private function paintButton():void
        {
            if (_btn == null)
            {
                return;
            }
            var g:Graphics = _btn.graphics;
            g.clear();
            var enabled:Boolean = _ready && !_busy;
            if (!enabled)
            {
                g.beginFill(_busy ? 0x5DA8C0 : 0x8FA6BD, 0.95);
                g.drawRoundRect(0, 0, 348, 52, 13);
                g.endFill();
            }
            else
            {
                var m:Matrix = new Matrix();
                m.createGradientBox(348, 52, 0, 0, 0);
                var c1:uint = _hover ? 0x23C8E3 : 0x17B6D8;
                var c2:uint = _hover ? 0x2298F7 : 0x1687F2;
                g.beginGradientFill(GradientType.LINEAR, [c1, c2], [1, 1], [0, 255], m);
                g.drawRoundRect(0, 0, 348, 52, 13);
                g.endFill();
            }
            _btn.buttonMode = enabled;
            if (_btnLabel != null)
            {
                if (_busy)
                {
                    _btnLabel.text = "登录中…";
                }
                else if (!_ready)
                {
                    _btnLabel.text = "正在加载游戏内核…";
                }
                else
                {
                    _btnLabel.text = "登录游戏";
                }
            }
            if (enabled)
            {
                _btn.filters = [new DropShadowFilter(9, 90, 0x0A63AE, _hover ? 0.5 : 0.35, 12, 12, 1, 2, false, false, false)];
            }
            else
            {
                _btn.filters = null;
            }
        }

        private function paintRemember():void
        {
            var g:Graphics = _rememberCheck.graphics;
            g.clear();
            g.beginFill(_remember ? 0x169FC2 : 0xFFFFFF, 1);
            g.lineStyle(1.2, _remember ? 0x169FC2 : 0xB6C7D9, 1);
            g.drawRoundRect(0, 0, 18, 18, 5);
            g.endFill();
            if (_remember)
            {
                g.lineStyle(2.2, 0xFFFFFF, 1);
                g.moveTo(4.2, 9.3);
                g.lineTo(7.7, 12.6);
                g.lineTo(13.6, 5.8);
            }
        }

        // ------------------------------------------------------------------ //
        // 交互
        // ------------------------------------------------------------------ //
        private function onTextFieldKey(e:KeyboardEvent):void
        {
            if (e.keyCode == 13)
            {
                submit();
            }
        }

        private function onTextChange(e:Event):void
        {
            updatePlaceholders();
            if (_statusTf != null && _statusTf.textColor == C_ERROR)
            {
                setStatus("", C_CARD_MUTED);
            }
        }

        private function updatePlaceholders():void
        {
            if (_acctPh != null)
            {
                _acctPh.visible = (_acctTf.text == "");
            }
            if (_pwdPh != null)
            {
                _pwdPh.visible = (_pwdTf.text == "");
            }
            if (_pwdToggleTf != null)
            {
                _pwdToggleTf.text = _showPassword ? "隐藏" : "显示";
            }
        }

        private function onTogglePassword(e:MouseEvent):void
        {
            _showPassword = !_showPassword;
            _pwdTf.displayAsPassword = !_showPassword;
            updatePlaceholders();
        }

        private function onRememberClick(e:MouseEvent):void
        {
            _remember = !_remember;
            paintRemember();
            if (!_remember)
            {
                // 取消勾选时立刻清除已保存的账号与密码。
                _persistAccount("", "", false);
            }
        }

        private function onBtnOver(e:MouseEvent):void
        {
            if (_ready && !_busy)
            {
                _hover = true;
                paintButton();
            }
        }

        private function onBtnOut(e:MouseEvent):void
        {
            if (_hover)
            {
                _hover = false;
                paintButton();
            }
        }

        private function onBtnDown(e:MouseEvent):void
        {
            if (_ready && !_busy)
            {
                _hover = false;
                paintButton();
            }
        }

        private function onBtnUp(e:MouseEvent):void
        {
            if (_ready && !_busy)
            {
                _hover = true;
                paintButton();
            }
        }

        private function onLoginClick(e:MouseEvent):void
        {
            submit();
        }

        private function submit():void
        {
            if (_busy)
            {
                return;
            }
            if (!_ready)
            {
                setStatus("游戏内核还在加载，请稍候…", C_OK);
                return;
            }
            var account:String = _acctTf.text.replace(/^\s+|\s+$/g, "");
            var password:String = _pwdTf.text;
            if (!/^[0-9]{5,10}$/.test(account))
            {
                showError("请输入正确的米米号（5-10 位数字）");
                return;
            }
            if (password.length == 0)
            {
                showError("请输入密码");
                return;
            }
            if (onSubmit == null)
            {
                showError("登录组件尚未就绪，请稍候再试");
                return;
            }
            _persistAccount(account, password, _remember);
            setStatus("", C_OK);
            onSubmit(account, password, _remember);
        }

        // ------------------------------------------------------------------ //
        // 账号偏好：勾选“记住账号”时同时保存账号与密码到本机 SharedObject。
        // ------------------------------------------------------------------ //
        private function so():SharedObject
        {
            try
            {
                return SharedObject.getLocal(SO_NAME);
            }
            catch (e:Error)
            {
                return null;
            }
            return null;
        }

        private function loadAccountPreference():void
        {
            var store:SharedObject = so();
            if (store == null)
            {
                return;
            }
            try
            {
                var savedAccount:String = store.data["account"] == null ? "" : String(store.data["account"]);
                var savedPassword:String = store.data["password"] == null ? "" : String(store.data["password"]);
                _remember = store.data["remember"] == null ? true : Boolean(store.data["remember"]);
                _acctTf.text = savedAccount;
                _pwdTf.text = savedPassword;
                paintRemember();
                updatePlaceholders();
                AppLog.log("login preference loaded; remember=" + _remember +
                    " account=" + (savedAccount != "") + " password=" + (savedPassword != ""));
            }
            catch (e:Error)
            {
                AppLog.log("load account preference failed: " + e.message);
            }
        }

        // ------------------------------------------------------------------ //
        // 首次启动注意事项：按版本只提示一次，点击“我已知晓”后写入本机。
        // ------------------------------------------------------------------ //
        private function maybeShowNotice():void
        {
            if (_notice != null)
            {
                return;
            }
            var store:SharedObject = so();
            if (store != null)
            {
                try
                {
                    var accepted:String = store.data["noticeVersion"] == null ? "" : String(store.data["noticeVersion"]);
                    if (accepted == _version)
                    {
                        AppLog.log("notice already accepted; version=" + _version);
                        return;
                    }
                }
                catch (ge:Error)
                {
                }
            }
            _notice = new NoticeDialog(_version);
            _notice.onAccept = onNoticeAccept;
            addChild(_notice);
            _notice.layout(_stageW, _stageH);
            _notice.focusAccept();
            AppLog.log("notice shown; version=" + _version);
        }

        private function onNoticeAccept():void
        {
            var store:SharedObject = so();
            if (store != null)
            {
                try
                {
                    store.data["noticeVersion"] = _version;
                    store.flush();
                }
                catch (se:Error)
                {
                    AppLog.log("save notice preference failed: " + se.message);
                }
            }
            if (_notice != null)
            {
                if (_notice.parent != null)
                {
                    _notice.parent.removeChild(_notice);
                }
                _notice = null;
            }
            AppLog.log("notice accepted; version=" + _version);
        }

        private function _persistAccount(account:String, password:String, remember:Boolean):void
        {
            var store:SharedObject = so();
            if (store == null)
            {
                return;
            }
            try
            {
                store.data["account"] = remember ? account : "";
                store.data["password"] = remember ? password : "";
                store.data["remember"] = remember;
                store.flush();
                AppLog.log("login preference saved; remember=" + remember +
                    " account=" + (account != "") + " password=" + (password != ""));
            }
            catch (e:Error)
            {
                AppLog.log("save account preference failed: " + e.message);
            }
        }

        // ------------------------------------------------------------------ //
        // 绘制辅助
        // ------------------------------------------------------------------ //
        private function setEditable(editable:Boolean):void
        {
            _acctTf.mouseEnabled = editable;
            _acctTf.tabEnabled = editable;
            _pwdTf.mouseEnabled = editable;
            _pwdTf.tabEnabled = editable;
            _acctBox.mouseEnabled = editable;
            _pwdBox.mouseEnabled = editable;
            _pwdToggle.mouseEnabled = editable;
            _rememberHit.mouseEnabled = editable;
            _acctBox.alpha = editable ? 1 : 0.72;
            _pwdBox.alpha = editable ? 1 : 0.72;
            _rememberHit.alpha = editable ? 1 : 0.72;
        }

        private function setStatus(message:String, color:uint):void
        {
            if (_statusTf == null)
            {
                return;
            }
            _statusTf.text = message == null ? "" : message;
            _statusTf.textColor = color;
            var fmt:TextFormat = _statusTf.defaultTextFormat;
            fmt.color = color;
            _statusTf.defaultTextFormat = fmt;
            if (_statusTf.text.length > 0)
            {
                _statusTf.setTextFormat(fmt);
            }
        }

        private function chip(text:String, x:Number, y:Number, width:Number):void
        {
            var s:Sprite = new Sprite();
            s.x = x;
            s.y = y;
            s.mouseEnabled = false;
            _content.addChild(s);
            var g:Graphics = s.graphics;
            g.beginFill(0x0B2B45, 0.72);
            g.lineStyle(1, 0x1A456B, 0.9);
            g.drawRoundRect(0, 0, width, 32, 16);
            g.endFill();
            s.addChild(label(text, 13, 0x9DC9E8, false, width - 20, 20, 11, 7));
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

        private function drawBackground(stageW:Number, stageH:Number):void
        {
            var g:Graphics = _bg.graphics;
            g.clear();
            while (_bg.numChildren > 0)
            {
                _bg.removeChildAt(0);
            }
            var m:Matrix = new Matrix();
            m.createGradientBox(stageW, stageH, Math.PI / 2, 0, 0);
            g.beginGradientFill(GradientType.LINEAR, [0x050F1D, 0x081C31, 0x0A304A], [1, 1, 1], [0, 120, 255], m);
            g.drawRect(0, 0, stageW, stageH);
            g.endFill();

            // 柔和的青色光斑
            var glow:Shape = new Shape();
            var gm:Matrix = new Matrix();
            gm.createGradientBox(stageW * 0.6, stageH * 0.9, 0, stageW * 0.05, stageH * 0.05);
            glow.graphics.beginGradientFill(GradientType.RADIAL, [0x1A7EA8, 0x0A213A], [0.20, 0.0], [0, 255], gm);
            glow.graphics.drawRect(0, 0, stageW * 0.7, stageH);
            glow.graphics.endFill();
            _bg.addChild(glow);

            // 星点，使用固定种子的伪随机，保证每帧不闪烁。
            var seed:uint = 0xA5E3F17B;
            var stars:Shape = new Shape();
            var count:int = 76;
            for (var i:int = 0; i < count; i++)
            {
                seed = seed * 1664525 + 1013904223;
                var rx:Number = (seed >>> 8) / 16777215;
                seed = seed * 1664525 + 1013904223;
                var ry:Number = (seed >>> 8) / 16777215;
                seed = seed * 1664525 + 1013904223;
                var rs:Number = (seed >>> 8) / 16777215;
                var r:Number = 0.6 + rs * 1.4;
                var a:Number = 0.12 + rs * 0.35;
                stars.graphics.beginFill(i % 5 == 0 ? 0x8BE8FF : 0xFFFFFF, a);
                stars.graphics.drawCircle(rx * stageW, ry * stageH, r);
                stars.graphics.endFill();
            }
            _bg.addChild(stars);
        }
    }
}
