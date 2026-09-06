import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';

const _logoutIconAsset = 'assets/icons/logout-reference.png';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  Future<void> _leaveAuthenticatedArea() async {
    // Auth changes invalidate several providers used by the Home route. Let
    // those dependants finish rebuilding before removing the entire route
    // tree; doing both in the same frame can trip Flutter's InheritedElement
    // `_dependents.isEmpty` assertion during deactivation.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      RouteNames.login,
      (_) => false,
    );
  }

  Future<void> _logout() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _ConfirmationSheet(
        iconAsset: _logoutIconAsset,
        iconColor: AppColors.rejectedText,
        iconBackground: AppColors.rejectedBg,
        title: 'Log out of HeartAble?',
        message:
            'You can sign back in at any time. Your profile and conversations will stay safe.',
        actionLabel: 'Log out',
        actionColor: AppColors.primary,
        onConfirm: () => Navigator.pop(sheetContext, true),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    await ref.read(authProvider.notifier).logout();
    await _leaveAuthenticatedArea();
  }

  Future<void> _deleteProfile() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _DeleteProfileSheet(),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final deleted = await ref.read(authProvider.notifier).deleteAccount();
    if (!mounted) return;
    if (deleted) {
      await _leaveAuthenticatedArea();
      return;
    }

    setState(() => _busy = false);
    final message = ref.read(authProvider).errorMessage ??
        'Could not delete your profile. Please try again.';
    Helpers.showSnackBar(context, message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(AppSizes.p20),
            children: [
              const Text(
                'ACCOUNT',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppSizes.f12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: AppSizes.p12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(AppSizes.r16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _SettingsActionTile(
                      iconAsset: _logoutIconAsset,
                      iconColor: AppColors.rejectedText,
                      iconBackground: AppColors.rejectedBg,
                      title: 'Log out',
                      subtitle: 'Sign out of this device',
                      onTap: _busy ? null : _logout,
                    ),
                    const Divider(height: 1, indent: 72),
                    _SettingsActionTile(
                      icon: Icons.delete_outline_rounded,
                      iconColor: AppColors.rejectedText,
                      iconBackground: AppColors.rejectedBg,
                      title: 'Delete profile',
                      subtitle: 'Permanently remove your account and data',
                      titleColor: AppColors.rejectedText,
                      onTap: _busy ? null : _deleteProfile,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_busy)
            const ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _DeleteProfileSheet extends StatefulWidget {
  const _DeleteProfileSheet();

  @override
  State<_DeleteProfileSheet> createState() => _DeleteProfileSheetState();
}

class _DeleteProfileSheetState extends State<_DeleteProfileSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.p24,
          AppSizes.p12,
          AppSizes.p24,
          AppSizes.p24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.r24),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dragHandle(),
              const SizedBox(height: AppSizes.p16),
              Container(
                padding: const EdgeInsets.all(AppSizes.p16),
                decoration: const BoxDecoration(
                  color: AppColors.rejectedBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_forever_outlined,
                  color: AppColors.rejectedText,
                  size: 32,
                ),
              ),
              const SizedBox(height: AppSizes.p16),
              const Text(
                'Permanently delete profile?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppSizes.f20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSizes.p8),
              const Text(
                'Your account, profile, requests, matches, and conversations will be permanently deleted. This cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSizes.p20),
              TextField(
                controller: _controller,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Type DELETE to confirm',
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                            const Size.fromHeight(AppSizes.buttonHeight),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _controller.text.trim() == 'DELETE'
                          ? () => Navigator.pop(context, true)
                          : null,
                      style: FilledButton.styleFrom(
                        minimumSize:
                            const Size.fromHeight(AppSizes.buttonHeight),
                        backgroundColor: AppColors.rejectedText,
                      ),
                      child: const Text('Delete profile'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon,
    this.iconAsset,
    this.titleColor = AppColors.textPrimary,
  }) : assert(icon != null || iconAsset != null);

  final IconData? icon;
  final String? iconAsset;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final Color titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p8,
      ),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconBackground,
          shape: BoxShape.circle,
        ),
        child: _buildActionIcon(
          icon: icon,
          iconAsset: iconAsset,
          color: iconColor,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, color: titleColor),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: AppSizes.f12,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
    );
  }
}

class _ConfirmationSheet extends StatelessWidget {
  const _ConfirmationSheet({
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionColor,
    required this.onConfirm,
    this.icon,
    this.iconAsset,
  }) : assert(icon != null || iconAsset != null);

  final IconData? icon;
  final String? iconAsset;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final String actionLabel;
  final Color actionColor;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p24,
        AppSizes.p12,
        AppSizes.p24,
        AppSizes.p24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.r24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dragHandle(),
            const SizedBox(height: AppSizes.p16),
            Container(
              padding: const EdgeInsets.all(AppSizes.p16),
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: _buildActionIcon(
                icon: icon,
                iconAsset: iconAsset,
                color: iconColor,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppSizes.f20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.p24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onConfirm,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
                      backgroundColor: actionColor,
                    ),
                    icon: _buildActionIcon(
                      icon: icon,
                      iconAsset: iconAsset,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: Text(actionLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildActionIcon({
  required IconData? icon,
  required String? iconAsset,
  required Color color,
  required double size,
}) {
  if (iconAsset != null) {
    return ImageIcon(AssetImage(iconAsset), color: color, size: size);
  }
  return Icon(icon, color: color, size: size);
}

Widget _dragHandle() {
  return Container(
    width: 42,
    height: 4,
    decoration: BoxDecoration(
      color: Colors.black12,
      borderRadius: BorderRadius.circular(AppSizes.rFull),
    ),
  );
}
