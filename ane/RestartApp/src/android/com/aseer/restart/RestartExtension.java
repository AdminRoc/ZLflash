package com.aseer.restart;

import com.adobe.fre.FREContext;
import com.adobe.fre.FREExtension;

public class RestartExtension implements FREExtension
{
    public static final String TAG = "ZLflashRestart";

    @Override
    public void initialize()
    {
    }

    @Override
    public FREContext createContext(String contextType)
    {
        return new RestartContext();
    }

    @Override
    public void dispose()
    {
    }
}
