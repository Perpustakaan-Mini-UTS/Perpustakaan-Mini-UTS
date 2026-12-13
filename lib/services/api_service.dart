import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/catalog_model.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://openlibrary.org',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
    ),
  );

  Future<List<CatalogModel>> fetchCatalog({String query = 'flutter'}) async {
    try {
      final response = await _dio.get(
        '/search.json',
        queryParameters: {
          'q': query,
          'limit': 20,
        },
      );

      final dynamic rawData = response.data;
      final Map<String, dynamic> body = rawData is String
          ? Map<String, dynamic>.from(jsonDecode(rawData) as Map)
          : Map<String, dynamic>.from(rawData as Map);

      final List<dynamic> docs = (body['docs'] as List<dynamic>?) ?? const [];

      return List<CatalogModel>.generate(docs.length, (index) {
        final Map<String, dynamic> doc =
            Map<String, dynamic>.from(docs[index] as Map);

        final String title =
            (doc['title'] as String?)?.trim().isNotEmpty == true
                ? (doc['title'] as String).trim()
                : 'Judul Buku Tidak Diketahui';

        final List<dynamic>? authors = doc['author_name'] as List<dynamic>?;
        final String author = (authors != null && authors.isNotEmpty)
            ? authors.first.toString()
            : 'Penulis tidak diketahui';

        final String year = doc['first_publish_year']?.toString() ?? '-';

        return CatalogModel.fromJson({
          'id': index + 1,
          'title': title,
          'body': 'Penulis: $author • Tahun Terbit: $year',
        });
      });
    } on DioException catch (e) {
      throw Exception(_friendlyMessage(e));
    } catch (e) {
      throw Exception('Gagal memproses data buku Open Library: $e');
    }
  }

  String _friendlyMessage(DioException e) {
    final status = e.response?.statusCode;
    if (status != null && status >= 500) {
      return 'Server error ($status). Coba lagi nanti!';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Timeout: Server tidak merespon. Periksa koneksi internet!';
      case DioExceptionType.connectionError:
        return 'Tidak ada koneksi Internet. Silakan cek kuota/wifi!';
      default:
        return e.message ?? 'Gagal mengambil data dari server.';
    }
  }
}
