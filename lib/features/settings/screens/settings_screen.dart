import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../habits/providers/habit_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final themeNotifier = ref.read(themeModeProvider.notifier);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), // iOS Rubber-band Scrolling
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionTitle(context, 'Appearance'),
          _buildGroupedCard(
            context,
            children: [
              _buildSettingTile(
                context,
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: const Color(0xFFAF52DE), // System Purple
                title: 'Dark Mode',
                subtitle: isDark ? 'Obsidian Black Enabled' : 'Clean Slate Enabled',
                trailing: CupertinoSwitch(
                  value: isDark,
                  activeColor: Theme.of(context).colorScheme.primary,
                  onChanged: (val) {
                    themeNotifier.toggleTheme();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Data Management'),
          _buildGroupedCard(
            context,
            children: [
              _buildSettingTile(
                context,
                icon: Icons.auto_awesome_rounded,
                iconColor: const Color(0xFF007AFF), // System Blue
                title: 'Load Demo Loops',
                subtitle: 'Populate with sample habits',
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                onTap: () async {
                  await ref.read(habitListProvider.notifier).generateMockData();
                  if (context.mounted) {
                    _showToast(context, 'Demo loops loaded successfully!');
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildGroupedCard(
            context,
            children: [
              _buildSettingTile(
                context,
                icon: Icons.delete_forever_rounded,
                iconColor: const Color(0xFFFF453A), // System Red
                title: 'Wipe All Data',
                subtitle: 'Delete all logs and habits',
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                onTap: () => _showWipeConfirmation(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'System Info'),
          _buildGroupedCard(
            context,
            children: [
              _buildSettingTile(
                context,
                icon: Icons.info_outline_rounded,
                iconColor: const Color(0xFF8E8E93), // System Gray
                title: 'Dayrings v1.0.0',
                subtitle: 'Developed by CREATIVE IMPACT',
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildGroupedCard(
            context,
            children: [
              _buildSettingTile(
                context,
                icon: Icons.privacy_tip_rounded,
                iconColor: const Color(0xFF34C759), // System Green
                title: 'Privacy Policy',
                subtitle: 'On-device data security details',
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                onTap: () => _showPrivacyPolicy(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildGroupedCard(BuildContext context, {required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
          width: 0.5,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // iOS Style Colored Box Icon Container
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            // Middle descriptions
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  void _showWipeConfirmation(BuildContext context, WidgetRef ref) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Wipe Database?'),
        content: const Text(
            'This action is irreversible. All your habits, streaks, and rings will be completely erased.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              await ref.read(habitListProvider.notifier).resetAll();
              if (context.mounted) {
                Navigator.pop(context);
                _showToast(context, 'All data has been wiped.');
              }
            },
            child: const Text('Wipe Everything'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('About Dayrings'),
        content: const Text(
          'Dayrings runs entirely offline, saving your logs locally and securely.\n\nDeveloped by CREATIVE IMPACT.',
          textAlign: TextAlign.center,
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'Your privacy is our priority. All habit logs, statistics, and settings are stored locally on your device in a secure SQLite database.\n\nWould you like to read our full Privacy Policy in your browser?',
          textAlign: TextAlign.center,
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            child: const Text('View Policy'),
            onPressed: () async {
              Navigator.pop(context); // Close dialog first
              final url = Uri.parse('https://programmingworldplus.blogspot.com/p/dayrings-privacy-policy.html');
              if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                if (context.mounted) _showToast(context, 'Could not launch browser');
              }
            },
          ),
        ],
      ),
    );
  }

  void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }
}
