// class CommandProcessor {
//   /// Converts speech into a normalized command.
//   static String normalize(String text) {
//     return text
//         .toLowerCase()
//         .trim()
//         .replaceAll(RegExp(r'[^\w\s]'), '')
//         .replaceAll(RegExp(r'\s+'), ' ');
//   }

//   /// Detects the user's intention from recognized speech.
//   static VoiceCommand process(String speech) {
//     final text = normalize(speech);

//     print('Normalized Command: $text');

//     // --------------------------------
//     // BACK
//     // --------------------------------

//     if (_containsAny(text, [
//       'go back',
//       'back',
//       'previous page',
//       'previous screen',
//       'return',
//       'come back',
//     ])) {
//       return VoiceCommand.back;
//     }

//     // --------------------------------
//     // CAMERA / IMAGE CAPTURE
//     // --------------------------------

//     if (_containsAny(text, [
//       'open camera',
//       'camera',
//       'take picture',
//       'take a picture',
//       'take photo',
//       'take a photo',
//       'capture image',
//       'capture a picture',
//       'capture photo',
//       'click picture',
//       'click a picture',
//       'click photo',
//       'click a photo',
//       'i want to take a picture',
//       'i want to take a photo',
//       'i want to capture an image',
//     ])) {
//       return VoiceCommand.openCamera;
//     }

//     // --------------------------------
//     // IMAGE UPLOAD
//     // --------------------------------

//     if (_containsAny(text, [
//       'open upload',
//       'upload',
//       'upload image',
//       'upload a picture',
//       'upload photo',
//       'upload an image',
//       'choose image',
//       'choose a picture',
//       'choose a photo',
//       'select image',
//       'select a picture',
//       'select a photo',
//       'pick image',
//       'pick a picture',
//       'pick a photo',
//       'open gallery',
//       'gallery',
//     ])) {
//       return VoiceCommand.openUpload;
//     }

//     // --------------------------------
//     // READ DOCUMENTS
//     // --------------------------------

//     if (_containsAny(text, [
//       'open documents',
//       'open document',
//       'read document',
//       'read documents',
//       'document reader',
//       'read my document',
//       'i want to read a document',
//       'read a document',
//       'documents',
//     ])) {
//       return VoiceCommand.openDocuments;
//     }

//     // --------------------------------
//     // LANGUAGE SETTINGS
//     // --------------------------------

//     if (_containsAny(text, [
//       'open language settings',
//       'language settings',
//       'change language',
//       'change the language',
//       'select language',
//       'choose language',
//       'language',
//     ])) {
//       return VoiceCommand.openLanguage;
//     }

//     // --------------------------------
//     // SETTINGS
//     // --------------------------------

//     if (_containsAny(text, [
//       'open settings',
//       'settings',
//       'go to settings',
//       'change settings',
//       'app settings',
//       'application settings',
//     ])) {
//       return VoiceCommand.openSettings;
//     }

//     // --------------------------------
//     // LOGIN / PROFILE
//     // --------------------------------

//     if (_containsAny(text, [
//       'open login',
//       'login',
//       'log in',
//       'sign in',
//       'open profile',
//       'my profile',
//       'profile',
//       'account',
//     ])) {
//       return VoiceCommand.openLogin;
//     }

//     // --------------------------------
//     // AI ASSISTANT
//     // --------------------------------

//     if (_containsAny(text, [
//       'open ai assistant',
//       'open assistant',
//       'ai assistant',
//       'assistant',
//       'talk to ai',
//       'ask ai',
//       'i need help',
//       'help me',
//     ])) {
//       return VoiceCommand.openAiAssistant;
//     }

//     // --------------------------------
//     // HOME
//     // --------------------------------

//     if (_containsAny(text, [
//       'go home',
//       'open home',
//       'home screen',
//       'home page',
//     ])) {
//       return VoiceCommand.goHome;
//     }

//     // --------------------------------
//     // UNKNOWN
//     // --------------------------------

//     return VoiceCommand.unknown;
//   }

