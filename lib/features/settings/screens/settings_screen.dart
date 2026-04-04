import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/storage/secure_token_storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _tokenLoaded = false;
  bool _hasToken = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadToken() async {
    final token = await SecureTokenStorage.readAccessToken();
    if (!mounted) {
      return;
    }
    setState(() {
      _hasToken = token != null && token.isNotEmpty;
      _tokenLoaded = true;
    });
  }

  Future<void> _clearToken() async {
    await SecureTokenStorage.clearAccessToken();
    if (!mounted) {
      return;
    }
    setState(() {
      _hasToken = false;
    });
    _showMessage('Stored token cleared.');
  }

  Future<void> _logout() async {
    await _clearToken();
    if (!mounted) {
      return;
    }
    context.go('/login');
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        children: [
          // App Settings Section
          Text(
            'Application',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: true,
              onChanged: (val) {},
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Alerts & Notifications',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          const SizedBox(height: 32),

          // Security Settings Section
          Text(
            'Security & Encryption',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.key_outlined,
            title: 'Default Encryption Key',
            trailing: Text(
              'AES-256',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            onTap: () {},
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.security_outlined,
            title: 'Auto-Clear Cache',
            trailing: Switch(
              value: false,
              onChanged: (val) {},
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.fingerprint,
            title: 'Biometric Lock',
            trailing: Switch(
              value: true,
              onChanged: (val) {},
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ),

          const SizedBox(height: 32),

          Text(
            'Backend',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _hasToken ? Icons.verified_user : Icons.no_accounts,
                  color: _hasToken
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _hasToken
                        ? 'Authenticated session token is available.'
                        : 'No saved token. Please sign in.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _tokenLoaded ? () => context.go('/login') : null,
                  icon: const Icon(Icons.login),
                  label: const Text('Open Login'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _tokenLoaded && _hasToken ? _clearToken : null,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear Token'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // About Section
          Text(
            'About',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.info_outline,
            title: 'Version Info',
            trailing: Text(
              'v1.0.0+1',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            onTap: () {},
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.policy_outlined,
            title: 'Privacy Policy',
            trailing: const Icon(Icons.open_in_new, size: 16),
            onTap: () {},
          ),

          const SizedBox(height: 48),

          // Sign Out Button
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _tokenLoaded && _hasToken ? _logout : null,
              icon: Icon(
                Icons.logout,
                color: Theme.of(context).colorScheme.error,
              ),
              label: Text(
                'Sign Out',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.errorContainer.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.bodyLarge),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
