import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// All Arabic shown in the app must be formal (Emirati MSA), never Egyptian.
const _words = [
  'مفيش', 'دلوقتي', 'عشان', 'علشان', 'بتاع', 'بتاعك', 'إحنا', 'احنا', 'عايز',
  'عاوز', 'عايزني', 'ازاي', 'إزاي', 'كده', 'ده', 'اللي', 'لسه', 'مش', 'خلّص',
  'كمّل', 'اتضاف', 'اتوافق', 'ييجي', 'مستني', 'مين', 'إيه', 'شوف', 'هتدفع',
  'هيدفع', 'هيتحرك', 'هيظهر', 'تاني', 'جه', 'خلّينا', 'يلا', 'بنتواصل',
  'متقفلش', 'ماكملش', 'أونلاين', 'أوفلاين', 'كاش', 'بقشيش',
];

void main() {
  test('Arabic texts have no Egyptian dialect', () {
    const letters = r'\u0621-\u064A\u0640-\u0652';
    final re = RegExp(
      '(?<![$letters])(${_words.join('|')})(?![$letters])',
      unicode: true,
    );
    final files = [
      File('lib/core/localization/l10n/app_ar.arb'),
      if (File('lib/core/localization/tr.dart').existsSync())
        File('lib/core/localization/tr.dart'),
      ...Directory('lib/features')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart')),
    ];
    final hits = <String>[];
    for (final f in files) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        // Matching an old server message to recognise it is allowed.
        if (line.trimLeft().startsWith('//') || line.contains('.contains(')) {
          continue;
        }
        final m = re.firstMatch(line);
        if (m != null) hits.add('${f.path}:${i + 1} [${m.group(1)}]');
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}
