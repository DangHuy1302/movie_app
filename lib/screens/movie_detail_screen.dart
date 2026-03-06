import 'package:flutter/material.dart';
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/models/movie_detail.dart';
import 'package:movie_app/models/movie_ticket.dart';
import 'package:movie_app/services/movie_api_service.dart';
import 'package:movie_app/services/ticket_service.dart';

class MovieDetailScreen extends StatefulWidget {
  const MovieDetailScreen({super.key, required this.movie});

  final Movie movie;

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final MovieApiService _movieApiService = MovieApiService();

  bool _isLoading = true;
  String? _errorMessage;
  MovieDetail? _movieDetail;

  int _selectedDateIndex = 0;
  String _selectedTime = '19:30';

  final List<String> _showTimes = const [
    '09:00',
    '11:30',
    '14:00',
    '16:30',
    '19:30',
    '21:45',
  ];

  @override
  void initState() {
    super.initState();
    _loadMovieDetail();
  }

  Future<void> _loadMovieDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _movieApiService.fetchMovieDetail(widget.movie.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _movieDetail = detail;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<DateTime> get _availableDates {
    final today = DateTime.now();
    return List<DateTime>.generate(
      4,
      (index) => DateTime(today.year, today.month, today.day + index),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  Future<void> _bookShowtime() async {
    if (_movieDetail == null) {
      return;
    }

    final selectedDate = _availableDates[_selectedDateIndex];
    final formattedDate = _formatDate(selectedDate);

    final shouldBook = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận đặt vé'),
          content: Text(
            'Bạn muốn đặt phim "${_movieDetail!.title}" vào lúc $_selectedTime ngày $formattedDate?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldBook != true) {
      return;
    }

    final ticket = MovieTicket(
      movieId: _movieDetail!.id,
      movieTitle: _movieDetail!.title,
      posterUrl: _movieDetail!.posterUrl,
      showDate: selectedDate,
      showTime: _selectedTime,
      createdAt: DateTime.now(),
    );
    TicketService.instance.addTicket(ticket);

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Đặt suất chiếu thành công'),
          content: Text(
            'Bạn đã đặt phim "${_movieDetail!.title}" vào lúc $_selectedTime ngày $formattedDate.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 42),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadMovieDetail,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    final detail = _movieDetail;
    if (detail == null) {
      return const Center(child: Text('Không có dữ liệu chi tiết.'));
    }

    final genres = detail.genres.isEmpty
        ? 'Đang cập nhật'
        : detail.genres.join(' • ');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: detail.backdropUrl.isEmpty
                ? Container(
                    color: Colors.black12,
                    alignment: Alignment.center,
                    child: const Icon(Icons.movie, size: 46),
                  )
                : Image.network(
                    detail.backdropUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.black12,
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image, size: 46),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(
                        '⭐ ${detail.voteAverage.toStringAsFixed(1)}/10',
                      ),
                    ),
                    Chip(label: Text('📅 ${detail.releaseDate}')),
                    Chip(
                      label: Text(
                        detail.runtime > 0
                            ? '⏱ ${detail.runtime} phút'
                            : '⏱ Chưa rõ thời lượng',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Thể loại: $genres'),
                const SizedBox(height: 16),
                Text('Nội dung', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(detail.overview),
                const SizedBox(height: 22),
                Text(
                  'Đặt suất chiếu',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List<Widget>.generate(_availableDates.length, (
                    index,
                  ) {
                    final date = _availableDates[index];
                    return ChoiceChip(
                      selected: _selectedDateIndex == index,
                      label: Text(_formatDate(date)),
                      onSelected: (_) {
                        setState(() {
                          _selectedDateIndex = index;
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _showTimes.map((time) {
                    return ChoiceChip(
                      selected: _selectedTime == time,
                      label: Text(time),
                      onSelected: (_) {
                        setState(() {
                          _selectedTime = time;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _bookShowtime,
                    icon: const Icon(Icons.confirmation_num_outlined),
                    label: const Text('Đặt suất chiếu'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
