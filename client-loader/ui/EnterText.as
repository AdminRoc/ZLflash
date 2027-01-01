package ui
{
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class EnterText extends TextField
   {
      
      public function EnterText()
      {
         super();
         selectable = false;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 14;
         _loc1_.font = "微软雅黑";
         defaultTextFormat = _loc1_;
      }
      
      public function setText(param1:String) : void
      {
         htmlText = param1;
         width = textWidth + 5;
         height = textHeight + 5;
         x = (960 - textWidth) / 2;
         y = (560 - textHeight) / 2;
      }
   }
}

