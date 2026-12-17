/// Version rules and store links the dashboard sets for this app.
class AppVersionRules {
  const AppVersionRules({
    this.latestVersion,
    this.minVersion,
    this.androidUrl,
    this.iosUrl,
  });

  factory AppVersionRules.fromJson(Map<String, dynamic> json) {
    String? s(Object? v) {
      final t = v?.toString().trim() ?? '';
      return t.isEmpty ? null : t;
    }

    return AppVersionRules(
      latestVersion: s(json['latest_version']),
      minVersion: s(json['min_version']),
      androidUrl: s(json['android_url']),
      iosUrl: s(json['ios_url']),
    );
  }

  final String? latestVersion;
  final String? minVersion;
  final String? androidUrl;
  final String? iosUrl;
}

/// What the app must do for the installed version.
enum UpdateDecision { none, suggested, required }

/// Compares dotted versions like `2.4.0`; missing parts count as 0.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v
      .split('+')
      .first
      .split('.')
      .map((p) => int.tryParse(p.trim()) ?? 0)
      .toList();
  final x = parts(a);
  final y = parts(b);
  final n = x.length > y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

UpdateDecision decideUpdate(String installed, AppVersionRules rules) {
  final min = rules.minVersion;
  if (min != null && compareVersions(installed, min) < 0) {
    return UpdateDecision.required;
  }
  final latest = rules.latestVersion;
  if (latest != null && compareVersions(installed, latest) < 0) {
    return UpdateDecision.suggested;
  }
  return UpdateDecision.none;
}
