package ui
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.TimerEvent;
   import flash.geom.Rectangle;
   import flash.utils.Timer;
   
   public class Loading extends EventDispatcher
   {
      
      private var _mainUI:MovieClip;
      
      private var _timer:Timer;
      
      private var _lang:Array = [];
      
      private var _rect:Rectangle;
      
      private var _percentBar:Sprite;
      
      private var _barWidth:Number;
      
      public function Loading()
      {
         super();
      }
      
      public function setup(param1:Class) : void
      {
         this._mainUI = new param1() as MovieClip;
         this._percentBar = this._mainUI["loadingBar"];
         this._barWidth = this._percentBar.width;
         (this._percentBar as MovieClip).gotoAndStop(1);
      }
      
      public function getMainui() : MovieClip
      {
         return this._mainUI;
      }
      
      public function set parseLang(param1:XML) : void
      {
         var _loc2_:XML = null;
         for each(_loc2_ in param1.list)
         {
            this._lang.push(_loc2_.toString());
         }
      }
      
      public function startTip() : void
      {
      }
      
      public function stopTip() : void
      {
         this._timer.stop();
      }
      
      public function set percent(param1:Number) : void
      {
         this._mainUI["perNum"].text = param1 + "%";
         (this._percentBar as MovieClip).gotoAndStop(int(param1));
      }
      
      public function set title(param1:String) : void
      {
         this._mainUI["content_txt"].text = param1;
      }
      
      public function show(param1:DisplayObjectContainer) : void
      {
         param1.addChild(this._mainUI);
      }
      
      public function hide() : void
      {
         if(this._mainUI.parent)
         {
            this._mainUI.parent.removeChild(this._mainUI);
         }
      }
      
      public function destroy() : void
      {
         this.hide();
         this._percentBar = null;
         this._rect = null;
         this._timer = null;
         this._mainUI = null;
         this._lang = null;
      }
      
      private function onChangeTip(param1:TimerEvent) : void
      {
         var _loc2_:uint = Math.floor(Math.random() * this._lang.length);
         this._mainUI["tip_txt"].text = this._lang[_loc2_];
      }
   }
}

