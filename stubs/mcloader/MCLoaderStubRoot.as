package
{
   import com.robot.core.newloader.MCLoader;
   import flash.display.Sprite;
   
   [SWF(width="500", height="375", backgroundColor="#ffffff", frameRate="24")]
   public class MCLoaderStubRoot extends Sprite
   {
      
      public static var KEEP:Class = MCLoader;
      
      public function MCLoaderStubRoot()
      {
         super();
      }
   }
}

