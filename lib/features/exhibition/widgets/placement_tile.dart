import 'package:flutter/material.dart';

import '../../artworks/widgets/artwork_thumb.dart';
import '../install_day.dart';
import '../placement.dart';
import 'placement_status_label.dart';

class PlacementTile extends StatelessWidget {
  const PlacementTile({
    super.key,
    required this.placement,
    required this.busy,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final Placement placement;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(placement.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: Icon(Icons.delete, color: colors.onError),
      ),
      // the tile never removes itself: it leaves when the server said yes
      // and the model dropped the placement from the list
      confirmDismiss: (_) async {
        await onDelete();
        return false;
      },
      child: ListTile(
        leading: ArtworkThumb(url: placement.imageUrl),
        title: Text(
          placement.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${placement.room.label} · place ${placement.position}'),
            Row(
              children: [
                PlacementStatusLabel(status: placement.status),
                Text(' · ${formatDay(placement.installOn)}'),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Checkbox(value: placement.hung, onChanged: (_) => onToggle()),
        onTap: onTap,
      ),
    );
  }
}
