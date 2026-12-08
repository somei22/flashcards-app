import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/flashcard.dart';
import '../cubit/flashcards_cubit.dart';

/// Создание ([cardId] == null) и редактирование карточки.
class CardFormPage extends StatelessWidget {
  const CardFormPage({super.key, required this.deckId, this.cardId});

  final String deckId;
  final String? cardId;

  @override
  Widget build(BuildContext context) {
    final id = cardId;
    if (id == null) return _CardForm(deckId: deckId);

    final card = context.read<FlashcardsCubit>().findCard(deckId, id);
    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: AppStrings.errCardNotFound,
          actionLabel: AppStrings.toHome,
          onAction: () => context.go('/'),
        ),
      );
    }
    return _CardForm(deckId: deckId, initial: card);
  }
}

class _CardForm extends StatefulWidget {
  const _CardForm({required this.deckId, this.initial});

  final String deckId;
  final Flashcard? initial;

  @override
  State<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<_CardForm> {
  final _formKey = GlobalKey<FormState>();
  late final _front = TextEditingController(text: widget.initial?.front ?? '');
  late final _back = TextEditingController(text: widget.initial?.back ?? '');
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _front.addListener(_refresh);
    _back.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    super.dispose();
  }

  bool get _isEdit => widget.initial != null;

  bool get _dirty =>
      !_saved &&
      (_front.text != (widget.initial?.front ?? '') ||
          _back.text != (widget.initial?.back ?? ''));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final cubit = context.read<FlashcardsCubit>();
    final error = _isEdit
        ? await cubit.update(
            deckId: widget.deckId,
            cardId: widget.initial!.id,
            front: _front.text,
            back: _back.text,
          )
        : await cubit.create(
            deckId: widget.deckId,
            front: _front.text,
            back: _back.text,
          );
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      showMessage(context, error);
      return;
    }
    setState(() => _saved = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesGuard(
      hasChanges: _dirty,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? AppStrings.editCard : AppStrings.newCard),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _front,
                autofocus: !_isEdit,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 8,
                maxLength: Validators.cardSideMax,
                decoration: const InputDecoration(
                  labelText: AppStrings.frontLabel,
                  alignLabelWithHint: true,
                ),
                validator: Validators.cardSide,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _back,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 8,
                maxLength: Validators.cardSideMax,
                decoration: const InputDecoration(
                  labelText: AppStrings.backLabel,
                  alignLabelWithHint: true,
                ),
                validator: Validators.cardSide,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text(AppStrings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
