import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../data/sample_data.dart';
import 'home_screen.dart';

// ════════════════════════════════════════════════════════════════════════════
// SPLASH SCREEN
// ════════════════════════════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scale = Tween(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final provider = context.read<AppProvider>();
    if (!provider.hasOnboarded) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnboardingScreen()));
    } else if (!provider.isLoggedIn) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: FadeTransition(opacity: _fade,
        child: ScaleTransition(scale: _scale,
          child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 90, height: 90,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(26)),
              child: const Center(child: Text('🏘️', style: TextStyle(fontSize: 48)))),
            const SizedBox(height: 20),
            Text('VoisinApp', style: GoogleFonts.poppins(fontSize: 34, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 6),
            Text('Votre quartier connecté', style: GoogleFonts.poppins(fontSize: 15, color: Colors.white70)),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          ])),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ONBOARDING SCREEN
// ════════════════════════════════════════════════════════════════════════════
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _page = 0;
  String? _selectedQuartier;

  final _slides = [
    {'emoji': '🏘️', 'title': 'Bienvenue sur VoisinApp', 'sub': 'Restez connecté avec votre quartier et participez à la vie communautaire.'},
    {'emoji': '🤝', 'title': 'Entraide & Communauté', 'sub': 'Signalez des problèmes, échangez avec vos voisins et participez aux événements.'},
    {'emoji': '🌿', 'title': 'Bien-être & Écologie', 'sub': 'Contribuez à un quartier plus propre, sain et durable pour tous.'},
    {'emoji': '📍', 'title': 'Choisissez votre quartier', 'sub': 'Sélectionnez votre quartier pour recevoir les infos locales.'},
  ];

  void _next() {
    if (_page < _slides.length - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  Future<void> _finish() async {
    if (_selectedQuartier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner votre quartier')));
      return;
    }
    await context.read<AppProvider>().completeOnboarding(_selectedQuartier!);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        PageView.builder(
          controller: _pageCtrl,
          onPageChanged: (i) => setState(() => _page = i),
          itemCount: _slides.length,
          itemBuilder: (_, i) {
            final s = _slides[i];
            return Container(
              color: AppTheme.primary,
              child: SafeArea(child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(s['emoji']!, style: const TextStyle(fontSize: 80)),
                  const SizedBox(height: 32),
                  Text(s['title']!, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white), textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  Text(s['sub']!, style: GoogleFonts.poppins(fontSize: 15, color: Colors.white.withOpacity(0.85), height: 1.6), textAlign: TextAlign.center),
                  if (i == 3) ...[
                    const SizedBox(height: 36),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedQuartier,
                          hint: Text('Sélectionner un quartier', style: GoogleFonts.poppins(color: Colors.white70)),
                          dropdownColor: AppTheme.primaryDark,
                          iconEnabledColor: Colors.white,
                          isExpanded: true,
                          items: quartiers.map((q) => DropdownMenuItem(
                            value: q,
                            child: Text(q, style: GoogleFonts.poppins(color: Colors.white)),
                          )).toList(),
                          onChanged: (v) => setState(() => _selectedQuartier = v),
                        ),
                      ),
                    ),
                  ],
                ]),
              )),
            );
          },
        ),
        Positioned(bottom: 40, left: 32, right: 32, child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_slides.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _page == i ? 24 : 8, height: 8,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(_page == i ? 1 : 0.4),
                borderRadius: BorderRadius.circular(4)),
            ))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: _page < _slides.length - 1 ? _next : _finish,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text(_page < _slides.length - 1 ? 'Suivant →' : 'Commencer !',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
            )),
        ])),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// LOGIN SCREEN
// ════════════════════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await context.read<AppProvider>().login(_emailCtrl.text.trim(), _passCtrl.text);
    setState(() => _loading = false);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email ou mot de passe incorrect'), backgroundColor: AppTheme.danger));
    }
  }

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 48),
          Center(child: Column(children: [
            Container(width: 80, height: 80,
              decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(24)),
              child: const Center(child: Text('🏘️', style: TextStyle(fontSize: 42)))),
            const SizedBox(height: 16),
            Text('Connexion', style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            Text('Accédez à votre quartier', style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textMuted)),
          ])),
          const SizedBox(height: 36),
          Text('Email', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'exemple@email.com', prefixIcon: Icon(Icons.email_outlined)),
            validator: (v) => v!.isEmpty ? 'Email requis' : (!v.contains('@') ? 'Email invalide' : null),
          ),
          const SizedBox(height: 16),
          Text('Mot de passe', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: '••••••••',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => v!.length < 6 ? 'Minimum 6 caractères' : null,
          ),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fonctionnalité à venir'))),
              child: Text('Mot de passe oublié ?', style: GoogleFonts.poppins(color: AppTheme.primary, fontSize: 13)),
            )),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Se connecter'),
            )),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: Divider(color: Colors.grey.shade300)),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('ou', style: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13))),
            Expanded(child: Divider(color: Colors.grey.shade300)),
          ]),
          const SizedBox(height: 24),
          Center(child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
            child: RichText(text: TextSpan(
              text: "Pas encore de compte ?  ",
              style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textMuted),
              children: [TextSpan(text: "S'inscrire",
                style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.w600))],
            )),
          )),
          const SizedBox(height: 32),
        ])),
      )),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// REGISTER SCREEN
// ════════════════════════════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await context.read<AppProvider>().register(
      _nameCtrl.text.trim(), _emailCtrl.text.trim(),
      _phoneCtrl.text.trim(), _passCtrl.text,
    );
    setState(() => _loading = false);
    if (!mounted) return;
    if (ok) {
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text("Créer un compte")),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _field('Nom complet', _nameCtrl, Icons.person_outline, hint: 'Kouassi Amon',
            validator: (v) => v!.isEmpty ? 'Nom requis' : null),
          const SizedBox(height: 14),
          _field('Email', _emailCtrl, Icons.email_outlined, hint: 'exemple@email.com',
            type: TextInputType.emailAddress,
            validator: (v) => v!.isEmpty || !v.contains('@') ? 'Email invalide' : null),
          const SizedBox(height: 14),
          _field('Téléphone', _phoneCtrl, Icons.phone_outlined, hint: '+225 07 00 00 00',
            type: TextInputType.phone,
            validator: (v) => v!.isEmpty ? 'Téléphone requis' : null),
          const SizedBox(height: 14),
          _field('Mot de passe', _passCtrl, Icons.lock_outline,
            obscure: _obscure, onToggle: () => setState(() => _obscure = !_obscure),
            validator: (v) => v!.length < 6 ? 'Minimum 6 caractères' : null),
          const SizedBox(height: 14),
          _field('Confirmer mot de passe', _confirmCtrl, Icons.lock_outline,
            obscure: _obscure,
            validator: (v) => v != _passCtrl.text ? 'Mots de passe différents' : null),
          const SizedBox(height: 28),
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("Créer mon compte"),
            )),
          const SizedBox(height: 16),
          Center(child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Text("J'ai déjà un compte",
              style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.w500)),
          )),
        ])),
      )),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon, {
    String? hint, TextInputType? type, bool obscure = false,
    VoidCallback? onToggle, String? Function(String?)? validator,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl,
        keyboardType: type,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: onToggle != null ? IconButton(
            icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: onToggle,
          ) : null,
        ),
        validator: validator,
      ),
    ]);
  }
}
