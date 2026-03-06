import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:movie_app/config/app_info.dart';
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/models/movie_detail.dart';

enum MovieCategory {
  popular('Phổ biến'),
  nowPlaying('Đang chiếu'),
  upcoming('Sắp chiếu'),
  topRated('Đánh giá cao');

  const MovieCategory(this.label);
  final String label;
}

class MovieApiService {
  MovieApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Movie>> fetchMovies({
    required MovieCategory category,
    String query = '',
  }) async {
    final apiKey = _getApiKey();
    final trimmedQuery = query.trim();

    late Uri uri;
    if (trimmedQuery.isNotEmpty) {
      uri = Uri.https('api.themoviedb.org', '/3/search/movie', {
        ..._defaultParams(apiKey),
        'query': trimmedQuery,
        'include_adult': 'false',
      });
    } else {
      final params = _defaultParams(apiKey);
      switch (category) {
        case MovieCategory.popular:
          uri = Uri.https('api.themoviedb.org', '/3/movie/popular', params);
          break;
        case MovieCategory.nowPlaying:
          uri = Uri.https('api.themoviedb.org', '/3/movie/now_playing', {
            ...params,
            'region': 'VN',
          });
          break;
        case MovieCategory.upcoming:
          uri = Uri.https('api.themoviedb.org', '/3/movie/upcoming', {
            ...params,
            'region': 'VN',
          });
          break;
        case MovieCategory.topRated:
          uri = Uri.https('api.themoviedb.org', '/3/movie/top_rated', params);
          break;
      }
    }

    final data = await _getJson(uri);
    final List<dynamic> results = data['results'] as List<dynamic>? ?? [];

    return results
        .map((item) => Movie.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<MovieDetail> fetchMovieDetail(int movieId) async {
    final apiKey = _getApiKey();
    final uri = Uri.https(
      'api.themoviedb.org',
      '/3/movie/$movieId',
      _defaultParams(apiKey),
    );

    final data = await _getJson(uri);
    return MovieDetail.fromJson(data);
  }

  Future<List<Movie>> fetchTrendingMovies() async {
    return fetchMovies(category: MovieCategory.popular);
  }

  Map<String, String> _defaultParams(String apiKey) {
    return {'api_key': apiKey, 'language': 'vi-VN', 'page': '1'};
  }

  String _getApiKey() {
    const apiKeyFromDefine = String.fromEnvironment('TMDB_API_KEY');
    final apiKey = apiKeyFromDefine.isNotEmpty
        ? apiKeyFromDefine
        : AppInfo.tmdbApiKey;

    if (apiKey.isEmpty) {
      throw Exception(
        'Thiếu TMDB API key. Hãy chạy app với --dart-define=TMDB_API_KEY=YOUR_KEY',
      );
    }
    return apiKey;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        throw Exception(
          'TMDB trả về lỗi ${response.statusCode}. Kiểm tra API key hoặc thử lại sau.',
        );
      }

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw Exception('Không có kết nối mạng trên máy ảo/thiết bị.');
    } on TimeoutException {
      throw Exception('Kết nối mạng chậm hoặc timeout. Vui lòng thử lại.');
    } on FormatException {
      throw Exception('Dữ liệu TMDB trả về không hợp lệ.');
    } catch (error) {
      throw Exception('Không thể tải dữ liệu phim: $error');
    }
  }
}
