package ui
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class Alert
   {
      
      private static var _panelMc:Sprite;
      
      private static var _container:DisplayObjectContainer;
      
      public function Alert()
      {
         super();
      }
      
      public static function setup(param1:DisplayObjectContainer, param2:Class) : void
      {
         _container = param1;
         _panelMc = new param2() as Sprite;
      }
      
      public static function show(param1:String, param2:Function = null) : void
      {
         var msg:String = param1;
         var applyHandler:Function = param2;
         if(_panelMc.parent)
         {
            _panelMc.parent.removeChild(_panelMc);
         }
         _container.stage.addChild(_panelMc);
         _panelMc.x = (960 - _panelMc.width) / 2;
         _panelMc.y = (560 - _panelMc.height) / 2;
         _panelMc["txt"].htmlText = msg.toString();
         _panelMc["applyBtn"].addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            _panelMc["applyBtn"].removeEventListener(MouseEvent.CLICK,arguments.callee);
            if(_panelMc.parent)
            {
               _panelMc.parent.removeChild(_panelMc);
            }
            if(applyHandler != null)
            {
               applyHandler();
            }
         });
      }
   }
}

