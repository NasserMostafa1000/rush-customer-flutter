import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/network/dio_client.dart';

/// Opens the printable receipt (logo, payer, payment status) in the browser,
/// where it can be saved as PDF or shared.
Future<void> openOrderReceipt(
  BuildContext context,
  WidgetRef ref,
  String orderId,
) async {
  try {
    final res = await ref
        .read(dioProvider)
        .get<Map<String, dynamic>>(ApiConstants.orderReceipt(orderId));
    final data = res.data ?? const {};
    final receipt =
        (data['receipt'] ?? (data['data'] as Map?)?['receipt']) as Map?;
    final url = (receipt?['download'] as Map?)?['url'] as String?;
    if (url == null) throw StateError('no url');
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) context.showSnackBar(context.l10n.errorGeneric);
  }
}

