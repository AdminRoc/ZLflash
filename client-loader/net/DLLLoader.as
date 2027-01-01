package net
{
   import com.taomee.plugins.versionManager.TaomeeVersionManager;
   import flash.display.Loader;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.TextEvent;
   import flash.events.UncaughtErrorEvent;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.net.URLRequest;
   import flash.net.URLStream;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   import flash.utils.setTimeout;
   
   public class DLLLoader extends EventDispatcher
   {
      
      private var _dllList:Array;
      
      private var _stream:URLStream;
      
      private var _loader:Loader;
      
      private var _isRelease:Boolean = false;
      
      public var isOne:Boolean = true;
      
      public var userId:uint;
      
      private var _info:DLLInfo;

      public var trace:Function;
      public var onDllSuccess:Function;
      private var _uncaughtHooked:Boolean = false;
      
      public function DLLLoader()
      {
         super();
         this._stream = new URLStream();
         this._stream.addEventListener(Event.OPEN,this.onOpen);
         this._stream.addEventListener(Event.COMPLETE,this.onComplete);
         this._stream.addEventListener(ProgressEvent.PROGRESS,this.onProgressHandler);
         this._stream.addEventListener(IOErrorEvent.IO_ERROR,this.ioErrorHandler);
         this._loader = new Loader();
         this._loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onLoaderOver);
         this._loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.ioErrorHandler);
      }
      
      public function doLoad(param1:XML, param2:Boolean = false) : void
      {
         var _loc4_:XML = null;
         var _loc5_:DLLInfo = null;
         this._dllList = [];
         this._isRelease = param2;
         var _loc3_:XMLList = param1.elements();
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = new DLLInfo();
            _loc5_.name = _loc4_.@name;
            _loc5_.path = _loc4_.@path;
            this._dllList.push(_loc5_);
         }
         this.beginLoad();
      }
      
      private function dllLog(param1:String) : void
      {
         if(this.trace != null)
         {
            try
            {
               this.trace(param1);
            }
            catch(traceErr:Error)
            {
            }
         }
      }

      public function retryCurrent() : void
      {
         try
         {
            if(this._stream != null)
            {
               this._stream.close();
            }
         }
         catch(streamErr:Error)
         {
         }
         try
         {
            if(this._loader != null)
            {
               this._loader.unload();
            }
         }
         catch(loaderErr:Error)
         {
         }
         this.beginLoad();
      }
      
      public function beginLoad() : void
      {
         if(this._dllList.length > 0)
         {
            this._info = this._dllList[0];
            if(this._info.path != "dll/RobotCoreDLL.swf")
            {
               if(this._info.path == "dll/RobotAppDLL.swf")
               {
               }
            }
            this._stream.load(new URLRequest(TaomeeVersionManager.getInstance().getVerURLByNameSpace(this._info.path)));
         }
         else
         {
            this._stream.removeEventListener(Event.OPEN,this.onOpen);
            this._stream.removeEventListener(Event.COMPLETE,this.onComplete);
            this._stream.removeEventListener(ProgressEvent.PROGRESS,this.onProgressHandler);
            this._loader.contentLoaderInfo.removeEventListener(Event.COMPLETE,this.onLoaderOver);
            this._loader.unload();
            this._loader = null;
            this._stream = null;
            dispatchEvent(new Event(Event.COMPLETE));
         }
      }
      
      private function onOpen(param1:Event) : void
      {
         var _loc2_:DLLInfo = this._dllList[0];
         this.dllLog("open " + _loc2_.path);
         dispatchEvent(new TextEvent(Event.OPEN,false,false,"加载" + _loc2_.name));
      }
      
      private function onProgressHandler(param1:ProgressEvent) : void
      {
         dispatchEvent(param1);
      }
      
      private function onComplete(param1:Event) : void
      {
         var _loc3_:ByteArray;
         var inner:ByteArray;
         var fws:ByteArray;
         var _loc4_:LoaderContext;
         var self:DLLLoader;
         var bytes:ByteArray;
         var context:LoaderContext;
         var _loc2_:DLLInfo = this._dllList[0];
         this.dllLog("complete-begin " + _loc2_.path);
         try
         {
         _loc3_ = new ByteArray();
         if(this._isRelease)
         {
            this._stream.readBytes(new ByteArray(),0,7);
         }
         this._stream.readBytes(_loc3_);
         if(this._isRelease)
         {
            _loc3_.uncompress();
         }
         this._stream.close();
         if(_loc3_.length > 8 && _loc3_[0] == 67)
         {
            try
            {
               inner = new ByteArray();
               _loc3_.position = 8;
               _loc3_.readBytes(inner);
               inner.position = 0;
               inner.uncompress();
               fws = new ByteArray();
               fws.endian = "littleEndian";
               fws.writeByte(70);
               fws.writeByte(87);
               fws.writeByte(83);
               fws.writeByte(_loc3_[3]);
               fws.writeUnsignedInt(inner.length + 8);
               fws.writeBytes(inner);
               _loc3_ = fws;
            }
            catch(ce:Error)
            {
            }
         }
         try
         {
            this.patchRunContextCheck(_loc3_);
         }
         catch(pcErr:Error)
         {
            this.dllLog("patchRunContextCheck failed " + pcErr);
         }
         try
         {
            _loc3_ = this.patchModuleBlacklist(_loc3_);
         }
         catch(pmErr:Error)
         {
            this.dllLog("patchModuleBlacklist failed " + pmErr);
         }
         _loc3_ = this.stripDocumentClass(_loc3_);
         _loc3_.position = 0;
         this.dllLog("prepared " + _loc2_.path + " sig=" + _loc3_[0] + _loc3_[1] + _loc3_[2] + " len=" + _loc3_.length);
         _loc4_ = new LoaderContext(false,ApplicationDomain.currentDomain);
         _loc4_.allowCodeImport = true;
         self = this;
         bytes = _loc3_;
         context = _loc4_;
         setTimeout(function():void
         {
            var errText:String = "";
            try
            {
               self.dllLog("callback-begin " + (self._info != null ? self._info.path : "?") + " len=" + bytes.length);
               if(!self._uncaughtHooked)
               {
                  self._uncaughtHooked = true;
                  self._loader.contentLoaderInfo.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR,function(param1:UncaughtErrorEvent):void
                  {
                     var detail:String = "" + param1.error;
                     self.dllLog("loader-uncaught " + detail);
                     self.dispatchEvent(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,"runtime: " + detail));
                  });
               }
               self._loader.loadBytes(bytes,context);
               self.dllLog("loadBytes-returned " + (self._info != null ? self._info.path : "?"));
            }
            catch(le:Error)
            {
               errText = "loadBytes error: " + le.message;
               self.dllLog(errText);
               self.dispatchEvent(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,errText));
            }
         },50);
         }
         catch(outerErr:Error)
         {
            this.dllLog("complete outer error: " + String(outerErr));
            this.dispatchEvent(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,"prepare: " + outerErr.message));
         }
      }
      
      private function patchRunContextCheck(param1:ByteArray) : void
      {
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         if(param1.length < 64 || param1[0] != 70)
         {
            return;
         }
         var _loc4_:uint = param1.position;
         param1.endian = "littleEndian";
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeUTFBytes("因为一些神秘的原因建议去浏览器里面打开赛尔号!");
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc3_:Array = this.findAbcRanges(param1);
         var _loc7_:int = 0;
         while(_loc7_ < _loc3_.length)
         {
            _loc8_ = _loc3_[_loc7_];
            _loc9_ = this.findStringIndex(param1,_loc8_[0],_loc8_[1],_loc2_);
            _loc6_++;
            if(_loc9_ > 0)
            {
               _loc5_ += this.forceSkipIfBlock(param1,_loc8_[0],_loc8_[1],_loc9_);
            }
            _loc7_++;
         }
         param1.position = _loc4_;
         if(_loc5_ > 0)
         {
            this.dllLog("patchRunContextCheck: checkRunContex neutralised, guard(s)=" + _loc5_ + " abc=" + _loc3_.length);
         }
         else
         {
            this.dllLog("patchRunContextCheck: guard NOT found (skip) scanned=" + _loc6_);
         }
      }
      
      private function patchModuleBlacklist(param1:ByteArray) : ByteArray
      {
         var _loc17_:Array = null;
         var _loc11_:Array = null;
         var _loc5_:int = 0;
         var _loc4_:Array = null;
         var _loc10_:ByteArray = null;
         var _loc19_:int = 0;
         var _loc12_:int = 0;
         var _loc8_:int = 0;
         var _loc13_:int = 0;
         var _loc6_:int = 0;
         var _loc16_:* = 0;
         var _loc3_:* = 0;
         var _loc2_:* = 0;
         var _loc18_:* = 0;
         if(param1.length < 64 || param1[0] != 70)
         {
            return param1;
         }
         var _loc15_:ByteArray = new ByteArray();
         _loc15_.writeUTFBytes("VipTipPushPanel");
         var _loc14_:ByteArray = new ByteArray();
         _loc14_.writeUTFBytes("Backflow2023PopViewPanel");
         var _loc9_:Array = this.findAbcTags(param1);
         var _loc7_:int = 0;
         while(_loc7_ < _loc9_.length)
         {
            _loc17_ = _loc9_[_loc7_];
            _loc11_ = this.findStringEntry(param1,_loc17_[2],_loc17_[3],_loc15_);
            if(_loc11_ != null)
            {
               _loc5_ = _loc14_.length - _loc15_.length;
               _loc4_ = this.findGetLocalPattern(param1,_loc17_[2],_loc17_[3],_loc11_[2]);
               _loc10_ = new ByteArray();
               _loc10_.endian = "littleEndian";
               _loc10_.writeBytes(param1,0,_loc11_[0]);
               this.writeU30(_loc10_,_loc14_.length);
               _loc10_.writeBytes(_loc14_,0,_loc14_.length);
               _loc19_ = _loc11_[1] + _loc15_.length;
               if(_loc4_ != null)
               {
                  _loc12_ = int(_loc4_[0]);
                  _loc8_ = int(_loc4_[1]);
                  param1.position = 0;
                  _loc10_.writeBytes(param1,_loc19_,_loc12_ - _loc19_);
                  _loc10_.writeByte(209);
                  _loc13_ = 1;
                  while(_loc13_ < _loc8_)
                  {
                     _loc10_.writeByte(2);
                     _loc13_++;
                  }
                  param1.position = 0;
                  _loc10_.writeBytes(param1,_loc12_ + _loc8_,param1.length - (_loc12_ + _loc8_));
               }
               else
               {
                  param1.position = 0;
                  _loc10_.writeBytes(param1,_loc19_,param1.length - _loc19_);
               }
               _loc6_ = int(_loc17_[0]);
               _loc10_.position = _loc6_;
               _loc16_ = _loc10_.readUnsignedShort();
               _loc3_ = uint(_loc16_ >> 6);
               _loc2_ = uint(_loc16_ & 0x3F);
               if(_loc2_ == 63)
               {
                  _loc18_ = _loc10_.readUnsignedInt();
                  _loc10_.position = _loc6_ + 2;
                  _loc10_.writeUnsignedInt(_loc18_ + _loc5_);
               }
               else
               {
                  _loc10_.position = _loc6_;
                  _loc10_.writeShort(_loc3_ << 6 | _loc2_ + _loc5_);
               }
               _loc10_.position = 4;
               _loc10_.writeUnsignedInt(_loc10_.length);
               _loc10_.position = 0;
               this.dllLog("patchModuleBlacklist: " + _loc15_ + " -> " + _loc14_ + " delta=" + _loc5_ + " getlocal=" + _loc4_ + " len=" + param1.length + " -> " + _loc10_.length);
               return _loc10_;
            }
            _loc7_++;
         }
         this.dllLog("patchModuleBlacklist: VipTipPushPanel not found (skip) abc=" + _loc9_.length);
         param1.position = 0;
         return param1;
      }
      
      private function findGetLocalPattern(param1:ByteArray, param2:int, param3:int, param4:int) : Array
      {
         var _loc14_:Boolean = false;
         var _loc7_:int = 0;
         var _loc13_:String = null;
         var _loc11_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc6_:int = 0;
         var _loc5_:ByteArray = new ByteArray();
         this.writeU30(_loc5_,param4);
         var _loc10_:int = 1 + _loc5_.length;
         var _loc12_:int = param2;
         while(_loc12_ < param3 - _loc10_)
         {
            if(param1[_loc12_] != 44)
            {
               _loc12_++;
            }
            else
            {
               _loc14_ = true;
               _loc7_ = 0;
               while(_loc7_ < _loc5_.length)
               {
                  if(param1[_loc12_ + 1 + _loc7_] != _loc5_[_loc7_])
                  {
                     _loc14_ = false;
                     break;
                  }
                  _loc7_++;
               }
               if(_loc14_)
               {
                  _loc13_ = "";
                  _loc8_ = _loc11_ = int(_loc12_ - 8 < param2 ? param2 : _loc12_ - 8);
                  while(_loc8_ < _loc12_ + _loc10_)
                  {
                     _loc13_ += param1[_loc8_].toString(16) + " ";
                     _loc8_++;
                  }
                  _loc9_ = 1;
                  while(_loc9_ <= 4)
                  {
                     _loc6_ = _loc12_ - _loc9_;
                     if(_loc6_ >= param2 && param1[_loc6_] == 98 && this.u30Length(param1,_loc6_ + 1) == _loc9_ - 1)
                     {
                        this.dllLog("findGetLocalPattern: getlocal slot" + param1[_loc6_ + 1] + " hex=" + _loc13_);
                        return [_loc6_,_loc9_];
                     }
                     _loc9_++;
                  }
                  this.dllLog("findGetLocalPattern: pushstring only, no getlocal before | hex=" + _loc13_);
               }
               _loc12_++;
            }
         }
         return null;
      }
      
      private function findAbcTags(param1:ByteArray) : Array
      {
         var _loc9_:* = 0;
         var _loc3_:* = 0;
         var _loc8_:* = 0;
         var _loc5_:* = 0;
         var _loc6_:* = 0;
         var _loc10_:* = 0;
         var _loc7_:* = 0;
         var _loc4_:* = 0;
         var _loc11_:Array = [];
         var _loc2_:uint = param1.position;
         try
         {
            param1.position = 8;
            _loc9_ = uint(param1.readUnsignedByte() >> 3);
            param1.position = 8 + (5 + 4 * _loc9_ + 7 >> 3) + 4;
            while(param1.bytesAvailable > 2)
            {
               _loc3_ = param1.position;
               _loc8_ = param1.readUnsignedShort();
               _loc5_ = uint(_loc8_ >> 6);
               _loc6_ = uint(_loc8_ & 0x3F);
               _loc10_ = 2;
               if(_loc6_ == 63)
               {
                  _loc6_ = param1.readUnsignedInt();
                  _loc10_ = 6;
               }
               _loc7_ = uint(_loc3_ + _loc10_);
               if(_loc5_ == 0)
               {
                  break;
               }
               if(_loc5_ == 82 || _loc5_ == 72)
               {
                  _loc4_ = uint(_loc7_ + 4);
                  while(_loc4_ < _loc7_ + _loc6_ && param1[_loc4_] != 0)
                  {
                     _loc4_++;
                  }
                  _loc11_.push([_loc3_,_loc10_,_loc4_ + 1,_loc7_ + _loc6_]);
               }
               param1.position = _loc7_ + _loc6_;
            }
         }
         catch(e:Error)
         {
            this.dllLog("findAbcTags failed: " + e);
         }
         param1.position = _loc2_;
         return _loc11_;
      }
      
      private function findStringEntry(param1:ByteArray, param2:int, param3:int, param4:ByteArray) : Array
      {
         var _loc5_:int = 0;
         var _loc14_:int = 0;
         var _loc10_:int = 0;
         var _loc8_:int = 0;
         var _loc11_:int = 0;
         var _loc13_:int = 0;
         var _loc7_:* = 0;
         var _loc12_:Boolean = false;
         var _loc9_:int = 0;
         var _loc6_:int = int(param4.length);
         try
         {
            param1.position = param2;
            _loc5_ = int(param1.readUnsignedShort());
            if(_loc5_ < 10 || _loc5_ > 96)
            {
               return null;
            }
            param1.position = param2 + 4;
            this.skipU30Pool(param1);
            this.skipU30Pool(param1);
            _loc14_ = this.readU30(param1);
            param1.position += (_loc14_ - 1) * 8;
            _loc10_ = this.readU30(param1);
            _loc8_ = 1;
            while(_loc8_ < _loc10_)
            {
               _loc11_ = int(param1.position);
               _loc13_ = this.readU30(param1);
               _loc7_ = param1.position;
               if(_loc13_ == _loc6_)
               {
                  _loc12_ = true;
                  _loc9_ = 0;
                  while(_loc9_ < _loc6_)
                  {
                     if(param1[_loc7_ + _loc9_] != param4[_loc9_])
                     {
                        _loc12_ = false;
                        break;
                     }
                     _loc9_++;
                  }
                  if(_loc12_)
                  {
                     return [_loc11_,_loc7_,_loc8_];
                  }
               }
               param1.position = _loc7_ + _loc13_;
               _loc8_++;
            }
         }
         catch(e:Error)
         {
         }
         return null;
      }
      
      private function findAbcRanges(param1:ByteArray) : Array
      {
         var _loc8_:* = 0;
         var _loc7_:* = 0;
         var _loc4_:* = 0;
         var _loc5_:* = 0;
         var _loc6_:* = 0;
         var _loc3_:* = 0;
         var _loc9_:Array = [];
         var _loc2_:uint = param1.position;
         try
         {
            param1.position = 8;
            _loc8_ = uint(param1.readUnsignedByte() >> 3);
            param1.position = 8 + (5 + 4 * _loc8_ + 7 >> 3) + 4;
            while(param1.bytesAvailable > 2)
            {
               _loc7_ = param1.readUnsignedShort();
               _loc4_ = uint(_loc7_ >> 6);
               _loc5_ = uint(_loc7_ & 0x3F);
               if(_loc5_ == 63)
               {
                  _loc5_ = param1.readUnsignedInt();
               }
               _loc6_ = param1.position;
               if(_loc4_ == 0)
               {
                  break;
               }
               if(_loc4_ == 82 || _loc4_ == 72)
               {
                  _loc3_ = uint(_loc6_ + 4);
                  while(_loc3_ < _loc6_ + _loc5_ && param1[_loc3_] != 0)
                  {
                     _loc3_++;
                  }
                  _loc9_.push([_loc3_ + 1,_loc6_ + _loc5_]);
               }
               param1.position = _loc6_ + _loc5_;
            }
         }
         catch(e:Error)
         {
            this.dllLog("findAbcRanges failed: " + e);
         }
         param1.position = _loc2_;
         return _loc9_;
      }
      
      private function findStringIndex(param1:ByteArray, param2:int, param3:int, param4:ByteArray) : int
      {
         var _loc5_:int = 0;
         var _loc13_:int = 0;
         var _loc10_:int = 0;
         var _loc8_:int = 0;
         var _loc12_:int = 0;
         var _loc7_:* = 0;
         var _loc11_:Boolean = false;
         var _loc9_:int = 0;
         var _loc6_:int = int(param4.length);
         try
         {
            param1.position = param2;
            _loc5_ = int(param1.readUnsignedShort());
            if(_loc5_ < 10 || _loc5_ > 96)
            {
               return -1;
            }
            param1.position = param2 + 4;
            this.skipU30Pool(param1);
            this.skipU30Pool(param1);
            _loc13_ = this.readU30(param1);
            param1.position += (_loc13_ - 1) * 8;
            _loc10_ = this.readU30(param1);
            _loc8_ = 1;
            while(_loc8_ < _loc10_)
            {
               _loc12_ = this.readU30(param1);
               _loc7_ = param1.position;
               if(_loc12_ == _loc6_)
               {
                  _loc11_ = true;
                  _loc9_ = 0;
                  while(_loc9_ < _loc6_)
                  {
                     if(param1[_loc7_ + _loc9_] != param4[_loc9_])
                     {
                        _loc11_ = false;
                        break;
                     }
                     _loc9_++;
                  }
                  if(_loc11_)
                  {
                     return _loc8_;
                  }
               }
               param1.position = _loc7_ + _loc12_;
               _loc8_++;
            }
         }
         catch(e:Error)
         {
         }
         return -1;
      }
      
      private function forceSkipIfBlock(param1:ByteArray, param2:int, param3:int, param4:int) : int
      {
         var _loc12_:Boolean = false;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc7_:int = 0;
         var _loc5_:ByteArray = new ByteArray();
         _loc5_.writeByte(44);
         this.writeU30(_loc5_,param4);
         var _loc9_:int = int(_loc5_.length);
         var _loc8_:int = 0;
         var _loc6_:int = param2;
         while(_loc6_ < param3 - _loc9_)
         {
            _loc12_ = true;
            _loc10_ = 0;
            while(_loc10_ < _loc9_)
            {
               if(param1[_loc6_ + _loc10_] != _loc5_[_loc10_])
               {
                  _loc12_ = false;
                  break;
               }
               _loc10_++;
            }
            if(!_loc12_)
            {
               _loc6_++;
            }
            else
            {
               _loc11_ = 2;
               while(_loc11_ <= 5)
               {
                  _loc7_ = _loc6_ - _loc11_;
                  if(_loc7_ - 4 >= param2 && param1[_loc7_] == 96 && this.u30Length(param1,_loc7_ + 1) == _loc11_ - 1 && param1[_loc7_ - 4] == 17)
                  {
                     param1[_loc7_ - 4] = 18;
                     _loc8_++;
                     break;
                  }
                  _loc11_++;
               }
               _loc6_ += _loc9_;
            }
         }
         return _loc8_;
      }
      
      private function u30Length(param1:ByteArray, param2:int) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < 5)
         {
            if((param1[param2 + _loc3_] & 0x80) == 0)
            {
               return _loc3_ + 1;
            }
            _loc3_++;
         }
         return 0;
      }
      
      private function skipU30Pool(param1:ByteArray) : void
      {
         var _loc2_:int = this.readU30(param1);
         var _loc3_:int = 1;
         while(_loc3_ < _loc2_)
         {
            this.readU30(param1);
            _loc3_++;
         }
      }
      
      private function readU30(param1:ByteArray) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc2_:int = 0;
         do
         {
            _loc2_ = int(param1.readUnsignedByte());
            _loc3_ |= (_loc2_ & 0x7F) << _loc4_;
            _loc4_ += 7;
         }
         while((_loc2_ & 0x80) != 0 && _loc4_ < 35);
         return _loc3_;
      }
      
      private function writeU30(param1:ByteArray, param2:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = param2;
         while(true)
         {
            _loc3_ = _loc4_ & 0x7F;
            _loc4_ >>>= 7;
            if(_loc4_ <= 0)
            {
               break;
            }
            param1.writeByte(_loc3_ | 0x80);
         }
         param1.writeByte(_loc3_);
      }
      
      private function stripDocumentClass(param1:ByteArray) : ByteArray
      {
         var nbits:uint;
         var rectLen:int;
         var pos:int;
         var codeAndLen:uint;
         var b:int;
         var kept:int;
         var afterTagPos:int;
         var out:ByteArray = null;
         var body:ByteArray = null;
         var docClassCount:int = 0;
         var fileLen:int = 0;
         var headerLen:int = 0;
         var tagPos:int = 0;
         var entryCount:int = 0;
         var entryId:int = 0;
         var entryPos:int = 0;
         var nameBytes:ByteArray = null;
         var entryNameLen:int = 0;
         var nameLen:int = 0;
         var tagCode:int = 0;
         var tagLen:int = 0;
         var tagHeaderLen:int = 0;
         var newTagLen:int = 0;
         var entries:Array = null;
         var i:int = 0;
         try
         {
            if(param1 == null || param1.length < 16)
            {
               return param1;
            }
            param1.endian = "littleEndian";
            nbits = uint(uint(param1[8]) >> 3);
            rectLen = int((5 + 4 * nbits + 7) / 8);
            pos = 8 + rectLen + 4;
            while(pos + 2 <= param1.length)
            {
               param1.position = pos;
               codeAndLen = param1.readUnsignedShort();
               tagCode = int(uint(codeAndLen >> 6));
               tagLen = int(uint(codeAndLen & 0x3F));
               tagHeaderLen = 2;
               if(tagLen == 63)
               {
                  tagLen = int(param1.readUnsignedInt());
                  tagHeaderLen = 6;
               }
               if(tagCode == 76)
               {
                  param1.position = pos + tagHeaderLen;
                  entryCount = int(param1.readUnsignedShort());
                  entries = [];
                  i = 0;
                  while(i < entryCount)
                  {
                     entryId = int(param1.readUnsignedShort());
                     entryPos = int(param1.position);
                     b = int(param1.readUnsignedByte());
                     while(b != 0)
                     {
                        b = int(param1.readUnsignedByte());
                     }
                     entryNameLen = param1.position - entryPos;
                     entries.push({
                        "id":entryId,
                        "pos":entryPos,
                        "len":entryNameLen
                     });
                     if(entryId == 0)
                     {
                        docClassCount++;
                     }
                     i++;
                  }
                  kept = 0;
                  i = 0;
                  while(i < entries.length)
                  {
                     if(entries[i].id != 0)
                     {
                        kept++;
                     }
                     i++;
                  }
                  if(docClassCount == 0)
                  {
                     param1.position = 0;
                     return param1;
                  }
                  body = new ByteArray();
                  body.endian = "littleEndian";
                  body.writeShort(kept);
                  i = 0;
                  while(i < entries.length)
                  {
                     if(entries[i].id != 0)
                     {
                        body.writeShort(entries[i].id);
                        body.writeBytes(param1,entries[i].pos,entries[i].len);
                     }
                     i++;
                  }
                  afterTagPos = pos + tagHeaderLen + tagLen;
                  out = new ByteArray();
                  out.endian = "littleEndian";
                  param1.position = 0;
                  out.writeBytes(param1,0,pos);
                  newTagLen = body.length;
                  if(newTagLen >= 63)
                  {
                     out.writeShort(4927);
                     out.writeUnsignedInt(newTagLen);
                  }
                  else
                  {
                     out.writeShort(0x1300 | newTagLen);
                  }
                  body.position = 0;
                  out.writeBytes(body,0,body.length);
                  param1.position = afterTagPos;
                  out.writeBytes(param1,afterTagPos,param1.length - afterTagPos);
                  out.position = 4;
                  out.writeUnsignedInt(out.length);
                  out.position = 0;
                  return out;
               }
               if(tagCode == 0)
               {
                  break;
               }
               pos += tagHeaderLen + tagLen;
            }
         }
         catch(e:*)
         {
         }
         param1.position = 0;
         return param1;
      }
      
      private function onLoaderOver(param1:Event) : void
      {
         this.dllLog("loader-complete " + (this._info != null ? this._info.path : "?"));
         if(this.onDllSuccess != null && this._info != null)
         {
            try
            {
               this.onDllSuccess(this._info.path);
            }
            catch(successErr:Error)
            {
               this.dllLog("success callback error " + String(successErr));
            }
         }
         if(this._info.path != "dll/RobotCoreDLL.swf")
         {
            if(this._info.path == "dll/RobotAppDLL.swf")
            {
            }
         }
         this._dllList.shift();
         if(this.isOne)
         {
            dispatchEvent(new Event(Event.COMPLETE));
            this.isOne = false;
            return;
         }
         this.beginLoad();
      }
      
      private function ioErrorHandler(param1:IOErrorEvent) : void
      {
         var detail:String = param1 != null && param1.text != null ? param1.text : "io error";
         this.dllLog("ioerror " + detail);
         if(this._info.path != "dll/RobotCoreDLL.swf")
         {
            if(this._info.path == "dll/RobotAppDLL.swf")
            {
            }
         }
         dispatchEvent(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,detail));
      }
   }
}

class DLLInfo
{
   
   public var name:String;
   
   public var path:String;
   
   public function DLLInfo()
   {
      super();
   }
}
