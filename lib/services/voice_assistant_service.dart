// import 'package:speech_to_text/speech_to_text.dart';

// class VoiceAssistantService {
//   VoiceAssistantService._internal();

//   static final VoiceAssistantService _instance =
//       VoiceAssistantService._internal();

//   factory VoiceAssistantService() => _instance;

//   final SpeechToText _speechToText = SpeechToText();

//   bool _isInitialized = false;
//   bool _isListening = false;

//   bool get isListening => _isListening;

//   Future<bool> initializeSpeechRecognizer() async {
//     if (_isInitialized) {
//       return true;
//     }

//     final available = await _speechToText.initialize(
//       onStatus: (status) {
//         print('Speech Status: $status');

//         if (status == 'notListening' || status == 'done') {
//           _isListening = false;
//         }
//       },
//       onError: (error) {
//         print('Speech Error: $error');
//         _isListening = false;
//       },
//     );

//     _isInitialized = available;

//     return available;
//   }

//   Future<void> startListening({required Function(String text) onResult}) async {
//     final available = await initializeSpeechRecognizer();
//     print('Speech Available: $available');

//     if (!available) {
//       print('Speech Recognition is not available');
//       return;
//     }

//     if (_isListening) {
//       print('Already listening');
//       return;
//     }

//     _isListening = true;

//     print('Start Listening Called');

//     await _speechToText.listen(
//       onResult: (result) {
//         print('--- SPEECH RESULT ---');
//         print('Recognized Words: ${result.recognizedWords}');
//         print('Final Result: ${result.finalResult}');
//         print('Confidence: ${result.confidence}');
//         print('---------------------');

//         final text = result.recognizedWords.trim();

//         print('Recognized Speech: $text');

//         if (result.finalResult && text.isNotEmpty) {
//           print('FINAL COMMAND: $text');
//           onResult(text);
//         }
//       },
//       listenFor: const Duration(seconds: 30),
//       pauseFor: const Duration(seconds: 5),
//       partialResults: true,
//       cancelOnError: false,
//     );
//   }

//   Future<void> stopListening() async {
//     await _speechToText.stop();
//     _isListening = false;

//     print('Speech Listening Stopped');
//   }

//   Future<void> cancelListening() async {
//     await _speechToText.cancel();
//     _isListening = false;

//     print('Speech Listening Cancelled');
//   }
// }
// import 'package:speech_to_text/speech_to_text.dart';

// class VoiceAssistantService {
//   VoiceAssistantService._internal();

//   static final VoiceAssistantService _instance =
//       VoiceAssistantService._internal();

//   factory VoiceAssistantService() => _instance;

//   final SpeechToText _speechToText = SpeechToText();

//   bool _isInitialized = false;
//   bool _isListening = false;

//   bool get isListening => _isListening;

//   Future<bool> initializeSpeechRecognizer() async {
//     if (_isInitialized) {
//       return true;
//     }

//     final available = await _speechToText.initialize(
//       onStatus: (status) {
//         print('Speech Status: $status');

//         if (status == 'notListening' || status == 'done') {
//           _isListening = false;
//         }
//       },
//       onError: (error) {
//         print('Speech Error: $error');

//         _isListening = false;
//       },
//     );

//     _isInitialized = available;

//     print('Speech Recognizer Available: $available');

//     return available;
//   }

//   Future<void> startListening({
//     required Function(String text) onResult,
//   }) async {
//     final available = await initializeSpeechRecognizer();

//     if (!available) {
//       print('Speech Recognition is not available');
//       return;
//     }

//     if (_isListening) {
//       print('Already Listening');
//       return;
//     }

//     _isListening = true;

//     print('Start Listening Called');

//     await _speechToText.listen(
//       onResult: (result) {
//         print('Recognized Words: ${result.recognizedWords}');
//         print('Final Result: ${result.finalResult}');

//         final text = result.recognizedWords.trim();

//         if (result.finalResult && text.isNotEmpty) {
//           print('FINAL COMMAND: $text');

//           onResult(text);
//         }
//       },
//       listenFor: const Duration(seconds: 30),
//       pauseFor: const Duration(seconds: 5),
//       partialResults: true,
//       cancelOnError: false,
//     );
//   }

//   Future<void> stopListening() async {
//     await _speechToText.stop();

//     _isListening = false;

//     print('Speech Listening Stopped');
//   }

//   Future<void> cancelListening() async {
//     await _speechToText.cancel();

//     _isListening = false;

//     print('Speech Listening Cancelled');
//   }
// }
import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';

class VoiceAssistantService {
  VoiceAssistantService._internal();

  static final VoiceAssistantService _instance =
      VoiceAssistantService._internal();

  factory VoiceAssistantService() => _instance;

  final SpeechToText _speechToText = SpeechToText();

  bool _isInitialized = false;
  bool _isListening = false;
  bool _shouldKeepListening = false;
  bool _isStarting = false;
  Timer? _restartTimer;
  Timer? _commandTimer;
  String _latestRecognizedWords = '';
  Function(String text)? _onCommandRecognized;

  bool get isListening => _isListening;

  Future<bool> initializeSpeechRecognizer() async {
    if (_isInitialized) {
      return true;
    }

    final available = await _speechToText.initialize(
      onStatus: _onSpeechStatus,
      onError: _onSpeechError,
    );

    _isInitialized = available;

    print('Speech Recognizer Available: $available');

    return available;
  }

