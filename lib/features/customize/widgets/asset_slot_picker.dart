import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/asset_slot.dart';
import '../../../data/services/asset_service.dart';

typedef SlotChanged = void Function(AssetSlotValue v);

class AssetSlotPicker extends StatefulWidget {
  final AssetSlotDef def;
  final AssetSlotValue value;
  final SlotChanged onChanged;

  const AssetSlotPicker({
    super.key,
    required this.def,
    required this.value,
    required this.onChanged,
  });

  @override
  State<AssetSlotPicker> createState() => _AssetSlotPickerState();
}

class _AssetSlotPickerState extends State<AssetSlotPicker> {
  late TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.value.text ?? '');
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage({bool camera = false}) async {
    final p = await AssetService.instance.pickImage(fromCamera: camera);
    if (p == null) return;
    Haptics.success();
    widget.onChanged(widget.value.copyWith(filePath: p));
  }

  Future<void> _pickSound() async {
    final p = await AssetService.instance.pickSound();
    if (p == null) return;
    Haptics.success();
    widget.onChanged(widget.value.copyWith(filePath: p));
  }

  void _clear() {
    Haptics.pop();
    widget.onChanged(AssetSlotValue(slotId: widget.value.slotId));
  }

  @override
  Widget build(BuildContext context) {
    final filled = !widget.value.isEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: CursedColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: filled
              ? CursedColors.lime.withOpacity(0.7)
              : (widget.def.essential
                  ? CursedColors.hotPink.withOpacity(0.6)
                  : CursedColors.stroke),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(widget.def.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.def.label,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: CursedColors.textHi,
                                fontWeight: FontWeight.w800,
                                fontSize: 15),
                          ),
                        ),
                        if (widget.def.essential) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: CursedColors.hotPink.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: CursedColors.hotPink, width: 1),
                            ),
                            child: const Text(
                              'KEY',
                              style: TextStyle(
                                  color: CursedColors.hotPink,
                                  fontSize: 9,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      widget.def.hint,
                      style: const TextStyle(
                          color: CursedColors.textLo, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (filled)
                GestureDetector(
                  onTap: _clear,
                  child: const Icon(CupertinoIcons.xmark_circle_fill,
                      color: CursedColors.textLo, size: 22),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (widget.def.kind) {
      case AssetSlotKind.sprite:
      case AssetSlotKind.background:
        return Row(
          children: [
            _Preview(filePath: widget.value.filePath),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  _ChoiceBtn(
                    icon: CupertinoIcons.photo_on_rectangle,
                    label: 'PICK PHOTO',
                    onTap: () => _pickImage(),
                  ),
                  const SizedBox(height: 6),
                  _ChoiceBtn(
                    icon: CupertinoIcons.camera,
                    label: 'CAMERA',
                    onTap: () => _pickImage(camera: true),
                    color: CursedColors.surfaceAlt,
                  ),
                ],
              ),
            ),
          ],
        );
      case AssetSlotKind.sound:
        return Row(
          children: [
            Expanded(
              child: _ChoiceBtn(
                icon: CupertinoIcons.music_note,
                label: widget.value.filePath != null
                    ? 'CHANGE SOUND'
                    : 'PICK SOUND',
                onTap: _pickSound,
              ),
            ),
          ],
        );
      case AssetSlotKind.text:
      case AssetSlotKind.textPack:
        return TextField(
          controller: _textCtrl,
          maxLength: 40,
          style: const TextStyle(
              color: CursedColors.textHi, fontWeight: FontWeight.w800),
          decoration: InputDecoration(
            counterText: '',
            hintText: 'type a cursed phrase',
            hintStyle: const TextStyle(color: CursedColors.textLo),
            filled: true,
            fillColor: CursedColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (v) => widget.onChanged(
            widget.value.copyWith(text: v),
          ),
        );
    }
  }
}

class _Preview extends StatelessWidget {
  final String? filePath;
  const _Preview({this.filePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: CursedColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CursedColors.stroke),
        image: filePath != null
            ? DecorationImage(
                image: FileImage(File(filePath!)),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: filePath == null
          ? const Center(
              child: Icon(CupertinoIcons.photo,
                  color: CursedColors.textLo, size: 26))
          : null,
    );
  }
}

class _ChoiceBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  const _ChoiceBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = CursedColors.hotPink,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Haptics.tap();
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}
