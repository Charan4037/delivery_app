import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';

/// The new-order alarm: the bell sound plus a buzz.
///
/// It is played as an ALARM (not as music, which is the default). Android silences music while a phone call is going on and when
/// another app holds the sound, so a seller who was on a call heard nothing - and, with no buzz either, had no way to know an
/// order had come. An alarm sound is not held back by a call, does not wait for audio focus, and is repeated by its caller until
/// the order is answered. If the player breaks (it can, after the sound was refused once), a new one takes over on the next ring.
class AlarmSound {
  AlarmSound._();

  static const String _asset = 'notification.wav';

  static final AudioContext context = AudioContext(
    android: const AudioContextAndroid(
      usageType: AndroidUsageType.alarm,
      contentType: AndroidContentType.sonification,
      audioFocus: AndroidAudioFocus.none,
      stayAwake: true,
    ),
  );

  /// Rings once. Hand back the player you got last time (or null the first time); keep the one returned.
  static Future<AudioPlayer?> ring(AudioPlayer? player) async {
    AudioPlayer? current = player;
    try {
      current ??= AudioPlayer();
      await current.setAudioContext(context);
      await current.setReleaseMode(ReleaseMode.stop);
      await current.play(AssetSource(_asset));
      return current;
    } catch(e) {
      debugPrint('alarm sound: the player failed ($e), starting a new one');
      try {
        await current?.dispose();
      } catch(_) {}
      try {
        final AudioPlayer fresh = AudioPlayer();
        await fresh.setAudioContext(context);
        await fresh.play(AssetSource(_asset));
        return fresh;
      } catch(e2) {
        debugPrint('alarm sound: could not play: $e2');
        return null;
      }
    }
  }

  /// A long double buzz - felt even when the sound cannot be heard (a call, a meeting).
  static Future<void> buzz() async {
    try {
      if(await Vibration.hasVibrator() == true) {
        await Vibration.vibrate(pattern: [0, 600, 250, 600]);
      }
    } catch(e) {
      debugPrint('alarm sound: could not buzz: $e');
    }
  }
}
