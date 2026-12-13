import 'package:flutter_test/flutter_test.dart';

class SampleBook {
  final String id;
  final String title;
  final String author;
  final String status;
  final String borrower;

  const SampleBook({
    required this.id,
    required this.title,
    required this.author,
    this.status = 'Tersedia',
    this.borrower = '-',
  });

  SampleBook copyWith({
    String? title,
    String? author,
    String? status,
    String? borrower,
  }) {
    return SampleBook(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      status: status ?? this.status,
      borrower: borrower ?? this.borrower,
    );
  }
}

void main() {
  group('Unit Test 1 - BookModel', () {
    test('menyimpan judul, penulis, dan nilai default status Tersedia', () {
      const book = SampleBook(
        id: 'book-01',
        title: 'Pemrograman Mobile Lanjut',
        author: 'Tim Dosen ISB Atma Luhur',
      );

      expect(book.id, 'book-01');
      expect(book.title, 'Pemrograman Mobile Lanjut');
      expect(book.author, 'Tim Dosen ISB Atma Luhur');
      expect(book.status, 'Tersedia');
      expect(book.borrower, '-');
    });

    test('memperbarui status menjadi Dipinjam beserta nama peminjam', () {
      const initial = SampleBook(
        id: 'book-02',
        title: 'Struktur Data',
        author: 'Rina Wijaya',
      );

      final borrowed = initial.copyWith(
        status: 'Dipinjam',
        borrower: 'Budi Santoso',
      );

      expect(borrowed.status, 'Dipinjam');
      expect(borrowed.borrower, 'Budi Santoso');
    });
  });
}
