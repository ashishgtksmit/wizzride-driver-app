package com.wizzride.wizzridedriverapp

//import io.flutter.embedding.android.FlutterActivity
//
//class MainActivity: FlutterActivity()


import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationCompat.DecoratedCustomViewStyle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import android.graphics.BitmapFactory
import androidx.core.app.Person
import androidx.core.graphics.drawable.IconCompat
import androidx.core.content.ContextCompat   // ✅ this one is missing



class MainActivity: FlutterActivity() {
    private val CHANNEL = "custom_notification_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call, result ->
            if (call.method == "showCustomNotification") {
                val title = call.argument<String>("title") ?: "Order Update"
                val body = call.argument<String>("body") ?: "Arriving soon"
                showCustomNotification(title, body)
                result.success(null)
            }
        }
    }

    private fun showCustomNotification(title: String, body: String) {
        val channelId = "order_channel"

        // Collapsed + expanded views
        val collapsedView = RemoteViews(packageName, R.layout.notification_collapsed)
        collapsedView.setTextViewText(R.id.notification_title, title)
        collapsedView.setTextViewText(R.id.notification_body, body)

        val expandedView = RemoteViews(packageName, R.layout.notification_expanded)
        expandedView.setTextViewText(R.id.notification_title_big, title)
        expandedView.setTextViewText(R.id.notification_body_big, body)
        expandedView.setImageViewResource(R.id.notification_large_icon, R.drawable.appicon)

        val builder = NotificationCompat.Builder(this, channelId)
            .setSmallIcon(R.drawable.app_icon) // still required for status bar
            .setCustomContentView(collapsedView)
            .setCustomBigContentView(expandedView)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setColor(ContextCompat.getColor(this, android.R.color.black)) // black bg behind small icon (shade only)
            .setColorized(true)

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "Order Updates",
                NotificationManager.IMPORTANCE_HIGH
            )
            manager.createNotificationChannel(channel)
        }

        manager.notify(1, builder.build())
    }

}