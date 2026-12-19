import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../domain/entities/support_ticket.dart';
import '../providers/support_providers.dart';
import '../widgets/support_widgets.dart';

part 'create_ticket_logic.dart';

/// Create New Support Ticket — Rush (4).
class CreateTicketPage extends ConsumerStatefulWidget {
  const CreateTicketPage({super.key});

  @override
  ConsumerState<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends _CreateTicketLogic {
  static const _maxDescription = 500;

  static const _ink = Color(0xFF101B16);
  static const _muted = Color(0xFF596173);
  static const _line = Color(0xFFD6DDD8);

  Widget _label(String text, {bool optional = false}) => Text.rich(
        TextSpan(
          text: text,
          style: const TextStyle(
            color: _ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          children: [
            if (optional)
              TextSpan(
                text: context.l10n.optionalLabel,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        ),
      );

  InputDecoration _input(String hint) => InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFFCFDFC),
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF737C8B), fontSize: 12),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        border: _border(_line),
        enabledBorder: _border(_line),
        focusedBorder: _border(AppColors.primary),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error),
      );

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c, width: 0.8),
      );

  Future<void> _pickType() async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<IssueType>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in IssueType.values)
              ListTile(
                leading: Icon(t.icon, color: AppColors.primary),
                title: Text(t.label(l10n)),
                trailing: t == _type
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(ctx, t),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _type = picked);
  }

  Widget _related(String label, String icon, bool selected, VoidCallback on) =>
      Expanded(
        child: Material(
          color: selected ? const Color(0xFFF2FAEF) : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: selected ? const Color(0xFF16751B) : _line,
              width: 0.8,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: on,
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  const SizedBox(width: 13),
                  SvgPicture.asset(icon, width: 21, height: 21),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SvgPicture.asset(
                    selected
                        ? 'assets/figma/radio_on.svg'
                        : 'assets/figma/radio_off.svg',
                    width: 14,
                    height: 14,
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
        ),
      );

  Future<void> _pickAttachment() async {
    try {
      final photo = await pickPhoto(context);
      if (photo != null && mounted) {
        setState(() => _attachmentPath = photo.path);
      }
    } on Object catch (_) {
      if (mounted) {
        context.showSnackBar(context.l10n.photoPickFailed, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFA),
      body: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/figma/t_waves.svg',
              fit: BoxFit.fill,
            ),
          ),
          Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                14,
                top + 8 < 40 ? 40 : top + 8,
                14,
                40,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go(RoutePaths.support),
                          child: SizedBox(
                            width: 34,
                            height: 34,
                            child: Center(
                              child: Transform.flip(
                                flipX: Directionality.of(context) ==
                                    TextDirection.rtl,
                                child: SvgPicture.asset(
                                  'assets/figma/t_back.svg',
                                  width: 19,
                                  height: 19,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          l10n.createNewTicket,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const FigmaHeaderActions(),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.createTicketHero,
                              style: const TextStyle(
                                color: Color(0xFF103A19),
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.createTicketHeroBody,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _HeadsetArt(),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _label(l10n.issueType),
                      const SizedBox(height: 8),
                      Material(
                        color: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: _line, width: 0.8),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: _pickType,
                          child: SizedBox(
                            height: 40,
                            child: Row(
                              children: [
                                const SizedBox(width: 13),
                                SvgPicture.asset(
                                  'assets/figma/t_box.svg',
                                  width: 21,
                                  height: 21,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _type.label(l10n),
                                    style: const TextStyle(
                                      color: _ink,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Transform.rotate(
                                  angle: 1.5708,
                                  child: SvgPicture.asset(
                                    'assets/figma/t_chev.svg',
                                    width: 15,
                                    height: 15,
                                  ),
                                ),
                                const SizedBox(width: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _label(l10n.relatedToLabel, optional: true),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _related(
                            l10n.relatedOrder,
                            'assets/figma/t_box.svg',
                            _relatedToOrder,
                            () => setState(() => _relatedToOrder = true),
                          ),
                          const SizedBox(width: 9),
                          _related(
                            l10n.relatedAccount,
                            'assets/figma/t_user.svg',
                            !_relatedToOrder,
                            () => setState(() => _relatedToOrder = false),
                          ),
                        ],
                      ),
                      if (_relatedToOrder) ...[
                        const SizedBox(height: 16),
                        _label(l10n.orderNumberShort, optional: true),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _orderId,
                          cursorColor: AppColors.primary,
                          style: const TextStyle(color: _ink, fontSize: 12),
                          decoration: _input(l10n.orderNumberHintShort)
                              .copyWith(
                            prefixIcon: const Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: 11,
                                end: 6,
                              ),
                              child: Text(
                                '#',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            prefixIconConstraints:
                                const BoxConstraints(minWidth: 0),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _label(l10n.describeTheIssue),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _description,
                        cursorColor: AppColors.primary,
                        style: const TextStyle(color: _ink, fontSize: 12),
                        minLines: 4,
                        maxLines: 6,
                        maxLength: _maxDescription,
                        onChanged: (_) => setState(() {}),
                        validator: (v) => (v == null || v.trim().length < 8)
                            ? l10n.fieldRequired
                            : null,
                        decoration: _input(l10n.describeIssueFigma).copyWith(
                          hintStyle: const TextStyle(
                            color: Color(0xFF737C8B),
                            fontSize: 11.5,
                          ),
                          counterText:
                              '${_description.text.length} / $_maxDescription',
                          counterStyle: const TextStyle(
                            color: _muted,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _label(l10n.attachmentsLabel, optional: true),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _pickAttachment,
                        child: CustomPaint(
                          foregroundPainter: _DashedRRect(),
                          child: SizedBox(
                            height: 82,
                            child: _attachmentPath != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      File(_attachmentPath!),
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        'assets/figma/t_addphoto.svg',
                                        width: 24,
                                        height: 24,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        l10n.uploadPhotosOrFiles,
                                        style: const TextStyle(
                                          color: Color(0xFF103A19),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        l10n.uploadFileTypesHint,
                                        style: const TextStyle(
                                          color: _muted,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 42,
                        child: FilledButton(
                          onPressed: _saving ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/figma/t_send.svg',
                                      width: 20,
                                      height: 20,
                                    ),
                                    const SizedBox(width: 11),
                                    Text(
                                      l10n.submitTicket,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontFamilyFallback: ['Tajawal'],
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma headset illustration (373:4052): 106×106 crop.
class _HeadsetArt extends StatelessWidget {
  const _HeadsetArt();

  @override
  Widget build(BuildContext context) {
    const s = 106.0;
    return ClipRect(
      child: SizedBox(
        width: s,
        height: s,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -0.3333 * s,
              top: -0.157 * s,
              width: 1.6508 * s,
              height: 1.3298 * s,
              child: Image.asset(
                'assets/figma/t_headset.png',
                fit: BoxFit.fill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB9C4BE)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      );
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
