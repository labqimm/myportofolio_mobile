import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/detail_row.dart';
import 'package:provider/provider.dart';

/// Menampilkan seluruh field satu entri Education.
///
/// Fitur ekstra: tombol hapus (DELETE terautentikasi). Halaman ini
/// mengembalikan `true` lewat Navigator.pop jika entri berhasil dihapus.
class EducationDetailScreen extends StatefulWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  State<EducationDetailScreen> createState() => _EducationDetailScreenState();
}

class _EducationDetailScreenState extends State<EducationDetailScreen> {
  bool _isDeleting = false;

  Future<bool> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus riwayat pendidikan?'),
        content: Text(
          '"${widget.education.institution}" akan dihapus dari Django. '
          'Aksi ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _delete() async {
    final id = widget.education.id;
    if (id == null) return;

    final allowed = await ensureLoggedIn(context);
    if (!allowed || !mounted) return;
    if (!await _confirmDelete() || !mounted) return;

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    final token = auth.token;
    if (token == null) return;

    setState(() => _isDeleting = true);
    try {
      await api.deleteEducation(id, token: token);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Riwayat pendidikan dihapus.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        auth.clearSession();
        messenger.showSnackBar(SnackBar(content: Text(e.friendlyMessage)));
        if (mounted) await ensureLoggedIn(context);
      } else {
        // 403: Editor/user biasa tidak boleh menghapus (aturan Tugas 6).
        messenger.showSnackBar(
          SnackBar(content: Text('Gagal menghapus: ${e.friendlyMessage}')),
        );
      }
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(describeError(e))));
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final education = widget.education;
    // Tombol hapus hanya muncul untuk pengguna yang sudah login.
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Education'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (isLoggedIn)
            IconButton(
              tooltip: 'Hapus',
              onPressed: _isDeleting ? null : _delete,
              icon: _isDeleting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailRow(label: 'Institusi', value: education.institution),
                    DetailRow(label: 'Jenjang', value: education.levelLabel),
                    DetailRow(
                      label: 'Jurusan',
                      value: education.major.isEmpty ? '-' : education.major,
                    ),
                    DetailRow(
                      label: 'Tahun mulai',
                      value: '${education.startYear}',
                    ),
                    DetailRow(
                      label: 'Tahun selesai',
                      value: education.endYear?.toString() ?? '-',
                    ),
                    DetailRow(
                      label: 'Status',
                      value: education.isOngoing
                          ? 'Masih berlangsung'
                          : 'Sudah selesai',
                    ),
                    DetailRow(
                      label: 'Jumlah star',
                      value: '${education.starCount}',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
