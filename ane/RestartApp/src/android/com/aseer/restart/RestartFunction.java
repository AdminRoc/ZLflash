package com.aseer.restart;

import android.app.Activity;
import android.content.Intent;
import android.util.Log;

import com.adobe.fre.FREContext;
import com.adobe.fre.FREFunction;
import com.adobe.fre.FREObject;

public class RestartFunction implements FREFunction
{
    @Override
    public FREObject call(FREContext context, FREObject[] args)
    {
        boolean requested = false;
        try
        {
            Activity activity = context.getActivity();
            if (activity != null)
            {
                Intent launch = activity.getPackageManager().getLaunchIntentForPackage(activity.getPackageName());
                if (launch != null && launch.getComponent() != null)
                {
                    Intent restart = Intent.makeRestartActivityTask(launch.getComponent());
                    activity.startActivity(restart);
                    requested = true;
                    Log.i(RestartExtension.TAG, "restart requested");
                    activity.finish();
                    Runtime.getRuntime().exit(0);
                }
                else
                {
                    Log.e(RestartExtension.TAG, "launch intent unavailable");
                }
            }
        }
        catch (Throwable error)
        {
            Log.e(RestartExtension.TAG, "restart failed", error);
        }
        try
        {
            return FREObject.newObject(requested);
        }
        catch (Throwable error)
        {
            return null;
        }
    }
}
