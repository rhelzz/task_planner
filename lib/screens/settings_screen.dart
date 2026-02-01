import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [theme.primaryColor, theme.primaryColor.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.settings,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kelola preferensi aplikasi Anda',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Settings sections
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Appearance section
                  _buildSectionHeader('Tampilan', Icons.palette_outlined),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    context,
                    title: 'Mode Gelap',
                    subtitle: 'Ubah tema aplikasi',
                    icon: Icons.dark_mode_outlined,
                    trailing: Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return Switch(
                          value: themeProvider.isDarkMode,
                          onChanged: (value) => themeProvider.toggleTheme(),
                          activeColor: theme.primaryColor,
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Notifications section
                  _buildSectionHeader('Notifikasi', Icons.notifications_outlined),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    context,
                    title: 'Izin Notifikasi',
                    subtitle: 'Kelola izin notifikasi',
                    icon: Icons.notification_important_outlined,
                    onTap: () async {
                      await NotificationService().requestPermissions();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pengaturan notifikasi diperbarui'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildSettingCard(
                    context,
                    title: 'Test Notifikasi',
                    subtitle: 'Kirim notifikasi test',
                    icon: Icons.notifications_active_outlined,
                    onTap: () async {
                      await NotificationService().showNotification(
                        'Test Notification',
                        'Notifikasi bekerja dengan baik!',
                      );
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Data section
                  _buildSectionHeader('Data', Icons.storage_outlined),
                  const SizedBox(height: 12),
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return _buildSettingCard(
                        context,
                        title: 'Statistik Tugas',
                        subtitle: '${taskProvider.totalTasks} total, ${taskProvider.completedTasks} selesai',
                        icon: Icons.pie_chart_outline,
                      );
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // About section
                  _buildSectionHeader('Tentang', Icons.info_outline),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    context,
                    title: 'Task Planner',
                    subtitle: 'Versi 3.0.0 (MVP 3.0)',
                    icon: Icons.app_settings_alt_outlined,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildSettingCard(
                    context,
                    title: 'Developer',
                    subtitle: 'Senior Mobile Architect',
                    icon: Icons.code_outlined,
                  ),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.grey,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: theme.primaryColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        trailing: trailing ??
            (onTap != null
                ? Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: theme.textTheme.bodySmall?.color,
                  )
                : null),
      ),
    );
  }
}
