import 'package:flutter/material.dart';
import 'package:naik_level/core/avatar/avatar_catalog.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/widgets/pixel_avatar.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_text_field.dart';

/// Form nama + avatar, dipakai saat onboarding dan saat edit profil
/// (PRD F1-AC1, F1-AC5).
class CharacterEditor extends StatefulWidget {
  const CharacterEditor({
    required this.initialName,
    required this.initialAvatarId,
    required this.submitLabel,
    required this.onSubmit,
    this.title = 'Buat Karakter',
    super.key,
  });

  final String initialName;
  final int initialAvatarId;
  final String submitLabel;
  final String title;

  /// Melempar error untuk menampilkan pesan gagal simpan.
  final Future<void> Function(String name, int avatarId) onSubmit;

  @override
  State<CharacterEditor> createState() => _CharacterEditorState();
}

class _CharacterEditorState extends State<CharacterEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _avatarId;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _avatarId = AvatarCatalog.byId(widget.initialAvatarId) == null
        ? AvatarCatalog.all.first.id
        : widget.initialAvatarId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.onSubmit(_nameController.text.trim(), _avatarId);
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Gagal menyimpan: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: textTheme.titleLarge),
          const SizedBox(height: 16),
          PixelTextField(
            controller: _nameController,
            label: 'Nama Hero',
            hintText: 'Misalnya Raka',
            maxLength: 30,
            textInputAction: TextInputAction.done,
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty) {
                return 'Nama tidak boleh kosong';
              }
              if (name.length > 30) {
                return 'Maksimal 30 karakter';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Text('Pilih Avatar', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.82,
            children: [
              for (final sprite in AvatarCatalog.all)
                _AvatarOption(
                  sprite: sprite,
                  selected: sprite.id == _avatarId,
                  onTap: () {
                    if (!_saving) {
                      setState(() => _avatarId = sprite.id);
                    }
                  },
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: PixelFonts.body,
                fontSize: 14,
                color: PixelColors.red,
              ),
            ),
          ],
          const SizedBox(height: 16),
          PixelButton(
            key: const ValueKey('character-submit'),
            label: _saving ? 'MENYIMPAN...' : widget.submitLabel,
            icon: Icons.play_arrow,
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({
    required this.sprite,
    required this.selected,
    required this.onTap,
  });

  final AvatarSprite sprite;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Avatar ${sprite.name}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: ValueKey('avatar-option-${sprite.id}'),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: selected
                ? PixelColors.gold.withValues(alpha: 0.20)
                : PixelColors.background,
            border: Border.all(
              color: selected ? PixelColors.gold : PixelColors.border,
              width: 4,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PixelAvatar(avatarId: sprite.id, size: 44),
              const SizedBox(height: 6),
              Text(
                sprite.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: PixelFonts.body,
                  fontSize: 13,
                  color: selected ? PixelColors.gold : PixelColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
