part of 'note_bloc.dart';

enum NoteStatus {
  initial,
  loading,
  success,
  failure,
}

class NoteState extends Equatable {
  final NoteStatus status;
  final List<Note> notes;
  final String? errorMessage;
  final String? successMessage;

  const NoteState({
    this.status = NoteStatus.initial,
    this.notes = const [],
    this.errorMessage,
    this.successMessage,
  });

  NoteState copyWith({
    NoteStatus? status,
    List<Note>? notes,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return NoteState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  bool get isLoading => status == NoteStatus.loading;
  bool get isEmpty => notes.isEmpty;
  bool get hasError => errorMessage != null;
  List<Note> get recentNotes => notes.take(3).toList();

  @override
  List<Object?> get props => [status, notes, errorMessage, successMessage];
}
