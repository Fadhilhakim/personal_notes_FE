import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/note.dart';
import '../../repositories/note_repository.dart';

part 'note_event.dart';
part 'note_state.dart';

class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final NoteRepository _noteRepository;

  NoteBloc({NoteRepository? noteRepository})
      : _noteRepository = noteRepository ?? NoteRepository(),
        super(const NoteState()) {
    on<NoteFetchRequested>(_onFetchRequested);
    on<NoteCreateRequested>(_onCreateRequested);
    on<NoteUpdateRequested>(_onUpdateRequested);
    on<NoteDeleteRequested>(_onDeleteRequested);
  }

  Future<void> _onFetchRequested(
    NoteFetchRequested event,
    Emitter<NoteState> emit,
  ) async {
    emit(state.copyWith(status: NoteStatus.loading, clearError: true));

    try {
      final notes = await _noteRepository.getNotes();
      emit(state.copyWith(
        status: NoteStatus.success,
        notes: notes,
      ));
    } on NoteException catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: 'Gagal memuat catatan',
      ));
    }
  }

  Future<void> _onCreateRequested(
    NoteCreateRequested event,
    Emitter<NoteState> emit,
  ) async {
    emit(state.copyWith(status: NoteStatus.loading, clearError: true));

    try {
      final newNote = await _noteRepository.createNote(
        categoryId: event.categoryId,
        title: event.title,
        content: event.content,
      );
      final updatedNotes = [...state.notes, newNote];
      emit(state.copyWith(
        status: NoteStatus.success,
        notes: updatedNotes,
        successMessage: 'Catatan berhasil dibuat',
      ));
    } on NoteException catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: 'Gagal membuat catatan',
      ));
    }
  }

  Future<void> _onUpdateRequested(
    NoteUpdateRequested event,
    Emitter<NoteState> emit,
  ) async {
    emit(state.copyWith(status: NoteStatus.loading, clearError: true));

    try {
      final updatedNote = await _noteRepository.updateNote(
        id: event.id,
        categoryId: event.categoryId,
        title: event.title,
        content: event.content,
      );
      final updatedNotes = state.notes.map((n) {
        return n.id == event.id ? updatedNote : n;
      }).toList();
      emit(state.copyWith(
        status: NoteStatus.success,
        notes: updatedNotes,
        successMessage: 'Catatan berhasil diupdate',
      ));
    } on NoteException catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: 'Gagal mengupdate catatan',
      ));
    }
  }

  Future<void> _onDeleteRequested(
    NoteDeleteRequested event,
    Emitter<NoteState> emit,
  ) async {
    emit(state.copyWith(status: NoteStatus.loading, clearError: true));

    try {
      await _noteRepository.deleteNote(event.id);
      final updatedNotes = state.notes.where((n) => n.id != event.id).toList();
      emit(state.copyWith(
        status: NoteStatus.success,
        notes: updatedNotes,
        successMessage: 'Catatan berhasil dihapus',
      ));
    } on NoteException catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NoteStatus.failure,
        errorMessage: 'Gagal menghapus catatan',
      ));
    }
  }
}
