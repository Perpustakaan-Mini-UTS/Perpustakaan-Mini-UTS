class CatalogModel {
  final int id;
  final String title;
  final String body;

  const CatalogModel({
    required this.id,
    required this.title,
    required this.body,
  });

  factory CatalogModel.fromJson(Map<String, dynamic> json) {
    return CatalogModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
    );
  }
}
