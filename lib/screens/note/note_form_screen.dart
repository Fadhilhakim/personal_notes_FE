import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/note.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/note/note_bloc.dart';
import '../../theme/app_theme.dart';

class NoteFormScreen extends StatefulWidget {
  const NoteFormScreen({super.key});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();

  Note? note;
  int? selectedCategoryId;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;

      note = ModalRoute.of(context)?.settings.arguments as Note?;

      if (note != null) {
        titleCtrl.text = note!.title;
        contentCtrl.text = note!.content;
      }

      context.read<CategoryBloc>().add(const CategoryFetchRequested());
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    contentCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (selectedCategoryId == null) return;
    if (titleCtrl.text.trim().isEmpty) return;

    final isEdit = note != null;

    if (isEdit) {
      context.read<NoteBloc>().add(
            NoteUpdateRequested(
              id: note!.id,
              categoryId: selectedCategoryId!,
              title: titleCtrl.text,
              content: contentCtrl.text,
            ),
          );
    } else {
      context.read<NoteBloc>().add(
            NoteCreateRequested(
              categoryId: selectedCategoryId!,
              title: titleCtrl.text,
              content: contentCtrl.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = note != null;

    return MultiBlocListener(
      listeners: [
        BlocListener<NoteBloc, NoteState>(
          listener: (context, state) {
            if (state.status == NoteStatus.success) {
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
        ),
        BlocListener<CategoryBloc, CategoryState>(
          listener: (context, state) {
            // Set default category when categories are loaded
            if (selectedCategoryId == null && state.categories.isNotEmpty) {
              setState(() {
                selectedCategoryId =
                    isEdit ? note!.categoryId : state.categories.first.id;
              });
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(isEdit ? 'Edit catatan' : 'Tambah catatan'),
        ),
        body: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, categoryState) {
            return BlocBuilder<NoteBloc, NoteState>(
              builder: (context, noteState) {
                final categories = categoryState.categories;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kategori', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      categories.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceGray,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Belum ada kategori. Buat kategori dulu.',
                                      style: AppTextStyles.bodySecondary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : DropdownButtonFormField<int>(
                              value: selectedCategoryId,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.textSecondary,
                              ),
                              style: AppTextStyles.body,
                              items: categories.map((c) {
                                return DropdownMenuItem<int>(
                                  value: c.id,
                                  child: Text(c.name),
                                );
                              }).toList(),
                              onChanged: (v) =>
                                  setState(() => selectedCategoryId = v),
                              decoration: appInputDecoration(label: ''),
                            ),

                      const SizedBox(height: 18),

                      const Text('Judul', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleCtrl,
                        style: AppTextStyles.body,
                        decoration: appInputDecoration(
                          label: '',
                          hint: 'Judul catatan',
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text('Isi catatan', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextField(
                        controller: contentCtrl,
                        maxLines: 8,
                        style: AppTextStyles.body,
                        decoration: appInputDecoration(
                          label: '',
                          hint: 'Tulis catatan kamu di sini...',
                        ),
                      ),

                      const SizedBox(height: 28),

                      GradientButton(
                        label: isEdit ? 'Update' : 'Simpan',
                        isLoading: noteState.isLoading,
                        onPressed: categories.isEmpty ? null : _submit,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
