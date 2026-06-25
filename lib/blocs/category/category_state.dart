part of 'category_bloc.dart';

enum CategoryStatus {
  initial,
  loading,
  success,
  failure,
}

class CategoryState extends Equatable {
  final CategoryStatus status;
  final List<Category> categories;
  final String? errorMessage;
  final String? successMessage;

  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.errorMessage,
    this.successMessage,
  });

  CategoryState copyWith({
    CategoryStatus? status,
    List<Category>? categories,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  bool get isLoading => status == CategoryStatus.loading;
  bool get isEmpty => categories.isEmpty;
  bool get hasError => errorMessage != null;

  @override
  List<Object?> get props =>
      [status, categories, errorMessage, successMessage];
}
