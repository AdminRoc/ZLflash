package
{
   import flash.display.MovieClip;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   [SWF(width="500", height="375", backgroundColor="#ffffff", frameRate="24")]
   public dynamic class skill extends MovieClip
   {
      
      private var _t:Timer;
      
      public function skill()
      {
         super();
         stop();
         this["hit"] = 1;
         this["isEnd"] = 1;
         this._t = new Timer(30,0);
         this._t.addEventListener("timer",this.onTick);
         this._t.start();
      }
      
      private function onTick(param1:TimerEvent) : void
      {
         this["hit"] = 1;
         this["isEnd"] = 1;
      }
   }
}

