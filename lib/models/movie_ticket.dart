class MovieTicket {
  const MovieTicket({
    required this.movieId,
    required this.movieTitle,
    required this.posterUrl,
    required this.showDate,
    required this.showTime,
    required this.createdAt,
  });

  final int movieId;
  final String movieTitle;
  final String posterUrl;
  final DateTime showDate;
  final String showTime;
  final DateTime createdAt;
}
