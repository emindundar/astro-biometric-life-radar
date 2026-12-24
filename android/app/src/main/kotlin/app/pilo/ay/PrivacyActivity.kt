package app.pilo.ay

import android.app.Activity
import android.os.Bundle
import android.widget.ScrollView
import android.widget.TextView

class PrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val edge = (20 * resources.displayMetrics.density).toInt()
        val words = TextView(this).apply {
            text = assets.open("flutter_assets/assets/gizlilik.txt").bufferedReader().readText()
            textSize = 16f
            setPadding(edge, edge, edge, edge)
        }
        setContentView(ScrollView(this).apply {
            fitsSystemWindows = true
            addView(words)
        })
    }
}
