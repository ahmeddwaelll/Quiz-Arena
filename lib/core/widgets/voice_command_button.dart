import 'package:flutter/material.dart';

/// Mic button for the app bars of the main screens
/// (Home, Question, Leaderboards, Packs).
///
/// MS1: only shows a message. Real speech recognition comes in Req #4 and
/// will be added here, in one place, so every screen gets it at once.
class VoiceCommandButton extends StatelessWidget {
  const VoiceCommandButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.mic_rounded),
      tooltip: 'Voice command',
      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voice commands coming soon')),
      ),
    );
  }
}
