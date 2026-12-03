import 'package:flutter/material.dart';

import '../room.dart';

class RoomDropdown extends StatelessWidget {
  const RoomDropdown({super.key, required this.value, required this.onChanged});

  final Room value;
  final ValueChanged<Room> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Room>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Room'),
      items: [
        for (final r in Room.values)
          DropdownMenuItem(value: r, child: Text(r.label)),
      ],
      onChanged: (r) {
        if (r != null) onChanged(r);
      },
    );
  }
}
