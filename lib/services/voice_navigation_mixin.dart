import 'package:flutter/material.dart';

import 'voice_navigation_service.dart';
import 'voice_assistant_service.dart';

mixin VoiceNavigationMixin<T extends StatefulWidget>
    on State<T> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (mounted) {
        VoiceNavigationService()
            .startListening(context);
      }
    });
  }

  @override
  void dispose() {
    VoiceAssistantService()
        .stopListening();

    super.dispose();
  }
}