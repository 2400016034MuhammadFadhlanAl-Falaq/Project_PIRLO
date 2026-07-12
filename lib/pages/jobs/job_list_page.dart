import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../services/job_service.dart';
import '../../widgets/state_views.dart';

class JobListPage extends StatefulWidget {
  const JobListPage({super.key});

  @override
  State<JobListPage> createState() => _JobListPageState();
}

class _JobListPageState extends State<JobListPage> {
  String _selectedCategory = 'Semua';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    JobService.instance.addListener(_onDataChanged);
    _load();
  }

  @override
  void dispose() {
    JobService.instance.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() => setState(() {});

  Future<void> _load() async {
    await JobService.instance.loadJobs();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const LoadingState();
    final service = JobService.instance;
    if (service.error != null) {
      return ErrorState(message: service.error!, onRetry: _load);
    }
    final jobs = service.filterByCategory(_selectedCategory);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          GestureDetector(
            onTap: () => context.push('/jobs/search'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Text('Cari lowongan...', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: service.categories.map((cat) {
                final isSelected = cat == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // List
          Expanded(
            child: jobs.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.work_outline, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.4)),
                      const SizedBox(height: 12),
                      Text(
                        _selectedCategory == 'Semua' ? 'Belum ada lowongan' : 'Tidak ada lowongan kategori $_selectedCategory',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      ),
                      if (_selectedCategory == 'Semua' && jobs.isEmpty && service.jobs.isEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          kDebugMode ? 'Debug: Collection kosong. Lihat SEED.md untuk manual seeding.' : '',
                          style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5), fontSize: 11),
                        ),
                      ],
                    ],
                  )
                : ListView.separated(
                    itemCount: jobs.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (_, i) {
                      final j = jobs[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.work, color: AppColors.primary, size: 22),
                        ),
                        title: Text(j.title, style: const TextStyle(fontSize: 14)),
                        subtitle: Text('${j.company} · ${j.location}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                        onTap: () => context.push('/jobs/${j.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
