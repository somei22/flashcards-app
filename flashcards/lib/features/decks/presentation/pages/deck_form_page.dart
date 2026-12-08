import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/deck.dart';
import '../cubit/decks_cubit.dart';

/// Создание ([deckId] == null) и редактирование колоды.
class DeckFormPage extends StatelessWidget {
  const DeckFormPage({super.key, this.deckId});

  final String? deckId;

  @override
  Widget build(BuildContext context) {
    final id = deckId;
    if (id == null) return const _DeckForm();

    return FutureBuilder<Deck>(
      future: context.read<DecksCubit>().getDeck(id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorView(message: errorMessage(snapshot.error!)),
          );
        }
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return _DeckForm(initial: snapshot.data);
      },
    );
  }
}

class _DeckForm extends StatefulWidget {
  const _DeckForm({this.initial});

  final Deck? initial;

  @override
  State<_DeckForm> createState() => _DeckFormState();
}

class _DeckFormState extends State<_DeckForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _description = TextEditingController(text: widget.initial?.description ?? '');
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(_refresh);
    _description.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _isEdit => widget.initial != null;

  bool get _dirty =>
      !_saved &&
      (_title.text != (widget.initial?.title ?? '') ||
          _description.text != (widget.initial?.description ?? ''));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final cubit = context.read<DecksCubit>();
    final error = _isEdit
        ? await cubit.update(
            id: widget.initial!.id,
            title: _title.text,
            description: _description.text,
          )
        : await cubit.create(title: _title.text, description: _description.text);
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      showMessage(context, error);
      return;
    }
    setState(() => _saved = true); // снимает защиту от выхода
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
          title: Text(_isEdit ? AppStrings.editDeck : AppStrings.newDeck),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _title,
                autofocus: !_isEdit,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: Validators.deckTitleMax,
                decoration: const InputDecoration(labelText: AppStrings.deckTitleLabel),
                validator: Validators.deckTitle,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                maxLength: Validators.deckDescriptionMax,
                decoration:
                    const InputDecoration(labelText: AppStrings.deckDescriptionLabel),
                validator: Validators.deckDescription,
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
