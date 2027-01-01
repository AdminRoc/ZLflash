package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [SWF(width="500", height="375", backgroundColor="#ffffff", frameRate="24")]
   public dynamic class pet extends MovieClip
   {
      
      private var _sub:MovieClip;
      
      public function pet()
      {
         super();
         stop();
         this._sub = new MovieClip();
         this._sub.name = "sub";
         this._sub["hit"] = 1;
         addChild(this._sub);
         addEventListener("enterFrame",this.onSubFrame);
      }
      
      override public function gotoAndStop(param1:Object, param2:String = null) : void
      {
      }
      
      override public function gotoAndPlay(param1:Object, param2:String = null) : void
      {
      }
      
      private function onSubFrame(param1:Event) : void
      {
         if(this._sub != null)
         {
            this._sub["hit"] = 1;
         }
      }
   }
}

