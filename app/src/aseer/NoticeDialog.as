package aseer
{
    import flash.display.GradientType;
    import flash.display.Graphics;
    import flash.display.Shape;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.filters.DropShadowFilter;
    import flash.geom.Matrix;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.text.TextFormatAlign;

    /**
     * 首次启动“注意事项”模态弹窗。
     * 只负责界面与交互，是否显示以及“我已知晓”的持久化由 LoginView 管理。
     */
    public class NoticeDialog extends Sprite
    {
        private static const FONT:String = "AseerCJK";
        private static const DW:Number = 700;
        private static const DH:Number = 396;

        public var onAccept:Function;

        private var _version:String;
        private var _backdrop:Sprite;
        private var _card:Sprite;
        private var _btn:Sprite;
        private var _btnLabel:TextField;
        private var _hover:Boolean = false;
        private var _stageW:Number = 960;
        private var _stageH:Number = 560;

        public function NoticeDialog(version:String)
        {
            super();
            _version = version;
            _backdrop = new Sprite();
            _backdrop.mouseEnabled = true;
            addChild(_backdrop);
            _card = new Sprite();
            _card.mouseEnabled = true;
            _card.mouseChildren = true;
            addChild(_card);
            build();
            layout(960, 560);
        }

        public function layout(stageW:Number, stageH:Number):void
        {
            if (stageW <= 0 || stageH <= 0)
            {
                return;
            }
            _stageW = stageW;
            _stageH = stageH;
            drawBackdrop(stageW, stageH);
            // 与登录界面共用 960×560 设计稿比例，手机上跟随内容一起放大。
            var fit:Number = Math.min(stageW / 960, stageH / 560);
            fit = Math.max(0.55, fit);
            _card.scaleX = fit;
            _card.scaleY = fit;
            _card.x = Math.round((stageW - DW * fit) / 2);
            _card.y = Math.round((stageH - DH * fit) / 2);
        }

        public function focusAccept():void
        {
            if (stage != null)
            {
                stage.focus = null;
            }
        }

        private function build():void
        {
            var m:Matrix = new Matrix();
            m.createGradientBox(DW, DH, 0, 0, 0);
            var g:Graphics = _card.graphics;
            g.beginGradientFill(GradientType.LINEAR, [0x12314C, 0x0A1D31], [1, 1], [0, 255], m);
            g.drawRoundRect(0, 0, DW, DH, 28);
            g.endFill();
            g.lineStyle(2, 0xF2BE4E, 0.88);
            g.drawRoundRect(1, 1, DW - 2, DH - 2, 27);
            // 顶部金色短条，呼应注意事项的警示色。
            g.lineStyle();
            g.beginFill(0xF6C957, 1);
            g.drawRoundRect(280, 0, 140, 4, 2);
            g.endFill();
            _card.filters = [new DropShadowFilter(28, 90, 0x000000, 0.55, 30, 30, 1, 2, false, false, false)];

            // 标题
            _card.addChild(label("注意事项", 30, 0xFFD45A, true, 620, 42, 40, 28, TextFormatAlign.CENTER));
            var line:Shape = new Shape();
            line.graphics.lineStyle(1, 0xF2BE4E, 0.34);
            line.graphics.moveTo(48, 82);
            line.graphics.lineTo(DW - 48, 82);
            line.graphics.lineStyle(1, 0x285C80, 0.55);
            line.graphics.moveTo(48, 83.5);
            line.graphics.lineTo(DW - 48, 83.5);
            _card.addChild(line);

            // 警告图标（自绘三角形，避免设备缺少 ⚠ 字形）
            var warn:Sprite = new Sprite();
            warn.x = 56;
            warn.y = 101;
            warn.mouseEnabled = false;
            var wg:Graphics = warn.graphics;
            wg.beginFill(0xF5B83A, 1);
            wg.lineStyle(2, 0xFFE39A, 1);
            wg.moveTo(23, 0);
            wg.lineTo(46, 40);
            wg.lineTo(0, 40);
            wg.lineTo(23, 0);
            wg.endFill();
            _card.addChild(warn);
            _card.addChild(label("!", 25, 0x3B2500, true, 46, 32, 56, 107, TextFormatAlign.CENTER));

            // 正文
            _card.addChild(label("本软件完全免费，如果是付费说明被骗了。", 21, 0xF7FBFF, true,
                                 522, 32, 120, 101));
            _card.addChild(label("想要获取后续更新进群QQ：594764539", 19, 0xFFD45A, true,
                                 540, 30, 120, 154));
            _card.addChild(label("bug反馈联系群主。", 18, 0xE1EEF9, false,
                                 540, 28, 120, 193));

            // 作者与版本
            _card.addChild(label("作者：纸折纸鸾  ·  ZLflash " + _version, 14, 0x8FB3CE, false,
                                 600, 22, 50, 252, TextFormatAlign.CENTER));
            _card.addChild(label("点击“我已知晓”后不再重复提示", 12, 0x6D91AF, false,
                                 600, 20, 50, 276, TextFormatAlign.CENTER));

            // 确认按钮
            _btn = new Sprite();
            _btn.x = (DW - 280) / 2;
            _btn.y = 318;
            _btn.mouseEnabled = true;
            _btn.buttonMode = true;
            _btn.addEventListener(MouseEvent.CLICK, onBtnClick);
            _btn.addEventListener(MouseEvent.MOUSE_OVER, onBtnOver);
            _btn.addEventListener(MouseEvent.MOUSE_OUT, onBtnOut);
            _card.addChild(_btn);
            _btnLabel = label("我已知晓", 20, 0x2B1C00, true, 280, 28, 0, 14, TextFormatAlign.CENTER);
            _btn.addChild(_btnLabel);
            paintButton();
        }

        private function paintButton():void
        {
            if (_btn == null)
            {
                return;
            }
            var g:Graphics = _btn.graphics;
            g.clear();
            var m:Matrix = new Matrix();
            m.createGradientBox(280, 56, 0, 0, 0);
            var c1:uint = _hover ? 0xFFE184 : 0xFFD45A;
            var c2:uint = _hover ? 0xFFBE3D : 0xF0A21F;
            g.beginGradientFill(GradientType.LINEAR, [c1, c2], [1, 1], [0, 255], m);
            g.drawRoundRect(0, 0, 280, 56, 16);
            g.endFill();
            g.lineStyle(1, 0xFFEDB5, _hover ? 0.95 : 0.6);
            g.drawRoundRect(0.5, 0.5, 279, 55, 16);
            _btn.filters = [new DropShadowFilter(10, 90, 0x000000, 0.45, 12, 12, 1, 2, false, false, false)];
        }

        private function onBtnOver(e:MouseEvent):void
        {
            _hover = true;
            paintButton();
        }

        private function onBtnOut(e:MouseEvent):void
        {
            _hover = false;
            paintButton();
        }

        private function onBtnClick(e:MouseEvent):void
        {
            if (onAccept != null)
            {
                onAccept();
            }
        }

        private function drawBackdrop(stageW:Number, stageH:Number):void
        {
            var g:Graphics = _backdrop.graphics;
            g.clear();
            var m:Matrix = new Matrix();
            m.createGradientBox(stageW, stageH, Math.PI / 2, 0, 0);
            g.beginGradientFill(GradientType.LINEAR, [0x01060C, 0x061522], [0.86, 0.86], [0, 255], m);
            g.drawRect(0, 0, stageW, stageH);
            g.endFill();
            // 卡片后方的暖色光晕，和登录界面的冷色背景区分。
            g.beginFill(0xF2A51F, 0.035);
            g.drawEllipse(stageW * 0.5 - 250, stageH * 0.5 - 240, 500, 480);
            g.endFill();
        }

        private function label(text:String, size:Number, color:uint, bold:Boolean,
                               width:Number, height:Number, x:Number, y:Number,
                               align:String = TextFormatAlign.LEFT):TextField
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
            fmt.align = align;
            tf.defaultTextFormat = fmt;
            tf.setTextFormat(fmt);
            return tf;
        }
    }
}
