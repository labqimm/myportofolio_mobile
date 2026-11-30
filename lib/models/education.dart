import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Satu riwayat pendidikan, disamakan dengan `EducationSerializer` di Django
/// (Tugas 6): id, institution, level, level_display, major, start_year,
/// end_year, is_ongoing, star_count.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institution,
    required this.level,
    required this.startYear,
    this.major = '',
    this.endYear,
    this.id,
    this.levelDisplay = '',
    this.isOngoing = false,
    this.starCount = 0,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  /// Pilihan jenjang, sama persis dengan `LEVEL_CHOICES` di model Django.
  /// Kunci = nilai yang dikirim ke API, nilai = teks yang tampil.
  static const Map<String, String> levelChoices = {
    'sd': 'SD',
    'smp': 'SMP',
    'sma': 'SMA/SMK',
    'd3': 'D3',
    's1': 'S1',
    's2': 'S2',
  };

  /// Dibuat oleh database Django, tidak ikut dikirim saat POST.
  @JsonKey(includeToJson: false)
  final int? id;

  final String institution;

  /// Kode jenjang ('sd', 'smp', 'sma', 'd3', 's1', 's2'), bukan teks 'SMA/SMK'.
  final String level;

  /// Teks jenjang dari `get_level_display` (read-only di serializer).
  @JsonKey(includeToJson: false, defaultValue: '')
  final String levelDisplay;

  /// Opsional di Django (`blank=True`).
  @JsonKey(defaultValue: '')
  final String major;

  final int startYear;

  /// `null` berarti masih berlangsung (Django: `null=True`).
  final int? endYear;

  /// Properti `is_ongoing` di model Django, hanya dibaca.
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}

/// Teks bantuan untuk UI. Ditaruh di extension (bukan getter di dalam class)
/// supaya pasti tidak ikut dibaca json_serializable.
extension EducationDisplay on Education {
  /// Teks jenjang. Memakai `level_display` dari server jika ada.
  String get levelLabel => levelDisplay.isNotEmpty
      ? levelDisplay
      : (Education.levelChoices[level] ?? level);

  /// Contoh: "2025 – sekarang" atau "2022 – 2025".
  String get period => '$startYear – ${endYear ?? 'sekarang'}';
}
