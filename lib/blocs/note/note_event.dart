part of 'note_bloc.dart';

abstract class NoteEvent extends Equatable {
  const NoteEvent();

  @override
  List<Object?> get props => [];
}

class NoteFetchRequested extends NoteEvent {
  const NoteFetchRequested();
}

class NoteCreateRequested extends NoteEvent {
  final int categoryId;
  final String title;
  final String content;

  const NoteCreateRequested({
    required this.categoryId,
    required this.title,
    required this.content,
  });

  @override
  List<Object?> get props => [categoryId, title, content];
}

class NoteUpdateRequested extends NoteEvent {
  final int id;
  final int categoryId;
  final String title;
  final String content;

  const NoteUpdateRequested({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.content,
  });

  @override
  List<Object?> get props => [id, categoryId, title, content];
}

class NoteDeleteRequested extends NoteEvent {
  final int id;

  const NoteDeleteRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
