package com.example.smart_wearables_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Context
import android.media.AudioManager
import android.view.KeyEvent

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.smart_wearables/media"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        val methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setVolume" -> {
                    val volume = call.argument<Double>("volume") ?: 0.5
                    handleSetVolume(volume)
                    result.success(null)
                }
                "playback" -> {
                    val action = call.argument<String>("action") ?: "toggle"
                    handlePlayback(action)
                    result.success(null)
                }
                "nextTrack" -> {
                    simulateMediaKey(KeyEvent.KEYCODE_MEDIA_NEXT)
                    result.success(null)
                }
                "previousTrack" -> {
                    simulateMediaKey(KeyEvent.KEYCODE_MEDIA_PREVIOUS)
                    result.success(null)
                }
                "pause" -> {
                    simulateMediaKey(KeyEvent.KEYCODE_MEDIA_PAUSE)
                    result.success(null)
                }
                "play" -> {
                    simulateMediaKey(KeyEvent.KEYCODE_MEDIA_PLAY)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun handleSetVolume(volume: Double) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val streamMaxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val volumeLevel = (volume * streamMaxVolume).toInt()
        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, volumeLevel, AudioManager.FLAG_SHOW_UI)
    }

    private fun handlePlayback(action: String) {
        when (action) {
            "play" -> simulateMediaKey(KeyEvent.KEYCODE_MEDIA_PLAY)
            "pause" -> simulateMediaKey(KeyEvent.KEYCODE_MEDIA_PAUSE)
            "toggle" -> simulateMediaKey(KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE)
        }
    }

    private fun simulateMediaKey(keyCode: Int) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        audioManager.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
        audioManager.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_UP, keyCode))
    }
}
