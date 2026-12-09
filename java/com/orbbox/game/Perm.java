package com.orbbox.game;

import android.app.Activity;
import android.content.pm.PackageManager;
import android.os.Build;

public class Perm {
    public static void request() {
        try {
            final Activity a = (Activity) org.libsdl.app.SDLActivity.getContext();
            if (Build.VERSION.SDK_INT >= 23
                    && a.checkSelfPermission("android.permission.WRITE_EXTERNAL_STORAGE") != PackageManager.PERMISSION_GRANTED) {
                a.runOnUiThread(new Runnable() {
                    public void run() {
                        a.requestPermissions(new String[] {
                            "android.permission.READ_EXTERNAL_STORAGE",
                            "android.permission.WRITE_EXTERNAL_STORAGE"
                        }, 1);
                    }
                });
            }
        } catch (Throwable t) {}
    }
}
