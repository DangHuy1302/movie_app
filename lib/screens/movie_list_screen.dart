import 'package:flutter/material.dart';
import 'package:movie_app/config/app_info.dart';
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/screens/my_tickets_screen.dart';
import 'package:movie_app/screens/movie_detail_screen.dart';
import 'package:movie_app/services/movie_api_service.dart';
import 'package:movie_app/widgets/movie_card.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final MovieApiService _movieApiService = MovieApiService();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  List<Movie> _movies = const [];
  MovieCategory _selectedCategory = MovieCategory.popular;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMovies() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final movies = await _movieApiService.fetchMovies(
        category: _selectedCategory,
        query: _searchQuery,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _openMovieDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MovieDetailScreen(movie: movie)),
    );
  }

  void _onSelectCategory(MovieCategory category) {
    setState(() {
      _selectedCategory = category;
    });
    _loadMovies();
  }

  void _onSearch() {
    final query = _searchController.text.trim();
    setState(() {
      _searchQuery = query;
    });
    _loadMovies();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
    _loadMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(AppInfo.appBarTitle),
        actions: [
          IconButton(
            tooltip: 'Vé của tôi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MyTicketsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.confirmation_num_outlined),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Đang tải dữ liệu...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 46),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _loadMovies,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (_movies.isEmpty) {
      return Column(
        children: [
          _buildTopControls(),
          const Expanded(
            child: Center(child: Text('Không tìm thấy phim phù hợp.')),
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildTopControls(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadMovies,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: _movies.length,
              itemBuilder: (context, index) {
                final movie = _movies[index];
                return MovieCard(
                  movie: movie,
                  onTap: () => _openMovieDetail(movie),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _onSearch(),
            decoration: InputDecoration(
              hintText: 'Tìm theo tên phim...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? IconButton(
                      onPressed: _onSearch,
                      icon: const Icon(Icons.arrow_forward),
                    )
                  : IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: MovieCategory.values.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: (_) => _onSelectCategory(category),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
