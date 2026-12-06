import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../api/api_client.dart';
import '../../app_services.dart';
import '../../config.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/avatar_art.dart';
import '../../widgets/avatar_store.dart';
import '../../widgets/common.dart';
import '../../widgets/user_avatar.dart';

/// Profile picture, account details, change password and offline data.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.user});

  final AppUser user;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _syncing = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final saved = await AvatarStore.setPhoto(widget.user.id, bytes);
      if (!mounted) return;
      showSnack(
        context,
        saved
            ? 'Your picture was updated.'
            : 'The picture could not be saved on this device.',
      );
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'That photo could not be opened. Please try another one.');
    }
  }

  Future<void> _pickPreset(String id) async {
    final saved = await AvatarStore.setPreset(widget.user.id, id);
    if (!mounted) return;
    showSnack(
      context,
      saved
          ? 'Your picture was updated.'
          : 'The picture could not be saved on this device.',
    );
  }

  Future<void> _removePicture() async {
    await AvatarStore.clear(widget.user.id);
    if (!mounted) return;
    showSnack(context, 'Your picture was removed. Your initials are shown again.');
  }

  Future<void> _changePassword() async {
    final message = await showDialog<String>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (message != null && mounted) {
      showSnack(context, message);
    }
  }

  Future<void> _syncNow() async {
    final sync = AppServices.sync;
    if (sync == null) return;
    setState(() => _syncing = true);
    String message;
    try {
      final result = await sync.syncNow(isLandlord: widget.user.isLandlord);
      message = result.changed == 0
          ? 'Everything is up to date.'
          : 'Synced. ${result.changed} record(s) updated from the server.';
    } catch (e) {
      message = errorText(e);
    }
    if (!mounted) return;
    setState(() => _syncing = false);
    showSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final sync = AppServices.sync;
    return PlainPage(
      title: 'My profile',
      children: [
        SectionCard(
          title: 'Profile picture',
          icon: Icons.account_circle_outlined,
          child: ValueListenableBuilder<int>(
            valueListenable: AvatarStore.changes,
            builder: (context, value, child) {
              final choice = AvatarStore.of(user.id);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      UserAvatar(user: user, size: 84),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.fullName,
                              style: const TextStyle(
                                color: inkDark,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.isLandlord ? 'Landlord' : 'Tenant',
                              style: const TextStyle(color: inkSoft),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: _pickPhoto,
                                  icon: const Icon(Icons.photo_camera_outlined),
                                  label: const Text('Upload photo'),
                                ),
                                if (choice.kind != AvatarKind.initials)
                                  OutlinedButton(
                                    onPressed: _removePicture,
                                    child: const Text('Use my initials'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Or choose an avatar',
                    style: TextStyle(color: inkDark, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final info in presetAvatars)
                        _AvatarChoiceButton(
                          info: info,
                          selected: choice.kind == AvatarKind.preset &&
                              choice.preset == info.id,
                          onTap: () => _pickPreset(info.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your picture is saved on this device only.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: inkSoft),
                  ),
                ],
              );
            },
          ),
        ),
        SectionCard(
          title: 'Account',
          child: Column(
            children: [
              InfoRow('Name', user.fullName),
              InfoRow('Email', user.email),
              InfoRow('Role', user.isLandlord ? 'Landlord' : 'Tenant'),
              InfoRow('Contact number', user.contactNumber ?? '-'),
              InfoRow('Account status', '', child: StatusChip(user.status == 'active' ? 'paid' : user.status, label: titleCase(user.status))),
            ],
          ),
        ),
        SectionCard(
          title: 'Security',
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _changePassword,
              icon: const Icon(Icons.lock_reset),
              label: const Text('Change password'),
            ),
          ),
        ),
        SectionCard(
          title: 'Offline data',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoRow(
                'Last synced',
                sync?.lastSyncText() ?? 'Not available on this device',
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: (sync == null || _syncing) ? null : _syncNow,
                icon: _syncing
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Connection',
          child: InfoRow('Server', AppConfig.apiBaseUrl),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPass = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _newPass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await AppServices.auth.changePassword(_current.text, _newPass.text);
      if (!mounted) return;
      Navigator.of(context).pop(message);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _busy = false;
        });
      }
    }
  }

  InputDecoration _decoration(String label) {
    return fieldDecoration(label);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: dialogShape,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: const Text('Change password', style: dialogTitleStyle),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _current,
                  obscureText: true,
                  decoration: _decoration('Current password'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your current password' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _newPass,
                  obscureText: true,
                  decoration: _decoration('New password (at least 8 characters)'),
                  validator: (v) => (v == null || v.length < 8) ? 'Use at least 8 characters' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirm,
                  obscureText: true,
                  decoration: _decoration('Confirm new password'),
                  validator: (v) => v == _newPass.text ? null : 'Passwords do not match',
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}

/// One ready made avatar in the picker. The chosen one has a brown ring.
class _AvatarChoiceButton extends StatelessWidget {
  const _AvatarChoiceButton({
    required this.info,
    required this.selected,
    required this.onTap,
  });

  final PresetInfo info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: info.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: info.label,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: motionMedium,
            curve: motionCurve,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? brandPurple : Colors.transparent,
                width: 3,
              ),
            ),
            child: PresetAvatar(id: info.id, size: 56),
          ),
        ),
      ),
    );
  }
}
