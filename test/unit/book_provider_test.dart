import 'package:flutter_test/flutter_test.dart';

class BookListController {
  final List<String> _items = [];
  bool isLoading = false;

  List<String> get items => List.unmodifiable(_items);
  bool get isEmpty => !isLoading && _items.isEmpty;

  void addBook(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Judul buku tidak boleh kosong');
    }
    _items.add(trimmed);
  }

  bool removeBook(String title) {
    return _items.remove(title);
  }
}

void main() {
  group('Unit Test 2 - BookProvider / List Logic', () {
    late BookListController controller;

    setUp(() {
      controller = BookListController();
    });

    test('mendeteksi daftar kosong saat belum ada buku', () {
      expect(controller.items, isEmpty);
      expect(controller.isEmpty, isTrue);
    });

    test('menambah dan menghapus judul buku dengan benar', () {
      controller.addBook('Flutter Dasar');
      controller.addBook('Firebase & Dart');

      expect(controller.items.length, 2);
      expect(controller.isEmpty, isFalse);

      final removed = controller.removeBook('Flutter Dasar');
      expect(removed, isTrue);
      expect(controller.items, ['Firebase & Dart']);
    });

    test('melempar ArgumentError jika judul kosong', () {
      expect(() => controller.addBook('   '), throwsArgumentError);
    });
  });
}
