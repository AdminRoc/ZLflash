package com.robot.core.newloader
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Loader;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.UncaughtErrorEvent;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   import flash.utils.getDefinitionByName;
   
   public class MCLoader extends EventDispatcher
   {
      
      public static const STUB_MARKER:String = "mc-stub";
      
      protected var _loadingView:Object;
      
      protected var autoCloseLoading:Boolean;
      
      protected var _parentContainer:DisplayObjectContainer;
      
      protected var _url:String;
      
      protected var _loader:Loader;
      
      protected var _isCurrentApp:Boolean;
      
      protected var _loadingStyle:int;
      
      protected var _loadingTitle:String;
      
      private var _stream:URLLoader;
      
      private var _pendingURL:String;
      
      private var _uncaughtHooked:Boolean;
      
      public function MCLoader(param1:String = "", param2:DisplayObjectContainer = null, param3:int = -1, param4:String = "", param5:Boolean = true, param6:Boolean = false)
      {
         super();
         this._isCurrentApp = param6;
         this._url = param1;
         this._parentContainer = param2;
         this.autoCloseLoading = param5;
         this._loader = new Loader();
         this._attach();
         this._loadingStyle = param3;
         this._loadingTitle = param4;
         this._loadingView = this.makeLoadingView(param3,param2,param4);
         if(this._loadingView != null)
         {
            this._loadingView.addEventListener(this.closeLoadingEvent(),this.loadingCloseHandler);
         }
      }
      
      public function setIsShowClose(param1:Boolean) : void
      {
         if(this._loadingView != null && this._loadingView.hasOwnProperty("setIsShowCloseBtn"))
         {
            this._loadingView.setIsShowCloseBtn(param1);
         }
      }
      
      public function get sharedEvents() : Object
      {
         return this._loader.contentLoaderInfo.sharedEvents;
      }
      
      public function set loadingView(param1:Object) : void
      {
         if(this._loadingView != null)
         {
            this._loadingView.removeEventListener(this.closeLoadingEvent(),this.loadingCloseHandler);
            this._loadingView.destroy();
         }
         this._loadingView = param1;
         if(this._loadingView != null)
         {
            this._loadingView.addEventListener(this.closeLoadingEvent(),this.loadingCloseHandler);
         }
      }
      
      public function doLoad(param1:String = "") : void
      {
         var _loc2_:String = param1;
         if(_loc2_ == "")
         {
            _loc2_ = this._url;
         }
         if(_loc2_ == null || _loc2_ == "")
         {
            return;
         }
         if(_loc2_.indexOf("://") < 0 && _loc2_.indexOf("app:/") != 0 && _loc2_.indexOf("file:") != 0)
         {
            // 官方在浏览器里按页面基址解析相对资源路径；AIR 下改为固定的官方大陆服基址。
            _loc2_ = "https://seer.61.com/" + _loc2_;
         }
         this._pendingURL = _loc2_;
         this.lg("doLoad " + _loc2_);
         this._attach();
         this._detachStream();
         this._stream = new URLLoader();
         this._stream.dataFormat = "binary";
         this._stream.addEventListener("complete",this.onBytesComplete);
         this._stream.addEventListener("progress",this.progressHandler);
         this._stream.addEventListener("ioError",this.errorHandler);
         this._stream.addEventListener("securityError",this.securityErrorHandler);
         if(this._loadingView != null)
         {
            this._loadingView.show();
         }
         this._stream.load(new URLRequest(_loc2_));
      }
      
      private function onBytesComplete(param1:Event) : void
      {
         var _loc4_:ByteArray = null;
         var _loc3_:URLLoader = param1.target as URLLoader;
         try
         {
            if(_loc3_ != null)
            {
               _loc4_ = _loc3_.data as ByteArray;
            }
         }
         catch(e:Error)
         {
         }
         this._detachStream();
         if(_loc4_ == null || _loc4_.length == 0)
         {
            this.lg("!! empty bytes " + this._pendingURL);
            this.fireLoadEvent("error");
            return;
         }
         this.lg("bytes=" + _loc4_.length + " -> loadBytes");
         var _loc2_:ApplicationDomain = this._isCurrentApp ? ApplicationDomain.currentDomain : new ApplicationDomain(ApplicationDomain.currentDomain);
         var _loc5_:LoaderContext = new LoaderContext(false,_loc2_,null);
         _loc5_.allowCodeImport = true;
         try
         {
            this._loader.loadBytes(_loc4_,_loc5_);
         }
         catch(e:Error)
         {
            this.lg("!! loadBytes throw " + e);
            this.fireLoadEvent("error");
         }
      }
      
      private function _detachStream() : void
      {
         if(this._stream == null)
         {
            return;
         }
         var _loc1_:URLLoader = this._stream;
         this._stream = null;
         _loc1_.removeEventListener("complete",this.onBytesComplete);
         _loc1_.removeEventListener("progress",this.progressHandler);
         _loc1_.removeEventListener("ioError",this.errorHandler);
         _loc1_.removeEventListener("securityError",this.securityErrorHandler);
         try
         {
            _loc1_.close();
         }
         catch(e:Error)
         {
         }
      }
      
      private function securityErrorHandler(param1:SecurityErrorEvent) : void
      {
         this.lg("!! securityError " + param1.text + " @ " + this._pendingURL);
         this._detachStream();
         this.fireLoadEvent("error");
      }
      
      private function lg(param1:String) : void
      {
         return;
         var _loc2_:File = null;
         var _loc3_:FileStream = null;
         try
         {
            _loc2_ = File.applicationStorageDirectory.resolvePath("aseer_mc.log");
            _loc3_ = new FileStream();
            _loc3_.open(_loc2_,"append");
            _loc3_.writeUTFBytes(param1 + "\n");
            _loc3_.close();
         }
         catch(e:Error)
         {
         }
      }
      
      private function _attach() : void
      {
         this._loader.contentLoaderInfo.addEventListener("open",this.openHandler);
         this._loader.contentLoaderInfo.addEventListener("complete",this.initHandler);
         this._loader.contentLoaderInfo.addEventListener("ioError",this.errorHandler);
         this._loader.contentLoaderInfo.addEventListener("progress",this.progressHandler);
         if(this._uncaughtHooked)
         {
            return;
         }
         this._uncaughtHooked = true;
         try
         {
            this._loader.contentLoaderInfo.uncaughtErrorEvents.addEventListener("uncaughtError",this.onUncaught);
         }
         catch(e:Error)
         {
         }
      }
      
      private function _detach() : void
      {
         try
         {
            this._loader.contentLoaderInfo.removeEventListener("open",this.openHandler);
            this._loader.contentLoaderInfo.removeEventListener("complete",this.initHandler);
            this._loader.contentLoaderInfo.removeEventListener("ioError",this.errorHandler);
            this._loader.contentLoaderInfo.removeEventListener("progress",this.progressHandler);
         }
         catch(e:Error)
         {
         }
      }
      
      private function openHandler(param1:Event) : void
      {
         if(this._loadingView != null)
         {
            this._loadingView.show();
         }
      }
      
      protected function initHandler(param1:Event) : void
      {
         this._detach();
         this.lg("OK " + this._pendingURL);
         if(this.autoCloseLoading && this._loadingView != null)
         {
            this._loadingView.close();
         }
         this.fireLoadEvent("success");
      }
      
      protected function errorHandler(param1:IOErrorEvent) : void
      {
         this.lg("!! error " + param1.text + " @ " + this._pendingURL);
         this._detachStream();
         this._detach();
         this.fireLoadEvent("error");
      }
      
      private function onUncaught(param1:UncaughtErrorEvent) : void
      {
         var _loc2_:String = "";
         try
         {
            _loc2_ = param1.error.getStackTrace ? param1.error.getStackTrace() : "(no stack)";
         }
         catch(e:Error)
         {
         }
         this.lg("!! UNCAUGHT in " + this._pendingURL + " : " + param1.error + " | " + _loc2_);
      }
      
      private function progressHandler(param1:ProgressEvent) : void
      {
         if(this._loadingView == null)
         {
            return;
         }
         this._loadingView.changePercent(param1.bytesTotal,param1.bytesLoaded);
      }
      
      public function closeLoading() : void
      {
         if(this._loadingView != null)
         {
            this._loadingView.close();
         }
      }
      
      protected function loadingCloseHandler(param1:Event) : void
      {
         this.fireLoadEvent("close");
         this.clear();
      }
      
      public function clear() : void
      {
         this._detachStream();
         try
         {
            this._loader.close();
         }
         catch(e:Error)
         {
         }
         this._detach();
         if(this._loadingView != null)
         {
            this._loadingView.destroy();
            this._loadingView.removeEventListener(this.closeLoadingEvent(),this.loadingCloseHandler);
            this._loadingView = null;
         }
         this._parentContainer = null;
         this._loader = null;
      }
      
      public function getLoadingStyle() : Object
      {
         return this._loadingView;
      }
      
      public function get loader() : Loader
      {
         return this._loader;
      }
      
      public function set parentMC(param1:DisplayObjectContainer) : void
      {
         this._parentContainer = param1;
      }
      
      public function get parentMC() : DisplayObjectContainer
      {
         return this._parentContainer;
      }
      
      private function fireLoadEvent(param1:String) : void
      {
         var _loc2_:Class = null;
         try
         {
            _loc2_ = getDefinitionByName("com.robot.core.event.MCLoadEvent") as Class;
            dispatchEvent(new _loc2_(param1,this) as Event);
         }
         catch(e:Error)
         {
            dispatchEvent(new Event(param1));
         }
      }
      
      private function makeLoadingView(param1:int, param2:DisplayObjectContainer, param3:String) : Object
      {
         var _loc4_:Class = null;
         if(param2 == null)
         {
            return null;
         }
         try
         {
            _loc4_ = getDefinitionByName("com.robot.core.ui.loading.Loading") as Class;
            return _loc4_["getLoadingStyle"](param1,param2,param3);
         }
         catch(e:Error)
         {
            var _loc7_:* = null;
         }
         return _loc7_;
      }
      
      private function closeLoadingEvent() : String
      {
         var _loc1_:Class = null;
         try
         {
            _loc1_ = getDefinitionByName("com.robot.core.event.RobotEvent") as Class;
            return String(_loc1_["CLOSE_LOADING"]);
         }
         catch(e:Error)
         {
            var _loc4_:String = "closeLoading";
         }
         return _loc4_;
      }
   }
}
