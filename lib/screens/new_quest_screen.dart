import 'package:material_ui/material_ui.dart';

import '../models/difficulty.dart';
import '../models/quest.dart';

class NewQuestScreen extends StatefulWidget {
  const NewQuestScreen(
      {super.key,
      this.initial,
      required this.durations,
      required this.onSave,
      required this.onSaved});

  final List<int> durations;
  final Quest? initial;
  final Future<void> Function(Quest) onSave;
  final VoidCallback onSaved;

  @override
  State<NewQuestScreen> createState() => _NewQuestScreenState();
}

class _NewQuestScreenState extends State<NewQuestScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _subject = TextEditingController(text: widget.initial?.subject);
  late final _id = widget.initial?.id ?? newRecordId();
  late Difficulty _difficulty = widget.initial?.difficulty ?? Difficulty.easy;
  late int _minutes = widget.initial?.minutes ?? widget.durations.first;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.onSave(Quest(
        id: _id,
        title: _title.text.trim(),
        subject: _subject.text.trim(),
        difficulty: _difficulty,
        minutes: _minutes,
      ));
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }
    if (mounted) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.initial == null ? 'New Quest' : 'Edit quest')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _title,
                          enabled: !_saving,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                              labelText: 'Quest title',
                              hintText: 'Review chapter 3',
                              errorMaxLines: 3),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a quest title.';
                            }
                            if (value.characters.length > 80) {
                              return 'Use 80 characters or fewer.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _subject,
                          enabled: !_saving,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                              labelText: 'Subject', hintText: 'Biology'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Enter a subject.'
                                  : null,
                        ),
                        const SizedBox(height: 28),
                        Text('Difficulty', style: heading),
                        const SizedBox(height: 8),
                        Wrap(spacing: 10, runSpacing: 6, children: [
                          for (final difficulty in Difficulty.values)
                            ChoiceChip(
                                label: Text(difficulty.label),
                                selected: difficulty == _difficulty,
                                onSelected: _saving
                                    ? null
                                    : (_) => setState(
                                        () => _difficulty = difficulty)),
                        ]),
                        const SizedBox(height: 24),
                        Text('Duration', style: heading),
                        const SizedBox(height: 8),
                        Wrap(spacing: 10, runSpacing: 6, children: [
                          for (final minutes in widget.durations)
                            ChoiceChip(
                                label: Text('$minutes min'),
                                selected: minutes == _minutes,
                                onSelected: _saving
                                    ? null
                                    : (_) =>
                                        setState(() => _minutes = minutes)),
                        ]),
                        const SizedBox(height: 32),
                        if (_saveFailed)
                          Text('Could not save your quest. Try again.',
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error)),
                        FilledButton(
                            onPressed: _saving ? null : _submit,
                            child: Text(_saving ? 'Saving…' : 'Save quest')),
                      ])),
            ),
          ),
        ),
      ),
    );
  }
}