  void _onSpeechStatus(String status) {
    print('Speech Status: $status');

    if (status == 'listening') {
      _isListening = true;
      return;
    }

    if (status == 'notListening' || status == 'done') {
      _isListening = false;

      // Agar application ko listening continue rakhni hai
      // to automatically restart karo.
      if (_shouldKeepListening) {
        _scheduleRestart();
      }
    }
  }

  void _onSpeechError(dynamic error) {
    print('Speech Error: $error');

    _isListening = false;

    if (_shouldKeepListening) {
      _scheduleRestart();
    }
  }

  void _scheduleRestart() {
    // Agar already restart scheduled hai
    // to dobara timer mat banao.
    if (_restartTimer != null && _restartTimer!.isActive) {
      return;
    }

    print('Scheduling Speech Recognition Restart...');

    _restartTimer = Timer(const Duration(milliseconds: 500), () {
      if (_shouldKeepListening) {
        _startListeningInternal();
      }
    });
  }

  Future<void> startListening({required Function(String text) onResult}) async {
    _shouldKeepListening = true;
    _onCommandRecognized = onResult;

    final available = await initializeSpeechRecognizer();

    if (!available) {
      print('Speech Recognition is not available');
      return;
    }

    await _startListeningInternal();
  }

  Future<void> _startListeningInternal() async {
    if (!_shouldKeepListening) {
      return;
    }

    if (_isListening) {
      print('Already listening. No restart needed.');
      return;
    }

    if (_isStarting) {
      print('Speech recognizer is already starting.');
      return;
    }

    _isStarting = true;

    try {
      print('Start Listening Called');

      await _speechToText.listen(
        // onResult: (result) {
        //   print(
        //     'Recognized Words: '
        //     '${result.recognizedWords}',
        //   );

        //   print(
        //     'Final Result: '
        //     '${result.finalResult}',
        //   );

        //   final text =
        //       result.recognizedWords.trim();

        //   if (result.finalResult &&
        //       text.isNotEmpty) {
        //     print(
        //       'FINAL COMMAND: $text',
        //     );

        //     onResult?.call(text);
        //   }
        // },
        // onResult: (result) {
        //   final words = result.recognizedWords.trim().toLowerCase();

        //   print('Recognized Words: $words');
        //   print('Final Result: ${result.finalResult}');

        //   if (words.isEmpty) return;

        //   final now = DateTime.now();

        //   // Same command ko 2 seconds ke andar dobara process nahi karna
        //   if (_lastProcessedCommand == words &&
        //       _lastCommandTime != null &&
        //       now.difference(_lastCommandTime!).inSeconds < 2) {
        //     print('Duplicate command ignored: $words');
        //     return;
        //   }

        //   _lastProcessedCommand = words;
        //   _lastCommandTime = now;

        //   print('Processing command: $words');

        //   onResult!(words);
        // },
        onResult: (result) {
          final words = result.recognizedWords.trim().toLowerCase();

          if (words.isEmpty) return;

          print('Recognized Words: $words');
          print('Final Result: ${result.finalResult}');

          // Latest speech ko save karo
          _latestRecognizedWords = words;

          // Purana timer cancel karo
          _commandTimer?.cancel();

          // Agar final result aa gaya hai
          if (result.finalResult) {
            print('FINAL COMMAND RECEIVED: $words');

            _latestRecognizedWords = '';

            _onCommandRecognized?.call(words);

            return;
          }

          // Agar final result nahi aa raha,
          // to 800ms wait karo aur latest complete phrase process karo
          // _commandTimer = Timer(const Duration(milliseconds: 800), () {
          //   final command = _latestRecognizedWords.trim();

          //   if (command.isEmpty) return;

          //   print('PROCESSING INTERIM COMMAND: $command');

          //   _latestRecognizedWords = '';

          //   onResult(command);
          // });
          _commandTimer = Timer(const Duration(milliseconds: 800), () {
            final command = _latestRecognizedWords.trim();

            if (command.isEmpty) return;

            print('PROCESSING INTERIM COMMAND: $command');

            _latestRecognizedWords = '';

            _onCommandRecognized?.call(command);
          });
        },

        listenFor: const Duration(seconds: 30),

        pauseFor: const Duration(seconds: 5),

        partialResults: true,

        cancelOnError: false,
      );

      _isListening = true;
    } catch (e) {
      print('Start Listening Error: $e');

      _isListening = false;

      if (_shouldKeepListening) {
        _scheduleRestart();
      }
    } finally {
      _isStarting = false;
    }
  }

  Future<void> stopListening() async {
    print('Stopping Speech Recognition');

    _shouldKeepListening = false;

    _restartTimer?.cancel();
    _restartTimer = null;

    if (_speechToText.isListening) {
      await _speechToText.stop();
    }

    _isListening = false;
  }

  Future<void> cancelListening() async {
    print('Cancelling Speech Recognition');

    _shouldKeepListening = false;

    _restartTimer?.cancel();
    _restartTimer = null;

    await _speechToText.cancel();

    _isListening = false;
  }

  void dispose() {
    _restartTimer?.cancel();
  }
}
