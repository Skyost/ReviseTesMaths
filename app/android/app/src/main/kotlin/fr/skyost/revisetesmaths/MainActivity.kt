package fr.skyost.revisetesmaths

import android.view.View
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        // After a touch, Android drops some keys of a physical keyboard, such as backspace, if no view is focused.
        if (hasFocus) {
            findViewById<View>(FLUTTER_VIEW_ID)?.requestFocus()
        }
    }
}
