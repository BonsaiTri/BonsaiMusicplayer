package com.musicplayer.music_player

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Minimal bridge to [DownloadGuardService]: start/stop the download
 * foreground service from Dart.
 *
 * Methods:
 *  - guard_start : start the service
 *  - guard_stop  : stop the service
 */
class DownloadGuardPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {

    private var channel: MethodChannel? = null
    private var context: Context? = null

    companion object {
        const val TAG = "music_player/download_guard"
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.flutterEngine.dartExecutor, TAG).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "guard_start" -> {
                val appCtx = context
                result.success(appCtx != null).also {
                    if (appCtx != null) DownloadGuardService.start(appCtx)
                }
            }

            "guard_stop" -> {
                context?.let { DownloadGuardService.stop(it) }
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }
}