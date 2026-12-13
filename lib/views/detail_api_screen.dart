import 'package:flutter/material.dart';
import '../models/catalog_model.dart';

class DetailApiScreen extends StatelessWidget {
  final CatalogModel catalog;
  const DetailApiScreen({super.key, required this.catalog});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail Catalog #${catalog.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Hero(
                  tag: 'catalog_avatar_${catalog.id}',
                  child: CircleAvatar(
                    radius: 24,
                    child: Text(catalog.id.toString()),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Referensi #${catalog.id}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              catalog.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(catalog.body, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
