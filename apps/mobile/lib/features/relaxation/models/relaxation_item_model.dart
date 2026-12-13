enum RelaxationType { meditation, music, breathing, story, reading }

class RelaxationItem {
  final String id;
  final RelaxationType type;
  final String title;
  final String description;
  final String duration;

  /// Ilustrasi maskot yang tampil di kartu menu.
  final String imageAsset;

  /// Cadangan bila gambar gagal dimuat.
  final String illustrationEmoji;

  const RelaxationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.duration,
    required this.imageAsset,
    required this.illustrationEmoji,
  });
}
