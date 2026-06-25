import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/category.dart';
import '../../repositories/category_repository.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository _categoryRepository;

  CategoryBloc({CategoryRepository? categoryRepository})
      : _categoryRepository = categoryRepository ?? CategoryRepository(),
        super(const CategoryState()) {
    on<CategoryFetchRequested>(_onFetchRequested);
    on<CategoryCreateRequested>(_onCreateRequested);
    on<CategoryUpdateRequested>(_onUpdateRequested);
    on<CategoryDeleteRequested>(_onDeleteRequested);
  }

  Future<void> _onFetchRequested(
    CategoryFetchRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading, clearError: true));

    try {
      final categories = await _categoryRepository.getCategories();
      emit(state.copyWith(
        status: CategoryStatus.success,
        categories: categories,
      ));
    } on CategoryException catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: 'Gagal memuat kategori',
      ));
    }
  }

  Future<void> _onCreateRequested(
    CategoryCreateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading, clearError: true));

    try {
      final newCategory = await _categoryRepository.createCategory(
        event.name,
        event.description,
      );
      final updatedCategories = [...state.categories, newCategory];
      emit(state.copyWith(
        status: CategoryStatus.success,
        categories: updatedCategories,
        successMessage: 'Kategori berhasil dibuat',
      ));
    } on CategoryException catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: 'Gagal membuat kategori',
      ));
    }
  }

  Future<void> _onUpdateRequested(
    CategoryUpdateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading, clearError: true));

    try {
      final updatedCategory = await _categoryRepository.updateCategory(
        event.id,
        event.name,
        event.description,
      );
      final updatedCategories = state.categories.map((c) {
        return c.id == event.id ? updatedCategory : c;
      }).toList();
      emit(state.copyWith(
        status: CategoryStatus.success,
        categories: updatedCategories,
        successMessage: 'Kategori berhasil diupdate',
      ));
    } on CategoryException catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: 'Gagal mengupdate kategori',
      ));
    }
  }

  Future<void> _onDeleteRequested(
    CategoryDeleteRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading, clearError: true));

    try {
      await _categoryRepository.deleteCategory(event.id);
      final updatedCategories =
          state.categories.where((c) => c.id != event.id).toList();
      emit(state.copyWith(
        status: CategoryStatus.success,
        categories: updatedCategories,
        successMessage: 'Kategori berhasil dihapus',
      ));
    } on CategoryException catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: 'Gagal menghapus kategori',
      ));
    }
  }
}
