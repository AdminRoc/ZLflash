package aseer
{
    import flash.filesystem.File;
    import flash.filesystem.FileStream;

    /**
     * 轻量本地日志。只记录启动/登录状态等诊断信息，不记录密码、Hash、session 或 SID。
     */
    public class AppLog
    {
        private static var _file:File;
        private static var _ready:Boolean = false;
        private static var _lines:int = 0;

        public static function log(message:String):void
        {
            trace("[Aseer] " + message);
            try
            {
                if (!_ready)
                {
                    _ready = true;
                    _file = File.applicationStorageDirectory.resolvePath("aseer.log");
                    if (_file.exists && _file.size > 2 * 1024 * 1024)
                    {
                        var old:File = File.applicationStorageDirectory.resolvePath("aseer.old.log");
                        if (old.exists)
                        {
                            old.deleteFile();
                        }
                        _file.moveTo(old, true);
                        _file = File.applicationStorageDirectory.resolvePath("aseer.log");
                    }
                }
                if (_file == null)
                {
                    return;
                }
                if (_file.parent != null && !_file.parent.exists)
                {
                    _file.parent.createDirectory();
                }
                var stream:FileStream = new FileStream();
                stream.open(_file, "append");
                stream.writeUTFBytes(_stamp() + " " + message + "\n");
                stream.close();
                _lines++;
            }
            catch (e:*)
            {
                // 日志失败绝不影响游戏本身。
            }
        }

        private static function _stamp():String
        {
            var d:Date = new Date();
            return "[" + d.getFullYear() + "-" +
                _2(d.getMonth() + 1) + "-" + _2(d.getDate()) + " " +
                _2(d.getHours()) + ":" + _2(d.getMinutes()) + ":" + _2(d.getSeconds()) + "]";
        }

        private static function _2(n:int):String
        {
            return (n < 10 ? "0" : "") + n;
        }
    }
}
