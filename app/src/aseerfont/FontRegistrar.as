package aseerfont
{
    import flash.display.Sprite;
    import flash.text.Font;
    import flash.utils.getDefinitionByName;

    /**
     * 轻量字体注册引导：把 App 主 SWF 已嵌入的 AseerCJK 注册到目标
     * ApplicationDomain 中。由 App 通过 Loader.loadBytes 载入目标域执行。
     */
    public class FontRegistrar extends Sprite
    {
        public var fontNames:String = "";

        public function FontRegistrar()
        {
            super();
            register();
        }

        public function register():void
        {
            fontNames = "";
            try
            {
                var fontClass:Class = getDefinitionByName("aseer.AseerFonts") as Class;
                if (fontClass != null)
                {
                    Font.registerFont(fontClass);
                }
                var fonts:Array = Font.enumerateFonts(false);
                for (var i:int = 0; i < fonts.length; i++)
                {
                    var f:Font = fonts[i] as Font;
                    if (f != null)
                    {
                        fontNames += f.fontName + "|";
                    }
                }
            }
            catch (e:Error)
            {
                fontNames = "error:" + e.message;
            }
        }
    }
}
