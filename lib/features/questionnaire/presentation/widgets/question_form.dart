import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_primary_button.dart';
import '../../data/question_models.dart';
import '../../domain/answer_rules.dart';
import 'question_field.dart';

/// Hands the complete answers up; returns the server's per-question errors
/// (`''` = not tied to a question), or an empty map when it went through.
typedef AnswersSubmit =
    Future<Map<String, String>> Function(
      List<QuestionAnswer> answers,
      List<String> restrictQuestionIds,
    );

/// Every question of one stage, all mandatory, opening with the customer's
/// previous answers where there are any. On submit it checks each one,
/// marks every gap inline and scrolls to the first; a refusal from the
/// server is shown the same way.
class QuestionForm extends StatefulWidget {
  const QuestionForm({
    super.key,
    required this.questions,
    required this.header,
    required this.submitLabel,
    required this.onSubmit,
    this.secondary,
  });

  final List<Question> questions;
  final List<Widget> header;
  final String submitLabel;
  final AnswersSubmit onSubmit;

  /// Drawn under the submit button (AFTER_BOOKING's "Skip for now").
  final Widget? secondary;

  @override
  State<QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<QuestionForm> {
  /// Seeded once, when the form opens; from then on it is the customer's.
  late final _values = previousValues(widget.questions);
  final _keys = <String, GlobalKey>{};
  Map<String, String> _errors = const {};
  bool _busy = false;

  GlobalKey _keyFor(String id) => _keys.putIfAbsent(id, GlobalKey.new);

  void _change(String id, AnswerValue value) => setState(() {
    _values[id] = value;
    if (_errors.containsKey(id)) _errors = {..._errors}..remove(id);
  });

  void _scrollToFirstError() {
    final first = widget.questions.where((q) => _errors.containsKey(q.id));
    if (first.isEmpty) return;
    final ctx = _keyFor(first.first.id).currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 300),
      alignment: .1,
    );
  }

  Future<void> _submit() async {
    final errors = validateAnswers(widget.questions, _values);
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToFirstError(),
      );
      return;
    }

    setState(() => _busy = true);
    final refused = await widget.onSubmit(
      toAnswers(widget.questions, _values),
      restrictingQuestionIds(widget.questions, _values),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _errors = refused;
    });
    if (refused.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToFirstError(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final general = _errors[''];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, HFSpacing.lg),
      children: [
        ...widget.header,
        for (final (i, q) in widget.questions.indexed)
          QuestionField(
            key: _keyFor(q.id),
            number: i + 1,
            question: q,
            value: _values[q.id] ?? const AnswerValue(),
            error: _errors[q.id],
            onChanged: (v) => _change(q.id, v),
          ),
        if (general != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              general,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: HFFonts.body,
                fontSize: 10,
                color: HFColors.bookingCancelInk,
              ),
            ),
          ),
        const SizedBox(height: HFSpacing.sm),
        HFPrimaryButton(
          label: widget.submitLabel,
          busy: _busy,
          onPressed: _submit,
        ),
        ?widget.secondary,
      ],
    );
  }
}
