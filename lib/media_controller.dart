import 'package:flutter/services.dart';

class MediaController {
  static const platform = MethodChannel('com.example.smart_wearables/media');

  /// Imposta il volume di sistema (0.0 - 1.0)
  static Future<void> setVolume(double volume) async {
    try {
      await platform.invokeMethod('setVolume', {'volume': volume});
    } catch (e) {
      print('Errore setVolume: $e');
    }
  }

  /// Controlla la riproduzione: "play", "pause", "toggle"
  static Future<void> playback(String action) async {
    try {
      await platform.invokeMethod('playback', {'action': action});
    } catch (e) {
      print('Errore playback: $e');
    }
  }

  /// Vai alla canzone successiva
  static Future<void> nextTrack() async {
    try {
      await platform.invokeMethod('nextTrack');
    } catch (e) {
      print('Errore nextTrack: $e');
    }
  }

  /// Vai alla canzone precedente
  static Future<void> previousTrack() async {
    try {
      await platform.invokeMethod('previousTrack');
    } catch (e) {
      print('Errore previousTrack: $e');
    }
  }

  /// Sospendi la riproduzione
  static Future<void> pause() async {
    try {
      await platform.invokeMethod('pause');
    } catch (e) {
      print('Errore pause: $e');
    }
  }

  /// Riprendi la riproduzione
  static Future<void> play() async {
    try {
      await platform.invokeMethod('play');
    } catch (e) {
      print('Errore play: $e');
    }
  }
}
