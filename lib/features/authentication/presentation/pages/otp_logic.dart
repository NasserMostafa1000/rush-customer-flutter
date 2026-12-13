part of 'otp_page.dart';

class _Box extends StatelessWidget {
  const _Box({required this.char, required this.active, required this.error});

  final String char;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error
        ? AppColors.error
        : active
            ? AppColors.primary
            : char.isNotEmpty
                ? AppColors.primary
                : AppColors.grey200;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color,
          width: active || char.isNotEmpty ? 2 : 1.2,
        ),
      ),
      child: Text(
        char.isEmpty && active ? '—' : char,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: char.isEmpty && active
                  ? AppColors.primary
                  : AppColors.grey900,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// SMS code sending and verification behind the OTP page.
abstract class _OtpLogic extends ConsumerState<OtpPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = 60;
  bool _loading = false;
  bool _sending = false;
  String? _error;
  String? _verificationId;
  int? _resendToken;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.requestFocus();
      _sendCode();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) t.cancel();
      if (mounted) setState(() => _seconds = (_seconds - 1).clamp(0, 99));
    });
  }

  String get _timerLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _sendCode() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.args.phone,
        forceResendingToken: _resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          await _finishWithCredential(credential);
        },
        verificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _error = e.message ?? e.code;
          });
        },
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _sending = false;
            _verificationId = verificationId;
            _resendToken = resendToken;
          });
          _startTimer();
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (!mounted) return;
          setState(() => _verificationId = verificationId);
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _verify() async {
    final code = _controller.text.trim();
    final verificationId = _verificationId;
    if (code.length != 6 || verificationId == null) {
      setState(() => _error = context.l10n.invalidOtp);
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    await _finishWithCredential(credential);
  }

  Future<void> _finishWithCredential(PhoneAuthCredential credential) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await result.user?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Missing Firebase ID token');
      }

      final args = widget.args;
      final repo = ref.read(authRepositoryProvider);
      final googleToken = args.googleToken;
      final sessionResult = googleToken != null
          ? await repo.login(
              provider: AuthProvider.google,
              phone: args.phone,
              socialToken: googleToken,
              otpToken: idToken,
              userType: args.userType.name,
              inviteCode: args.inviteCode,
            )
          : args.isRegister
              ? await repo.register(
                  provider: AuthProvider.phone,
                  name: args.name.isEmpty ? 'Rush User' : args.name,
                  phone: args.phone,
                  socialToken: idToken,
                  userType: args.userType,
                  inviteCode: args.inviteCode,
                  licenseNumber: args.licenseNumber,
                  licensePhotoPath: args.licensePhotoPath,
                  preferredLanguage: ref.read(localeProvider).languageCode,
                )
              : await repo.login(
                  provider: AuthProvider.phone,
                  phone: args.phone,
                  socialToken: idToken,
                  userType: args.userType.name,
                );
      if (!mounted) return;

      var outcome = sessionResult;
      final alreadyExists = outcome.fold(
        (failure) =>
            failure.code == 'account_exists' ||
            failure.message.toLowerCase().contains('already exists'),
        (_) => false,
      );
      if (args.isRegister && alreadyExists) {
        outcome = await repo.login(
          provider: AuthProvider.phone,
          phone: args.phone,
          socialToken: idToken,
          userType: args.userType.name,
        );
        if (!mounted) return;
      }

      outcome.fold(
        (failure) => setState(() {
          _loading = false;
          _error = authFailureText(context.l10n, failure);
        }),
        (session) {
          if (sessionIsDriver(session)) {
            setState(() {
              _loading = false;
              _error = context.l10n.driverAccountUseDriverApp;
            });
            return;
          }
          ref.read(authControllerProvider.notifier).signIn(session);
          context.go(RoutePaths.home);
        },
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message ?? e.code;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }
}
