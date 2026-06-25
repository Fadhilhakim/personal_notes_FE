import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/category.dart';
import '../../blocs/category/category_bloc.dart';
import '../../theme/app_theme.dart';

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({super.key});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  Category? category;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      category = ModalRoute.of(context)?.settings.arguments as Category?;
      if (category != null) {
        nameCtrl.text = category!.name;
        descCtrl.text = category!.description ?? '';
      }
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (nameCtrl.text.trim().isEmpty) return;

    final isEdit = category != null;

    if (isEdit) {
      context.read<CategoryBloc>().add(
            CategoryUpdateRequested(
              id: category!.id,
              name: nameCtrl.text,
              description: descCtrl.text,
            ),
          );
    } else {
      context.read<CategoryBloc>().add(
            CategoryCreateRequested(
              name: nameCtrl.text,
              description: descCtrl.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = category != null;

    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state.status == CategoryStatus.success) {
          Navigator.pop(context);
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(isEdit ? 'Edit kategori' : 'Tambah kategori'),
        ),
        body: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryPurple.withOpacity(0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.folder_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),

                  const Text('Nama kategori', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    style: AppTextStyles.body,
                    decoration: appInputDecoration(
                      label: '',
                      hint: 'Contoh: Pekerjaan',
                      prefixIcon: const Icon(
                        Icons.folder_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text('Deskripsi', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    maxLines: 4,
                    style: AppTextStyles.body,
                    decoration: appInputDecoration(
                      label: '',
                      hint: 'Deskripsi singkat (opsional)',
                    ),
                  ),

                  const SizedBox(height: 28),

                  GradientButton(
                    label: isEdit ? 'Update' : 'Simpan',
                    isLoading: state.isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
