import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/memory_cache_provider.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/json_utils.dart';

class LegalSection extends Equatable {
  const LegalSection({required this.title, required this.body});

  final String title;
  final String body;

  factory LegalSection.fromJson(Map<String, dynamic> json) => LegalSection(
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
      );

  @override
  List<Object?> get props => [title, body];
}

class LegalLocaleContent extends Equatable {
  const LegalLocaleContent({
    required this.title,
    required this.noticeLabel,
    required this.notice,
    required this.sections,
    required this.footerTitle,
    required this.footerTagline,
  });

  final String title;
  final String noticeLabel;
  final String notice;
  final List<LegalSection> sections;
  final String footerTitle;
  final String footerTagline;

  factory LegalLocaleContent.fromJson(Map<String, dynamic> json) {
    final sections = Json.asMapList(json['sections'])
        .map(LegalSection.fromJson)
        .where((LegalSection s) => s.title.isNotEmpty || s.body.isNotEmpty)
        .toList();
    return LegalLocaleContent(
      title: (json['title'] ?? '').toString(),
      noticeLabel: (json['notice_label'] ?? '').toString(),
      notice: (json['notice'] ?? '').toString(),
      sections: sections,
      footerTitle: (json['footer_title'] ?? '').toString(),
      footerTagline: (json['footer_tagline'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props =>
      [title, noticeLabel, notice, sections, footerTitle, footerTagline];
}

class LegalDocument extends Equatable {
  const LegalDocument({
    required this.audience,
    required this.doc,
    required this.locales,
  });

  final String audience;
  final String doc;
  final Map<String, LegalLocaleContent> locales;

  LegalLocaleContent forLanguage(String languageCode) {
    return locales[languageCode] ??
        locales['en'] ??
        const LegalLocaleContent(
          title: '',
          noticeLabel: '',
          notice: '',
          sections: [],
          footerTitle: '',
          footerTagline: '',
        );
  }

  factory LegalDocument.fromJson(Map<String, dynamic> json) {
    final localesRaw = Json.asMap(json['locales']);
    final locales = <String, LegalLocaleContent>{};
    for (final entry in localesRaw.entries) {
      locales[entry.key] = LegalLocaleContent.fromJson(Json.asMap(entry.value));
    }
    return LegalDocument(
      audience: (json['audience'] ?? '').toString(),
      doc: (json['doc'] ?? '').toString(),
      locales: locales,
    );
  }

  @override
  List<Object?> get props => [audience, doc, locales];
}

class LegalDocQuery extends Equatable {
  const LegalDocQuery({required this.audience, required this.doc});

  final String audience;
  final String doc;

  @override
  List<Object?> get props => [audience, doc];
}

final legalDocumentProvider =
    FutureProvider.family<LegalDocument, LegalDocQuery>((ref, query) async {
  final mem = ref.watch(memoryCacheProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final memKey = 'legal:${query.audience}:${query.doc}';
  final hit = mem.get<LegalDocument>(memKey);
  if (hit != null) return hit;

  final diskKey = 'legal_doc:${query.audience}:${query.doc}';
  final raw = prefs.getString(diskKey);
  final exp = prefs.getInt('$diskKey:exp');
  if (raw != null &&
      exp != null &&
      DateTime.now().millisecondsSinceEpoch <= exp) {
    try {
      final doc =
          LegalDocument.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      mem.put(memKey, doc, ttl: const Duration(minutes: 30));
      return doc;
    } catch (_) {}
  }

  final res = await ref.watch(dioProvider).get<Map<String, dynamic>>(
        ApiConstants.legal(query.audience, query.doc),
      );
  final body = res.data ?? const <String, dynamic>{};
  final payload = body['legal'] ?? body;
  final doc = LegalDocument.fromJson(Json.asMap(payload));
  mem.put(memKey, doc, ttl: const Duration(minutes: 30));
  await prefs.setString(diskKey, jsonEncode(payload));
  await prefs.setInt(
    '$diskKey:exp',
    DateTime.now().add(const Duration(hours: 6)).millisecondsSinceEpoch,
  );
  return doc;
});
