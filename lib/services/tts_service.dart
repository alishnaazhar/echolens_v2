import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  TTSService._internal();
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;

  final FlutterTts _flutterTts = FlutterTts();

  bool _isInitialized = false;
  bool _isSpeaking = false;

  // Defaults - mirrors what is shown on the Settings screen
  // ("Language: English", "Voice speed: Normal", "Voice type: Male").
  String _languageCode = 'en-US';
  double _speechRate = 0.5; // 0.0 - 1.0, "Normal" speed
  double _pitch = 1.0; // lower pitch reads more "male", higher more "female"
  double _volume = 1.0;

  bool get isSpeaking => _isSpeaking;
  String get languageCode => _languageCode;
  double get speechRate => _speechRate;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;

    await _flutterTts.awaitSpeakCompletion(true);
    await _flutterTts.setLanguage(_languageCode);
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setPitch(_pitch);
    await _flutterTts.setVolume(_volume);

    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
    });
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
    });
    _flutterTts.setCancelHandler(() {
      _isSpeaking = false;
    });
    _flutterTts.setErrorHandler((msg) {
      _isSpeaking = false;
      if (kDebugMode) {
        // ignore: avoid_print
        print('TTSService error: $msg');
      }
    });

    _isInitialized = true;
  }

  /// Speaks [text] out loud. Stops whatever was being said before, so the
  /// most recent announcement is always the one the user hears.
  // Future<void> speak(String text) async {
  //   if (text.trim().isEmpty) return;

  //   await _ensureInitialized();

  //   await _flutterTts.stop();

  //   _isSpeaking = true;

  //   await _flutterTts.speak(text);
  // }
Future<void> speak(String text) async {
  if (text.trim().isEmpty) return;

  await _ensureInitialized();

  // Stop any currently playing speech
  await _flutterTts.stop();

  // Small delay to make sure TTS engine is ready
  await Future.delayed(const Duration(milliseconds: 150));

  _isSpeaking = true;

  await _flutterTts.speak(text);
}
  /// Stops any speech currently in progress.
  Future<void> stop() async {
    _isSpeaking = false;
    await _flutterTts.stop();
  }

  /// Pauses speech (not supported on every platform/voice, but exposed for
  /// completeness).
  Future<void> pause() async {
    await _flutterTts.pause();
  }

  /// Updates the spoken language. Use standard locale codes, e.g.
  /// 'en-US' for English or 'ur-PK' for Urdu - matches Language screen.
  Future<void> setLanguage(String languageCode) async {
    _languageCode = languageCode;
    await _ensureInitialized();
    await _flutterTts.setLanguage(languageCode);
  }

  /// Convenience wrapper matching the Language screen's simple names.
  Future<void> setLanguageByName(String name) async {
    switch (name.toLowerCase()) {
      case 'urdu':
        await setLanguage('ur-PK');
        break;
      case 'english':
      default:
        await setLanguage('en-US');
        break;
    }
  }

  /// Sets speech rate. Accepts either a raw 0.0-1.0 value or one of the
  /// named speeds shown on the Settings screen ('Slow', 'Normal', 'Fast').
  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.0, 1.0);
    await _ensureInitialized();
    await _flutterTts.setSpeechRate(_speechRate);
  }

  Future<void> setSpeedByName(String name) async {
    switch (name.toLowerCase()) {
      case 'slow':
        await setSpeechRate(0.35);
        break;
      case 'fast':
        await setSpeechRate(0.7);
        break;
      case 'normal':
      default:
        await setSpeechRate(0.5);
        break;
    }
  }

  /// Best-effort voice gender switch. Real availability depends on the
  /// voices installed on the device/OS, so this adjusts pitch as a
  /// reliable fallback and tries to pick a matching system voice when one
  /// can be found.
  Future<void> setVoiceType(String type) async {
    await _ensureInitialized();
    final isMale = type.toLowerCase() == 'male';
    _pitch = isMale ? 0.95 : 1.15;
    await _flutterTts.setPitch(_pitch);

    try {
      final voices = await _flutterTts.getVoices as List<dynamic>?;
      if (voices == null) return;
      final match = voices.firstWhere(
        (v) => (v['name'] ?? '').toString().toLowerCase().contains(
          isMale ? 'male' : 'female',
        ),
        orElse: () => null,
      );
      if (match != null) {
        await _flutterTts.setVoice({
          'name': match['name'],
          'locale': match['locale'],
        });
      }
    } catch (_) {
      // Voice enumeration isn't supported on every platform - pitch change
      // above already gives a reasonable approximation.
    }
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _ensureInitialized();
    await _flutterTts.setVolume(_volume);
  }

  Future<void> init() async {}
}
// import 'package:flutter_tts/flutter_tts.dart';

// class TTSService {
//   static final TTSService _instance = TTSService._internal();

//   factory TTSService() => _instance;

//   TTSService._internal();

//   final FlutterTts _tts = FlutterTts();

//   Future<void> init() async {
//     await _tts.setLanguage("en-US");
//     await _tts.setSpeechRate(0.45);
//     await _tts.setVolume(1.0);
//     await _tts.setPitch(1.0);
//   }

//   Future<void> speak(String text) async {
//     await _tts.stop();
//     await _tts.speak(text);
//   }

//   Future<void> stop() async {
//     await _tts.stop();
//   }
// }
