class MovieDetail {
  const MovieDetail({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.runtime,
    required this.genres,
  });

  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int runtime;
  final List<String> genres;

  String get posterUrl {
    if (posterPath.isEmpty) {
      return '';
    }
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  String get backdropUrl {
    if (backdropPath.isEmpty) {
      return '';
    }
    return 'https://image.tmdb.org/t/p/w780$backdropPath';
  }

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final genreList = (json['genres'] as List<dynamic>? ?? [])
        .map(
          (genre) => (genre as Map<String, dynamic>)['name'] as String? ?? '',
        )
        .where((name) => name.isNotEmpty)
        .toList();

    return MovieDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Không có tiêu đề',
      overview: (json['overview'] as String?) ?? 'Chưa có mô tả.',
      posterPath: (json['poster_path'] as String?) ?? '',
      backdropPath: (json['backdrop_path'] as String?) ?? '',
      releaseDate: (json['release_date'] as String?) ?? 'Không rõ',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      runtime: (json['runtime'] as num?)?.toInt() ?? 0,
      genres: genreList,
    );
  }
}
