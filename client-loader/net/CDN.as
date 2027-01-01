package net
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLVariables;
   
   public class CDN extends EventDispatcher
   {
      
      private var _ip:String = "";
      
      private var _loadSize:uint;
      
      private var _loadTime:int;
      
      public function CDN(param1:int, param2:uint)
      {
         super();
         this._loadTime = param1;
         this._loadSize = param2;
      }
      
      public function get ip() : String
      {
         return this._ip;
      }
      
      public function getAddress(param1:String, param2:Boolean = false) : void
      {
         var _loc3_:URLLoader = new URLLoader();
         _loc3_.addEventListener(Event.COMPLETE,this.onGetCdnComplete);
         _loc3_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onCdnError);
         _loc3_.addEventListener(IOErrorEvent.IO_ERROR,this.onCdnError);
         _loc3_.load(new URLRequest(param1));
      }
      
      private function onCdnError(param1:Event) : void
      {
         var _loc2_:URLLoader = param1.currentTarget as URLLoader;
         _loc2_.removeEventListener(Event.COMPLETE,this.onGetCdnComplete);
         _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onCdnError);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onCdnError);
      }
      
      private function onGetCdnComplete(param1:Event) : void
      {
         var _loc2_:URLLoader = param1.currentTarget as URLLoader;
         _loc2_.removeEventListener(Event.COMPLETE,this.onGetCdnComplete);
         _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onCdnError);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onCdnError);
         this._ip = String(_loc2_.data).split("\'")[1];
         var _loc3_:URLVariables = new URLVariables();
         _loc3_["ip"] = this._ip;
         _loc3_["size"] = this._loadSize;
         _loc3_["time"] = this._loadTime;
         _loc3_["game"] = "seer";
         dispatchEvent(new Event(Event.COMPLETE));
      }
   }
}

