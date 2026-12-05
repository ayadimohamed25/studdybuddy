import 'package:flutter/material.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/subject.dart';
import '../../domain/validation/subject_rules.dart';

/// What the sheet returns: the trimmed name is applied by the use case.
typedef SubjectFormResult = ({String name, int colorValue});

/// Bottom sheet to create a subject (name + color) or rename one (name only).
class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({super.key, this.initial});

  /// The subject being renamed, or `null` to create one.
  final Subject? initial;

  static Future<SubjectFormResult?> show(
    BuildContext context, {
    Subject? initial,
  }) {
    return showModalBottomSheet<SubjectFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SubjectFormSheet(initial: initial),
    );
  }

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name,
  );
  late int _colorValue =
      widget.initial?.colorValue ?? SubjectRules.palette.first;
  String? _nameError;

  bool get _isRename => widget.initial != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final error = SubjectRules.name(_name.text);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }
    Navigator.pop<SubjectFormResult>(context, (
      name: _name.text,
      colorValue: _colorValue,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isRename ? 'Rename subject' : 'New subject',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: SubjectRules.maxNameLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Name',
              errorText: _nameError,
            ),
          ),
          if (!_isRename) ...[
            const SizedBox(height: 8),
            Text('Color', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (index, color) in SubjectRules.palette.indexed)
                  _ColorSwatch(
                    color: Color(color),
                    label: _colorNames[index],
                    selected: color == _colorValue,
                    onTap: () => setState(() => _colorValue = color),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            label: _isRename ? 'Save' : 'Create',
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Screen-reader names, in the order of [SubjectRules.palette].
const List<String> _colorNames = [
  'Sage',
  'Terracotta',
  'Periwinkle',
  'Mustard',
  'Teal',
  'Plum',
  'Rose',
  'Indigo',
];

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(Icons.check, color: Colors.white, size: 22)
              : null,
        ),
      ),
    );
  }
}
