import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/assistant_client.dart';

class _Msg {
  _Msg({required this.mine, this.text = ''});

  final bool mine;
  String text;
  bool failed = false;
  Map<String, dynamic>? confirm;
  bool answered = false;
}

/// Rush AI assistant (D-INDEX): answers about the customer's own orders,
/// tracking, prices and addresses, in Arabic or English.
class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  String? _conversationId;
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send({String? text, Map<String, dynamic>? confirmation}) async {
    if (_busy) return;
    final message = text?.trim();
    if ((message == null || message.isEmpty) && confirmation == null) return;
    final reply = _Msg(mine: false);
    setState(() {
      _busy = true;
      if (message != null && message.isNotEmpty) {
        _msgs.add(_Msg(mine: true, text: message));
      }
      _msgs.add(reply);
    });
    _input.clear();
    _toEnd();

    final client = AssistantClient(ref.read(dioProvider));
    try {
      await for (final e in client.send(
        message: message,
        conversationId: _conversationId,
        confirmation: confirmation,
      )) {
        if (!mounted) return;
        setState(() {
          switch (e.name) {
            case 'text':
              reply.text += (e.data['delta'] ?? '').toString();
            case 'confirmation_required':
              reply.confirm = e.data;
            case 'done':
              _conversationId =
                  (e.data['conversationId'] as String?) ?? _conversationId;
              final full = e.data['reply'];
              if (full is String && full.isNotEmpty) reply.text = full;
              final pending = e.data['confirmation'];
              if (e.data['status'] == 'waiting_for_confirmation' &&
                  pending is Map<String, dynamic>) {
                reply.confirm = pending;
              }
            case 'error':
              reply.text = (e.data['detail'] ?? '').toString();
              reply.failed = true;
          }
        });
        _toEnd();
      }
    } on DioException catch (_) {
      if (mounted) {
        setState(() {
          reply.text = context.l10n.assistantError;
          reply.failed = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          if (reply.text.isEmpty && reply.confirm == null) {
            reply.text = context.l10n.assistantError;
            reply.failed = true;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F3),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'AI',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(l10n.assistantTitle),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _msgs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.assistantWelcome,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.grey600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: _msgs.length,
                    itemBuilder: (context, i) => _bubble(_msgs[i]),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (v) => _send(text: v),
                      decoration: InputDecoration(
                        hintText: l10n.assistantHint,
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: AppColors.grey200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: AppColors.grey200),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    onPressed: _busy ? null : () => _send(text: _input.text),
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(_Msg m) {
    final l10n = context.l10n;
    final confirm = m.confirm;
    return Align(
      alignment: m.mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        decoration: BoxDecoration(
          color: m.mine ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: m.mine ? null : Border.all(color: AppColors.grey200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (m.text.isEmpty && confirm == null)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (m.text.isNotEmpty)
              SelectableText(
                m.text,
                style: TextStyle(
                  color: m.mine
                      ? AppColors.white
                      : m.failed
                          ? AppColors.error
                          : AppColors.grey900,
                  height: 1.4,
                ),
              ),
            if (confirm != null) ...[
              const SizedBox(height: 10),
              Text(
                l10n.assistantConfirm,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (m.answered)
                const Icon(Icons.check_rounded, color: AppColors.primary)
              else
                Row(
                  children: [
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () {
                              setState(() => m.answered = true);
                              _send(
                                confirmation: {
                                  'id': confirm['id'],
                                  'accept': true,
                                },
                              );
                            },
                      child: Text(l10n.confirm),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () {
                              setState(() => m.answered = true);
                              _send(
                                confirmation: {
                                  'id': confirm['id'],
                                  'accept': false,
                                },
                              );
                            },
                      child: Text(l10n.cancel),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
