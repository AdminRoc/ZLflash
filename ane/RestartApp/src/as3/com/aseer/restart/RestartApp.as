package com.aseer.restart
{
    import flash.external.ExtensionContext;

    /**
     * ActionScript bridge to the RestartApp Android native extension.
     * Linking this SWC into the application is required for AIR to create
     * the extension's security domain correctly.
     */
    public class RestartApp
    {
        private static var _context:ExtensionContext;

        public function RestartApp()
        {
        }

        public static function restart():Boolean
        {
            try
            {
                if (_context == null)
                {
                    _context = ExtensionContext.createExtensionContext("com.aseer.RestartApp", "");
                }
                if (_context == null)
                {
                    return false;
                }
                var result:* = _context.call("restart");
                return result == true;
            }
            catch (e:Error)
            {
                return false;
            }
            return false;
        }
    }
}
