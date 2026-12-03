import 'package:flutter/material.dart';

// The text that hangs next to the work: a few lines, not an essay.
class WallLabelField extends StatelessWidget {
  const WallLabelField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Wall label',
        alignLabelWithHint: true,
      ),
      maxLines: 3,
      maxLength: 200,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }
}
