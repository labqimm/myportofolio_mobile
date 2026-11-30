import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/load_states.dart';
import 'package:provider/provider.dart';

/// Daftar riwayat pendidikan dari `GET /api/v1/education/` (publik).
class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  // Future dibuat di initState (bukan di build) supaya request tidak
  // terkirim ulang setiap kali layar dibangun ulang.
  late Future<List<Education>> _educationsFuture;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _educationsFuture = _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Education>> _fetch() {
    return context.read<ApiClient>().getEducations(
      query: _searchController.text,
    );
  }

  Future<void> _reload() async {
    final future = _fetch();
    setState(() {
      _educationsFuture = future;
    });
    try {
      await future;
    } on Object {
      // Error sudah ditampilkan oleh FutureBuilder.
      return;
    }
  }

  /// Tombol Tambah: wajib login, lalu muat ulang setelah kembali dari form.
  Future<void> _openForm() async {
    final allowed = await ensureLoggedIn(context);
    if (!allowed || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EducationFormPage()),
    );
    if (mounted) await _reload();
  }

  Future<void> _openDetail(Education education) async {
    // Detail mengembalikan true jika entri dihapus -> daftar dimuat ulang.
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EducationDetailScreen(education: education),
      ),
    );
    if (changed == true && mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Education'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        // Kolom pencarian memakai parameter ?q= dari endpoint Tugas 6.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _reload(),
              decoration: InputDecoration(
                hintText: 'Cari institusi atau jurusan',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: FutureBuilder<List<Education>>(
        future: _educationsFuture,
        builder: (context, snapshot) {
          // 1) Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Error + tombol Retry
          if (snapshot.hasError) {
            return ErrorRetryView(
              message:
                  'Gagal memuat Education. ${describeError(snapshot.error)}',
              onRetry: _reload,
            );
          }

          // 3) Kosong (tetap bisa pull-to-refresh)
          final educations = snapshot.data ?? const <Education>[];
          if (educations.isEmpty) {
            return EmptyRefreshView(
              message: _searchController.text.trim().isEmpty
                  ? 'Belum ada riwayat pendidikan.'
                  : 'Tidak ada hasil untuk "${_searchController.text.trim()}".',
              onRefresh: _reload,
            );
          }

          // 4) Ada data
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: educations.length,
              itemBuilder: (context, index) {
                final education = educations[index];
                final subtitle = education.major.isEmpty
                    ? education.levelLabel
                    : '${education.levelLabel} · ${education.major}';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.purple[100],
                      child: const Icon(Icons.school, color: Colors.purple),
                    ),
                    title: Text(
                      education.institution,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('$subtitle\n${education.period}'),
                    isThreeLine: true,
                    trailing: education.isOngoing
                        ? const Chip(label: Text('Aktif'))
                        : const Icon(Icons.chevron_right),
                    onTap: () => _openDetail(education),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
