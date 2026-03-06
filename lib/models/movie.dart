class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String releaseDate;
  final double voteAverage;

  String get posterUrl {
    if (posterPath.isEmpty) {
      return '';
    }
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Không có tiêu đề',
      overview: (json['overview'] as String?) ?? 'Chưa có mô tả.',
      posterPath: (json['poster_path'] as String?) ?? '',
      releaseDate: (json['release_date'] as String?) ?? 'Không rõ',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
    );
  }
}
