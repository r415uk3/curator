import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import '../../core/widgets/busy_button.dart';
import '../artworks/artwork.dart';
import 'exhibition_model.dart';
import 'install_day.dart';
import 'placement.dart';
import 'placement_validators.dart';
import 'room.dart';
import 'widgets/room_dropdown.dart';
import 'widgets/wall_label_field.dart';

class PlacementFormScreen extends StatefulWidget {
  const PlacementFormScreen({super.key, this.placement, this.artwork});

  // edit an existing placement
  final Placement? placement;
  // or start a new one from an artwork of the museum
  final Artwork? artwork;

  @override
  State<PlacementFormScreen> createState() => _PlacementFormScreenState();
}

class _PlacementFormScreenState extends State<PlacementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _position = TextEditingController();
  final _dayText = TextEditingController();
  final _label = TextEditingController();

  DateTime _installOn = dayOnly(DateTime.now());
  Room _room = Room.entrance;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final placement = widget.placement;
    final artwork = widget.artwork;
    _title.text = placement?.title ?? artwork?.title ?? '';
    _artist.text = placement?.artist ?? artwork?.artist ?? '';
    _label.text = placement?.label ?? '';
    _installOn = placement?.installOn ?? _installOn;
    _room = placement?.room ?? _room;
    // a new work is offered the first free place of its room
    _position.text = '${placement?.position ?? _freePlace(_room)}';
    _dayText.text = formatDay(_installOn);
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _position.dispose();
    _dayText.dispose();
    _label.dispose();
    super.dispose();
  }

  int _freePlace(Room room) {
    return context.read<ExhibitionModel>().firstFreePlace(room) ?? 1;
  }

  void _onRoomChanged(Room room) {
    setState(() {
      _room = room;
      // editing keeps its own place; a new work moves to a free one
      if (widget.placement == null) _position.text = '${_freePlace(room)}';
    });
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _installOn,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _installOn = dayOnly(picked);
      _dayText.text = formatDay(_installOn);
      _dirty = true;
    });
  }

  // depends on two fields: the position and the room
  String? _validatePlace(String? value) {
    final problem = validatePosition(value);
    if (problem != null) return problem;
    final position = int.parse(value!.trim());
    final model = context.read<ExhibitionModel>();
    if (model.isTaken(_room, position, exceptId: widget.placement?.id)) {
      return 'This place in the ${_room.label} is taken';
    }
    return null;
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave != true) return;
    if (!mounted) return;
    Navigator.pop(context);
  }

  Placement _draft() {
    final old = widget.placement;
    final artist = _artist.text.trim();
    final label = _label.text.trim();
    return Placement(
      id: old?.id ?? '',
      title: _title.text.trim(),
      room: _room,
      position: int.parse(_position.text.trim()),
      installOn: _installOn,
      artist: artist.isEmpty ? null : artist,
      artworkId: old?.artworkId ?? widget.artwork?.id,
      imageUrl: old?.imageUrl ?? widget.artwork?.imageUrl,
      label: label.isEmpty ? null : label,
      hung: old?.hung ?? false,
    );
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => _saving = true);
    final model = context.read<ExhibitionModel>();
    try {
      final saved = widget.placement == null
          ? await model.add(_draft())
          : await model.save(_draft());
      if (!mounted) return;
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorText(e))));
    }
  }

  void _unfocus(PointerDownEvent event) => FocusScope.of(context).unfocus();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.placement == null ? 'Add a work' : 'Edit the work'),
      ),
      body: PopScope(
        canPop: !_dirty,
        onPopInvokedWithResult: _onPop,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                textInputAction: TextInputAction.next,
                validator: validateTitle,
                onTapOutside: _unfocus,
              ),
              TextFormField(
                controller: _artist,
                decoration: const InputDecoration(labelText: 'Artist'),
                textInputAction: TextInputAction.next,
                onTapOutside: _unfocus,
              ),
              RoomDropdown(value: _room, onChanged: _onRoomChanged),
              TextFormField(
                controller: _position,
                decoration: const InputDecoration(
                  labelText: 'Place in the room',
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: _validatePlace,
                onTapOutside: _unfocus,
              ),
              TextFormField(
                controller: _dayText,
                decoration: const InputDecoration(labelText: 'Install on'),
                readOnly: true,
                onTap: _pickDay,
              ),
              WallLabelField(controller: _label),
              const SizedBox(height: 24),
              BusyButton(busy: _saving, label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
