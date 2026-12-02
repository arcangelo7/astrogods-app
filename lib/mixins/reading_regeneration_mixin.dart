import 'package:material_ui/material_ui.dart';

mixin ReadingRegenerationMixin<T extends StatefulWidget> on State<T> {
  bool isRegenerating = false;

  void startRegeneration(VoidCallback clearState, VoidCallback generate) {
    if (isRegenerating) return;

    setState(() {
      isRegenerating = true;
    });

    clearState();
    generate();
  }

  void finishRegeneration() {
    if (mounted) {
      setState(() {
        isRegenerating = false;
      });
    }
  }
}
