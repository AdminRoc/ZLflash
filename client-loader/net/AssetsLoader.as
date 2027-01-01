package net
{
   import com.taomee.plugins.versionManager.TaomeeVersionManager;
   import flash.display.Loader;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   
   public class AssetsLoader extends EventDispatcher
   {
      
      private var _loader:Loader;
      
      public function AssetsLoader(param1:String)
      {
         super();
         this._loader = new Loader();
         this._loader.contentLoaderInfo.addEventListener(Event.OPEN,this.onOpen);
         this._loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onComplete);
         var _loc2_:String = TaomeeVersionManager.getInstance().getVerURLByNameSpace(param1);
         this._loader.load(new URLRequest(_loc2_));
      }
      
      private function onOpen(param1:Event) : void
      {
         dispatchEvent(new Event(Event.OPEN));
      }
      
      private function onComplete(param1:Event) : void
      {
         this._loader.contentLoaderInfo.removeEventListener(Event.OPEN,this.onOpen);
         this._loader.contentLoaderInfo.removeEventListener(Event.COMPLETE,this.onComplete);
         dispatchEvent(new Event(Event.COMPLETE));
      }
      
      public function getClassFromLoader(param1:String) : Class
      {
         var _loc2_:ApplicationDomain = this._loader.contentLoaderInfo.applicationDomain;
         if(_loc2_.hasDefinition(param1))
         {
            return _loc2_.getDefinition(param1) as Class;
         }
         return null;
      }
      
      public function get loader() : Loader
      {
         return this._loader;
      }
   }
}

