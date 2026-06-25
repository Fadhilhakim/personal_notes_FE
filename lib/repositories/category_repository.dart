import 'dart:convert';
import '../models/category.dart';
import '../services/api_service.dart';

class CategoryRepository {
  Future<List<Category>> getCategories() async {
    final res = await ApiService.get('/categories');
    if (res.statusCode != 200) {
      throw CategoryException('Gagal memuat kategori');
    }
    return (jsonDecode(res.body) as List)
        .map((e) => Category.fromJson(e))
        .toList();
  }

  Future<Category> createCategory(String name, String? description) async {
    final res = await ApiService.post(
      '/categories',
      {'name': name, 'description': description},
    );
    if (res.statusCode != 201) {
      throw CategoryException('Gagal membuat kategori');
    }
    return Category.fromJson(jsonDecode(res.body));
  }

  Future<Category> updateCategory(
      int id, String name, String? description) async {
    final res = await ApiService.put(
      '/categories/$id',
      {'name': name, 'description': description},
    );
    if (res.statusCode != 200) {
      throw CategoryException('Gagal mengupdate kategori');
    }
    return Category.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteCategory(int id) async {
    final res = await ApiService.delete('/categories/$id');
    if (res.statusCode != 200) {
      throw CategoryException('Gagal menghapus kategori');
    }
  }
}

class CategoryException implements Exception {
  final String message;
  CategoryException(this.message);

  @override
  String toString() => message;
}
