import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifEnabled = true;
  bool _darkMode = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifEnabled = prefs.getBool('notif_enabled') ?? true;
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _isLoading = false;
    });
  }

  Future<void> _toggleNotif(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_enabled', value);
    setState(() => _notifEnabled = value);
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    setState(() => _darkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionHeader(title: 'Umum'),
                const SizedBox(height: 8),
                _SettingItem(
                  icon: Icons.notifications_outlined,
                  label: 'Notifikasi',
                  trailing: Switch(
                    value: _notifEnabled,
                    onChanged: _toggleNotif,
                    activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                    activeThumbColor: AppColors.primary,
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                _SettingItem(
                  icon: Icons.dark_mode_outlined,
                  label: 'Mode Gelap',
                  trailing: Switch(
                    value: _darkMode,
                    onChanged: _toggleDarkMode,
                    activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                    activeThumbColor: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Akun'),
                const SizedBox(height: 8),
                _SettingItem(
                  icon: Icons.lock_outline,
                  label: 'Ubah Password',
                  trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  onTap: () {},
                ),
                const Divider(height: 1, color: AppColors.border),
                _SettingItem(
                  icon: Icons.delete_outline,
                  label: 'Hapus Akun',
                  trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  onTap: () {},
                  labelColor: AppColors.danger,
                ),
              ],
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? labelColor;
  const _SettingItem({required this.icon, required this.label, this.trailing, this.onTap, this.labelColor});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: labelColor ?? AppColors.primary),
      title: Text(label, style: TextStyle(fontSize: 14, color: labelColor ?? AppColors.textPrimary)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