//   static bool _containsAny(
//     String text,
//     List<String> keywords,
//   ) {
//     for (final keyword in keywords) {
//       if (text.contains(keyword)) {
//         return true;
//       }
//     }

//     return false;
//   }
// }

// enum VoiceCommand {
//   openCamera,
//   openUpload,
//   openDocuments,
//   openLanguage,
//   openSettings,
//   openLogin,
//   openAiAssistant,
//   back,
//   goHome,
//   unknown,
// }
enum VoiceCommand {
  openCamera,
  openUpload,
  openDocuments,
  openLanguage,
  openSettings,
  openLogin,
  openAiAssistant,
  back,
  goHome,
  unknown,
}

class CommandProcessor {
  static String normalize(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  static VoiceCommand process(String speech) {
    final text = normalize(speech);

    print('Normalized Command: $text');

    // =========================
    // BACK
    // =========================

    if (_containsAny(text, [
      'back',
      'go back',
      'go to previous',
      'previous screen',
      'previous page',
      'return',
      'come back',
      'take me back',
    ])) {
      return VoiceCommand.back;
    }

    // =========================
    // HOME
    // =========================

    if (_containsAny(text, [
      'home',
      'go home',
      'open home',
      'home screen',
      'home page',
      'take me home',
    ])) {
      return VoiceCommand.goHome;
    }

    // =========================
    // CAMERA
    // =========================

    if (_containsAny(text, [
      'camera',
      'open camera',
      'take picture',
      'take a picture',
      'take photo',
      'take a photo',
      'capture image',
      'capture a picture',
      'capture photo',
      'click picture',
      'click a picture',
      'click photo',
      'click a photo',
      'i want to take a picture',
      'i want to take a photo',
      'i want to capture an image',
    ])) {
      return VoiceCommand.openCamera;
    }

    // =========================
    // IMAGE UPLOAD
    // =========================

    if (_containsAny(text, [
      'upload',
      'open upload',
      'upload image',
      'upload an image',
      'upload picture',
      'upload a picture',
      'upload photo',
      'upload a photo',
      'choose image',
      'choose a picture',
      'choose a photo',
      'select image',
      'select a picture',
      'select a photo',
      'pick image',
      'pick a picture',
      'pick a photo',
      'open gallery',
      'gallery',
    ])) {
      return VoiceCommand.openUpload;
    }

    // =========================
    // DOCUMENTS
    // =========================

    if (_containsAny(text, [
      'document',
      'documents',
      'open document',
      'open documents',
      'read document',
      'read documents',
      'read my document',
      'read a document',
      'document reader',
    ])) {
      return VoiceCommand.openDocuments;
    }

    // =========================
    // LANGUAGE
    // =========================

    if (_containsAny(text, [
      'language',
      'language settings',
      'open language settings',
      'change language',
      'change the language',
      'select language',
      'choose language',
    ])) {
      return VoiceCommand.openLanguage;
    }

    // =========================
    // SETTINGS
    // =========================

    if (_containsAny(text, [
      'settings',
      'open settings',
      'go to settings',
      'change settings',
      'app settings',
      'application settings',
    ])) {
      return VoiceCommand.openSettings;
    }

    // =========================
    // LOGIN / PROFILE
    // =========================

    if (_containsAny(text, [
      'login',
      'log in',
      'sign in',
      'open login',
      'profile',
      'open profile',
      'my profile',
      'account',
      'open account',
    ])) {
      return VoiceCommand.openLogin;
    }

    // =========================
    // AI ASSISTANT
    // =========================

    if (_containsAny(text, [
      'ai assistant',
      'open ai assistant',
      'open assistant',
      'assistant',
      'talk to ai',
      'ask ai',
    ])) {
      return VoiceCommand.openAiAssistant;
    }

    return VoiceCommand.unknown;
  }

  static bool _containsAny(
    String text,
    List<String> keywords,
  ) {
    for (final keyword in keywords) {
      if (text.contains(keyword)) {
        return true;
      }
    }

    return false;
  }
}