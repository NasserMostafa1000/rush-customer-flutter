import 'package:flutter_test/flutter_test.dart';
import 'package:rush/features/app_update/domain/entities/app_version_rules.dart';

void main() {
  test('compares dotted versions', () {
    expect(compareVersions('2.4.0', '2.4'), 0);
    expect(compareVersions('2.10.0', '2.9.9'), 1);
    expect(compareVersions('1.0.0+5', '1.0.1'), -1);
  });

  test('decides required, suggested or none', () {
    const rules = AppVersionRules(latestVersion: '2.5.0', minVersion: '2.4.0');
    expect(decideUpdate('2.3.9', rules), UpdateDecision.required);
    expect(decideUpdate('2.4.0', rules), UpdateDecision.suggested);
    expect(decideUpdate('2.5.0', rules), UpdateDecision.none);
    expect(decideUpdate('1.0.0', const AppVersionRules()), UpdateDecision.none);
  });
}
