
import 'package:flutter/material.dart';

class RoleLoginLayout extends StatefulWidget {
  final String portalLabel;
  final String badgeLabel;
  final String title;
  final String subtitle;
  final String emailHint;
  final String passwordHint;
  final String buttonText;
  final String securityText;
  final String? bottomText;
  final String? bottomActionText;
  final VoidCallback? onBottomAction;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onForgotPassword;

  const RoleLoginLayout({
    super.key,
    required this.portalLabel,
    required this.badgeLabel,
    required this.title,
    required this.subtitle,
    required this.emailHint,
    required this.passwordHint,
    required this.buttonText,
    required this.securityText,
    this.bottomText,
    this.bottomActionText,
    this.onBottomAction,
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.onLogin,
    required this.onForgotPassword,
  });

  @override
  State<RoleLoginLayout> createState() => _RoleLoginLayoutState();
}

class _RoleLoginLayoutState extends State<RoleLoginLayout> {
  bool _obscurePassword = true;

  static const Color emerald = Color(0xFF087F68);
  static const Color deepGreen = Color(0xFF073D35);
  static const Color mint = Color(0xFFE5F5EF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 850;

          return Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF052F2A),
                      Color(0xFF087F68),
                      Color(0xFF0B6A59),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              Positioned(
                top: -120,
                right: -80,
                child: _circle(
                  330,
                  Colors.white.withValues(alpha: 0.045),
                ),
              ),
              Positioned(
                bottom: -160,
                left: -100,
                child: _circle(
                  390,
                  Colors.white.withValues(alpha: 0.045),
                ),
              ),
              Positioned(
                top: 170,
                left: isWide ? 80 : -90,
                child: _circle(
                  150,
                  Colors.white.withValues(alpha: 0.035),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: isWide
                          ? _desktopLayout()
                          : _mobileLayout(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _desktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 11,
          child: _brandingPanel(),
        ),
        const SizedBox(width: 55),
        Expanded(
          flex: 9,
          child: _loginCard(),
        ),
      ],
    );
  }

  Widget _mobileLayout() {
    return Column(
      children: [
        _mobileBranding(),
        const SizedBox(height: 35),
        _loginCard(),
        const SizedBox(height: 25),
        _footer(),
      ],
    );
  }

  Widget _brandingPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _logo(),
        const SizedBox(height: 75),
        const Text(
          'A smarter way to\nmanage your city.',
          style: TextStyle(
            fontSize: 48,
            height: 1.17,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'One platform to oversee municipal activities, '
              'manage services and build a better connected community.',
          style: TextStyle(
            color: Color(0xFFC5DED7),
            fontSize: 16,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 45),
        _feature(Icons.analytics_rounded, 'Real-time municipal services'),
        const SizedBox(height: 19),
        _feature(Icons.people_alt_rounded, 'Connected ward community'),
        const SizedBox(height: 19),
        _feature(Icons.verified_user_rounded, 'Secure account access'),
        const SizedBox(height: 65),
        const Text(
          'WARDLY  •  MUNICIPAL MANAGEMENT SYSTEM',
          style: TextStyle(
            color: Color(0xFFB0CEC5),
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _mobileBranding() {
    return Column(
      children: [
        _logo(),
        const SizedBox(height: 16),
        const Text(
          'Your city. Your community. Better connected.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFD0E6DE),
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _logo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 54,
          width: 54,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(
            Icons.location_city_rounded,
            color: emerald,
            size: 30,
          ),
        ),
        const SizedBox(width: 13),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WARDLY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 25,
                letterSpacing: 3,
              ),
            ),
            Text(
              'SMART WARD MANAGEMENT',
              style: TextStyle(
                color: Color(0xFFB8D7CD),
                fontSize: 9,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFB7E8D5),
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _loginCard() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 45,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shield_rounded,
                  color: emerald,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  widget.badgeLabel.toUpperCase(),
                  style: const TextStyle(
                    color: emerald,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            widget.title,
            style: const TextStyle(
              color: Color(0xFF123B35),
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            widget.subtitle,
            style: const TextStyle(
              color: Color(0xFF7C8985),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          _fieldLabel('Email address'),
          const SizedBox(height: 10),
          TextField(
            controller: widget.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              widget.emailHint,
              Icons.mail_outline_rounded,
            ),
          ),
          const SizedBox(height: 23),
          _fieldLabel('Password'),
          const SizedBox(height: 10),
          TextField(
            controller: widget.passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!widget.isLoading) widget.onLogin();
            },
            decoration: _inputDecoration(
              widget.passwordHint,
              Icons.lock_outline_rounded,
            ).copyWith(
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF899791),
                  size: 20,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: widget.onForgotPassword,
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: emerald,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 57,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : widget.onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: emerald,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                emerald.withValues(alpha: 0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: widget.isLoading
                  ? const SizedBox(
                height: 23,
                width: 23,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.buttonText,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Divider(color: Color(0xFFEDF1EF)),
          const SizedBox(height: 17),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.verified_user_rounded,
                color: emerald,
                size: 17,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.securityText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          if (widget.bottomText != null &&
              widget.bottomActionText != null) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    widget.bottomText!,
                    style: const TextStyle(
                      color: Color(0xFF7C8985),
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onBottomAction,
                  child: Text(
                    widget.bottomActionText!,
                    style: const TextStyle(
                      color: emerald,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF29443D),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFABB5B0),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: emerald,
        size: 20,
      ),
      filled: true,
      fillColor: const Color(0xFFF5F8F6),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE7EEEA),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE7EEEA),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: emerald,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _footer() {
    return const Text(
      'WARDLY • MUNICIPAL MANAGEMENT SYSTEM',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Color(0xFFB8D7CD),
        fontSize: 9,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
