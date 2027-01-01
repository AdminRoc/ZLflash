package
{
   import com.taomee.analytics.Analytics;
   import flash.display.Sprite;
   
   [SWF(width="500", height="375", backgroundColor="#ffffff", frameRate="24")]
   public class StubRoot extends Sprite
   {
      
      public function StubRoot()
      {
         super();
         Analytics.STUB_MARKER = "stub-analytics";
      }
   }
}

