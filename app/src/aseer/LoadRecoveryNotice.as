package aseer
{
    import flash.display.Sprite;
    import flash.display.Stage;
    import flash.events.MouseEvent;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.text.TextFormatAlign;

    /**
     * 游戏加载缓慢时的轻量恢复提示。
     *
     * 官方加载层直接挂在 Stage 上，会盖住 App 内的 Toast。
     * 本提示同样挂到 Stage 最上层，但在正常加载期间不会创建，
     * 只有超过等待阈值或官方 Client 报告加载错误时才显示。
     */
    public class LoadRecoveryNotice extends Sprite
    {
        private static const FONT:String = "AseerCJK";
        private static const W:Number = 640;
        private static const H:Number = 76;
        private static const C_BG:uint = 0x0B1B2C;
        private static const C_BORDER:uint = 0x3E7DA6;
        private static const C_TEXT:uint = 0xFFFFFF;
        private static const C_MUTED:uint = 0x9FC3DD;

        public var onRetry:Function;

        private var _status:TextField;
        private var _detail:TextField;

        public function LoadRecoveryNotice()
        {
            super();
            mouseEnabled = true;
            mouseChildren = true;
            build();
        }

        private function build():void
        {
            graphics.beginFill(C_BG, 0.94);
            graphics.lineStyle(1.5, C_BORDER, 0.9);
            graphics.drawRoundRect(0.5, 0.5, W - 1, H - 1, 14);
            graphics.endFill();

            _status = label("游戏加载时间较长，正在继续等待…", 14, C_TEXT, true, 485, 24, 18, 11);
            addChild(_status);
            _detail = label("当前阶段：正在加载游戏", 12, C_MUTED, false, 485, 22, 18, 39);
            addChild(_detail);

            var button:Sprite = new Sprite();
            button.x = W - 124;
            button.y = 19;
            button.mouseEnabled = true;
            button.buttonMode = true;
            button.graphics.beginFill(0x29B6E8, 1);
            button.graphics.lineStyle(1, 0x8EE3FF, 1);
            button.graphics.drawRoundRect(0.5, 0.5, 103, 37, 10);
            button.graphics.endFill();
            button.addEventListener(MouseEvent.CLICK, onRetryClick);
            addChild(button);

            var caption:TextField = label("重新进入", 13, C_TEXT, true, 103, 22, 0, 8);
            var fmt:TextFormat = caption.defaultTextFormat;
            fmt.align = TextFormatAlign.CENTER;
            caption.defaultTextFormat = fmt;
            caption.setTextFormat(fmt);
            caption.mouseEnabled = false;
            button.addChild(caption);
        }

        private function onRetryClick(e:MouseEvent):void
        {
            if (onRetry != null)
            {
                onRetry();
            }
        }

        public function show(stageRef:Stage, status:String, detail:String):void
        {
            if (_status != null)
            {
                _status.text = status;
            }
            if (_detail != null)
            {
                _detail.text = detail;
            }
            if (this.parent != stageRef)
            {
                stageRef.addChild(this);
            }
            this.x = Math.max(0, (stageRef.stageWidth - W) / 2);
            this.y = Math.max(4, (stageRef.stageHeight - 560) / 2 + 8);
            bringToFront();
        }

        public function update(status:String, detail:String):void
        {
            if (_status != null)
            {
                _status.text = status;
            }
            if (_detail != null)
            {
                _detail.text = detail;
            }
        }

        public function bringToFront():void
        {
            if (this.stage == null || this.parent != this.stage)
            {
                return;
            }
            try
            {
                var top:int = this.stage.numChildren - 1;
                if (top >= 0 && this.stage.getChildIndex(this) != top)
                {
                    this.stage.setChildIndex(this, top);
                }
            }
            catch (e:Error)
            {
            }
        }

        public function hide():void
        {
            if (this.parent != null)
            {
                this.parent.removeChild(this);
            }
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
