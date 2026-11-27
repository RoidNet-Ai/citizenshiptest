import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../store/app_store.dart';
import '../theme/app_theme.dart';

/// "My answer: (capital)" for the one civics question whose correct answer
/// is stable and state-specific ('What is the capital of your state?',
/// 2008 #44 / 2025 #62). Officials change, so the other state questions
/// stay generic and point to the officials page; the capital comes from
/// the bundled states data, which USCIS treats as stable.
class StateCapitalChip extends ConsumerWidget {
  const StateCapitalChip({super.key, required this.question, this.dark = false});

  final Question question;

  /// White-on-seed styling for the flashcard back.
  final bool dark;

  static bool isCapitalQuestion(Question q) =>
      q.text.toLowerCase().contains('capital of your state');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isCapitalQuestion(question)) return const SizedBox.shrink();
    final code = ref.watch(appProvider).stateCode;
    if (code.isEmpty) return const SizedBox.shrink();
    final states = ref.watch(statesProvider).asData?.value;
    if (states == null) return const SizedBox.shrink();
    UsState? mine;
    for (final s in states) {
      if (s.code == code) {
        mine = s;
        break;
      }
    }
    if (mine == null) return const SizedBox.shrink();
    final color = dark ? Colors.white : AppColors.successOf(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8),
      child: Row(
        mainAxisAlignment:
            dark ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Icon(Icons.location_city, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${S.myAnswer}: ${mine.capital}',
              textAlign: dark ? TextAlign.center : TextAlign.start,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
