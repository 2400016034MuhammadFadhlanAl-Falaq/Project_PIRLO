import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../services/job_service.dart';

class JobDetailPage extends StatelessWidget {
  final String id;
  const JobDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final job = JobService.instance.getById(id);
    if (job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Lowongan'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
        body: const Center(child: Text('Lowongan tidak ditemukan', style: TextStyle(color: AppColors.textSecondary))),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Lowongan'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.work, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(job.company, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(icon: Icons.location_on_outlined, label: job.location),
                _InfoChip(icon: Icons.category_outlined, label: job.category),
                _InfoChip(icon: Icons.attach_money, label: job.salary),
              ],
            ),
            const SizedBox(height: 20),

            Text('Deskripsi Pekerjaan', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(job.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary, height: 1.6)),
            const SizedBox(height: 20),

            Text('Kualifikasi', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...job.description.split('. ').where((s) => s.contains('Kualifikasi')).map((q) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 18, color: AppColors.success),
                    const SizedBox(width: 8),
                    Expanded(child: Text(q.trim(), style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('Gaji', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(job.salary, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.success)),
            ),
            const SizedBox(height: 20),

            if (job.contact.isNotEmpty) ...[
              Text('Kontak', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.contact_mail_outlined, size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(job.contact, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary))),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            Text('Cara Melamar', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Kirim CV dan surat lamaran ke kontak perusahaan di atas, atau lamar langsung melalui platform rekrutmen resmi perusahaan.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6)),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showLamarDialog(context, job),
                child: const Text('Lamar Sekarang', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLamarDialog(BuildContext context, dynamic job) {
    if (job.contact.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cara Melamar'),
          content: const Text('Informasi kontak belum tersedia untuk lowongan ini. Silakan kunjungi website perusahaan atau platform rekrutmen resmi.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          ],
        ),
      );
      return;
    }

    final isEmail = job.contact.contains('@');
    final isPhone = RegExp(r'^[0-9+]').hasMatch(job.contact);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lamar Sekarang'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kirim lamaran Anda ke:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(job.contact, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 16),
            if (isEmail)
              const Text('Pilih aksi:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary))
            else if (isPhone)
              const Text('Pilih aksi:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: job.contact));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kontak disalin ke clipboard'), backgroundColor: AppColors.success),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Salin Kontak'),
          ),
          if (isEmail)
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                final uri = Uri(
                  scheme: 'mailto',
                  path: job.contact,
                  query: 'subject=Lamaran ${job.title} - ${job.company}',
                );
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              },
              icon: const Icon(Icons.email_outlined, size: 16),
              label: const Text('Buka Email'),
            ),
          if (isPhone)
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                final uri = Uri(
                  scheme: 'https',
                  host: 'wa.me',
                  path: job.contact.replaceAll('+', '').replaceAll(' ', ''),
                );
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              },
              icon: const Icon(Icons.chat, size: 16),
              label: const Text('WhatsApp'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
