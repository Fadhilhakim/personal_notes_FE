import 'dart:convert';
import '../models/note.dart';
import '../services/api_service.dart';

class NoteRepository {
  Future<List<Note>> getNotes() async {
    final res = await ApiService.get('/notes');
    if (res.statusCode != 200) {
      throw NoteException('Gagal memuat catatan');
    }
    return (jsonDecode(res.body) as List)
        .map((e) => Note.fromJson(e))
        .toList();
  }

  Future<Note> createNote({
    required int categoryId,
    required String title,
    required String content,
  }) async {
    final res = await ApiService.post(
      '/notes',
      {'category_id': categoryId, 'title': title, 'content': content},
    );
    if (res.statusCode != 201) {
      throw NoteException('Gagal membuat catatan');
    }
    return Note.fromJson(jsonDecode(res.body));
  }

  Future<Note> updateNote({
    required int id,
    required int categoryId,
    required String title,
    required String content,
  }) async {
    final res = await ApiService.put(
      '/notes/$id',
      {'category_id': categoryId, 'title': title, 'content': content},
    );
    if (res.statusCode != 200) {
      throw NoteException('Gagal mengupdate catatan');
    }
    return Note.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteNote(int id) async {
    final res = await ApiService.delete('/notes/$id');
    if (res.statusCode != 200) {
      throw NoteException('Gagal menghapus catatan');
    }
  }
}

class NoteException implements Exception {
  final String message;
  NoteException(this.message);

  @override
  String toString() => message;
}
