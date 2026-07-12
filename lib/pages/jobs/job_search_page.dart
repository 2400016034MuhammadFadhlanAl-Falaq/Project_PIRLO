import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../services/job_service.dart';
import '../../widgets/state_views.dart';

class JobSearchPage extends StatefulWidget {
  const JobSearchPage({super.key});

  @override
  State<JobSearchPage> createState() => _JobSearchPageState();
}

class _JobSearchPageState extends State<JobSearchPage> {
  final _searchController = TextEditingController();
  List _results = [];
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    final q = _searchController.text.trim();
    setState(() {
      _results = JobService.instance.search(q);
      _hasSearched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Lowongan'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan kata kunci...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: _search),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: !_hasSearched
                  ? const EmptyState(icon: Icons.search, message: 'Masukkan kata kunci untuk mencari')
                  : _results.isEmpty
                      ? const EmptyState(icon: Icons.search_off, message: 'Lowongan tidak ditemukan')
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                          itemBuilder: (_, i) {
                            final j = _results[i];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 48, height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.work, color: AppColors.primary, size: 22),
                              ),
                              title: Text(j.title, style: const TextStyle(fontSize: 14)),
                              subtitle: Text('${j.company} · ${j.location}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              onTap: () => context.push('/jobs/${j.id}'),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
