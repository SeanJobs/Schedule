package io.github.seanjobs.schedule

import android.graphics.Color
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Flutter 會在 Android 14 和更舊的版本替狀態列加上灰底，這裡改回透明。
        // Android 15 起狀態列一律透明，不需要處理。
        if (Build.VERSION.SDK_INT < 35) {
            @Suppress("DEPRECATION")
            window.statusBarColor = Color.TRANSPARENT
        }
    }
}
