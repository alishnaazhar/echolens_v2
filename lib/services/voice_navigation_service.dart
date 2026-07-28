import 'package:flutter/material.dart';

import 'voice_assistant_service.dart';
import 'command_processor.dart';
import 'tts_service.dart';

import '../screens/home_screen.dart';
import '../screens/image_capture_screen.dart';
import '../screens/image_upload_screen.dart';
import '../screens/read_document_screen.dart';
import '../screens/language_screen.dart';
import '../screens/login_screen.dart';
import '../screens/ai_assistant_screen.dart';
import '../screens/settings_screen.dart';

class VoiceNavigationService {
  VoiceNavigationService._internal();

  static final VoiceNavigationService _instance =
      VoiceNavigationService._internal();

  factory VoiceNavigationService() => _instance;

  final VoiceAssistantService _voiceAssistant =
      VoiceAssistantService();

  Future<void> startListening(BuildContext context) async {
    await _voiceAssistant.startListening(
      onResult: (text) async {
        await handleCommand(context, text);
      },
    );
  }

  Future<void> handleCommand(
    BuildContext context,
    String speech,
  ) async {
    final command = CommandProcessor.process(speech);

    print('Detected Command: $command');

    switch (command) {
      case VoiceCommand.openCamera:
        await _navigate(
          context,
          const ImageCaptureScreen(),
          'Opening Image Capture.',
        );
        break;

      case VoiceCommand.openUpload:
        await _navigate(
          context,
          const ImageUploadScreen(),
          'Opening Image Upload.',
        );
        break;

      case VoiceCommand.openDocuments:
        await _navigate(
          context,
          const ReadDocumentScreen(),
          'Opening Read Documents.',
        );
        break;

      case VoiceCommand.openLanguage:
        await _navigate(
          context,
          const LanguageScreen(),
          'Opening Language Settings.',
        );
        break;

      case VoiceCommand.openSettings:
        await _navigate(
          context,
          const SettingsScreen(),
          'Opening Settings.',
        );
        break;

      case VoiceCommand.openLogin:
        await _navigate(
          context,
          const LoginScreen(),
          'Opening Login.',
        );
        break;

      case VoiceCommand.openAiAssistant:
        await _navigate(
          context,
          const AiAssistantScreen(),
          'Opening AI Assistant.',
        );
        break;

      case VoiceCommand.back:
        await _goBack(context);
        break;

      case VoiceCommand.goHome:
        await _goHome(context);
        break;

      case VoiceCommand.unknown:
        await TTSService().speak(
          'Sorry, I did not understand that command.',
        );

        await Future.delayed(
          const Duration(milliseconds: 500),
        );

        if (context.mounted) {
          await startListening(context);
        }

        break;
    }
  }

  Future<void> _navigate(
    BuildContext context,
    Widget screen,
    String announcement,
  ) async {
    // await _voiceAssistant.stopListening();

    await TTSService().speak(announcement);

    if (!context.mounted) return;

    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            ),
            child: child,
          );
        },
        transitionDuration: const Duration(
          milliseconds: 350,
        ),
      ),
    );

    // When the pushed screen is popped,
    // listening starts again on the current screen.
    // if (context.mounted) {
    //   await startListening(context);
    // }
     if (context.mounted) {
    await startListening(context);}
  }

  Future<void> _goBack(BuildContext context) async {
    // await _voiceAssistant.stopListening();

    if (!context.mounted) return;

    if (Navigator.of(context).canPop()) {
      await TTSService().speak(
        'Going back.',
      );

      Navigator.of(context).pop();
    } else {
      await TTSService().speak(
        'You are already on the home screen.',
      );

      await startListening(context);
    }
  }

  Future<void> _goHome(BuildContext context) async {
    // await _voiceAssistant.stopListening();

    if (!context.mounted) return;

    await TTSService().speak(
      'Going to Home.',
    );

    Navigator.of(context).popUntil(
      (route) => route.isFirst,
    );

    if (context.mounted) {
      await startListening(context);
    }
  }
}