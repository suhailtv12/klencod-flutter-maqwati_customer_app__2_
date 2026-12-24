import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  final String appName;
  final String logoUrl;
  final Color primaryColor;
  final VoidCallback onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.appName,
    required this.logoUrl,
    required this.primaryColor,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isLoginMode = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final supabase = Supabase.instance.client;
    try {
      if (_isLoginMode) {
        final res = await supabase.auth.signInWithPassword(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
        if (res.session == null) {
          throw const AuthException('فشل تسجيل الدخول، تحقق من البيانات.');
        }
      } else {
        final res = await supabase.auth.signUp(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
        if (res.user != null) {
          await supabase.from('customers').insert({
            'id': res.user!.id,
            'name': _nameCtrl.text.trim(),
            'phone': _phoneCtrl.text.trim(),
            'city': 'المكلا',
            'orders_count': 0,
            'wallet_balance': 0,
            'loyalty_points': 0,
            'is_blocked': false,
          });
        }
      }
      widget.onLoginSuccess();
    } on AuthException catch (e) {
      setState(() {
        _errorMessage = e.message.contains('Invalid login')
            ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة'
            : e.message;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر الاتصال بالخادم، تأكد من الإنترنت.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: widget.primaryColor.withOpacity(0.16),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: widget.logoUrl.trim().isNotEmpty
                          ? Image.network(
                              widget.logoUrl.trim(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.eco_rounded,
                                color: widget.primaryColor,
                                size: 42,
                              ),
                            )
                          : Icon(
                              Icons.eco_rounded,
                              color: widget.primaryColor,
                              size: 42,
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.appName.isEmpty ? 'مقوتي' : widget.appName,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0A2E1A),
                    ),
                  ),
                  Text(
                    _isLoginMode
                        ? 'أهلاً بعودتك، سجّل دخولك لمتابعة طلباتك'
                        : 'أنشئ حسابك الجديد وابدأ الطلب بسهولة',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE5EAE7)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline_rounded,
                                      color: Colors.red.shade700, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: GoogleFonts.cairo(
                                        color: Colors.red.shade800,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (!_isLoginMode) ...[
                            TextFormField(
                              controller: _nameCtrl,
                              decoration: _inputDecoration(
                                'الاسم الكامل',
                                Icons.person_outline_rounded,
                              ),
                              validator: (v) => (v == null || v.trim().length < 3)
                                  ? 'أدخل اسمك الكامل'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: _inputDecoration(
                                'رقم الجوال',
                                Icons.phone_android_rounded,
                              ),
                              validator: (v) => (v == null || v.trim().length < 9)
                                  ? 'أدخل رقم جوال صحيح'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _inputDecoration(
                              'البريد الإلكتروني',
                              Icons.email_outlined,
                            ),
                            validator: (v) =>
                                (v == null || !v.contains('@'))
                                    ? 'أدخل بريداً إلكترونياً صحيحاً'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            decoration: _inputDecoration(
                              'كلمة المرور',
                              Icons.lock_outline_rounded,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? 'كلمة المرور لا تقل عن 6 أحرف'
                                : null,
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: widget.primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.4,
                                      ),
                                    )
                                  : Text(
                                      _isLoginMode
                                          ? 'تسجيل الدخول'
                                          : 'إنشاء الحساب',
                                      style: GoogleFonts.cairo(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isLoginMode ? 'ليس لديك حساب؟' : 'لديك حساب بالفعل؟',
                        style: GoogleFonts.cairo(color: Colors.black54),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isLoginMode = !_isLoginMode;
                            _errorMessage = null;
                          });
                        },
                        child: Text(
                          _isLoginMode ? 'أنشئ حساباً الآن' : 'سجّل دخولك',
                          style: GoogleFonts.cairo(
                            color: widget.primaryColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: widget.primaryColor),
      filled: true,
      fillColor: const Color(0xFFF8FAF9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE3DF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE3DF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: widget.primaryColor, width: 1.6),
      ),
    );
  }
}
