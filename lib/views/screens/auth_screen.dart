import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_constants.dart';
import '../../core/design_system.dart';
import '../../view_models/resto_view_model.dart';
import 'dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoginMode = true;

  // ── Form Keys ─────────────────────────────────────────────────────────────────
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  // ── Login Controllers ─────────────────────────────────────────────────────────
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  // ── Register Controllers ──────────────────────────────────────────────────────
  final _regNomController = TextEditingController();
  final _regTelController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNomController.dispose();
    _regTelController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() => _isLoginMode = !_isLoginMode);
    context.read<RestoViewModel>().reset();
  }

  void _showSnackBar(String msg, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white)),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM)),
        margin: const EdgeInsets.all(AppConstants.paddingM),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;
    final vm = context.read<RestoViewModel>();
    final success = await vm.login(
      email: _loginEmailController.text.trim(),
      password: _loginPasswordController.text.trim(),
    );
    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else if (mounted && vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!);
    }
  }

  Future<void> _handleRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;
    final vm = context.read<RestoViewModel>();
    final success = await vm.register(
      nom: _regNomController.text.trim(),
      tel: _regTelController.text.trim(),
      email: _regEmailController.text.trim(),
      password: _regPasswordController.text.trim(),
    );
    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else if (mounted && vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // ─ Hero Header ────────────────────────────────────────────────
              _buildHeroHeader(),
              // ─ Card ───────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(AppConstants.paddingM, 0,
                    AppConstants.paddingM, AppConstants.paddingXL),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    children: [
                      // ─ Tab Toggle ─────────────────────────────────────────
                      _buildTabToggle(),
                      // ─ Form ───────────────────────────────────────────────
                      AnimatedSwitcher(
                        duration: AppConstants.animMedium,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: _isLoginMode
                            ? _buildLoginForm()
                            : _buildRegisterForm(),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
            ],
          ),
        ),
      ),
    );
  }

  // ── Hero Header ───────────────────────────────────────────────────────────────

  Widget _buildHeroHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
          AppConstants.paddingL,
          AppConstants.paddingXL,
          AppConstants.paddingL,
          AppConstants.paddingXXL),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.storefront_rounded,
                color: AppColors.white, size: 40),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: AppConstants.paddingM),
          Text(
            'Restaurant Partner',
            style: AppTextStyles.displayMedium.copyWith(color: AppColors.white),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: AppConstants.paddingXS),
          Text(
            'Gérez votre restaurant facilement',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.white.withOpacity(0.85)),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  // ── Tab Toggle ────────────────────────────────────────────────────────────────

  Widget _buildTabToggle() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Row(
          children: [
            _tabItem('Connexion', _isLoginMode, () {
              if (!_isLoginMode) _toggleMode();
            }),
            _tabItem('Inscription', !_isLoginMode, () {
              if (_isLoginMode) _toggleMode();
            }),
          ],
        ),
      ),
    );
  }

  Widget _tabItem(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppConstants.animFast,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
            boxShadow: active ? AppColors.primaryShadow : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.labelLarge.copyWith(
              color: active ? AppColors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  // ── Login Form ────────────────────────────────────────────────────────────────

  Widget _buildLoginForm() {
    return Consumer<RestoViewModel>(
      key: const ValueKey('login'),
      builder: (context, vm, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppConstants.paddingL, 0,
              AppConstants.paddingL, AppConstants.paddingL),
          child: Form(
            key: _loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bon retour 👋', style: AppTextStyles.headlineMedium),
                const SizedBox(height: AppConstants.paddingXS),
                Text('Connectez-vous à votre compte restaurant',
                    style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppConstants.paddingL),
                CustomTextField(
                  label: 'Email',
                  hint: 'resto@example.com',
                  controller: _loginEmailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email requis';
                    if (!v.contains('@')) return 'Email invalide';
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.paddingM),
                CustomTextField(
                  label: 'Mot de passe',
                  hint: '••••••••',
                  controller: _loginPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline_rounded,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Mot de passe requis';
                    if (v.length < 4) return 'Minimum 4 caractères';
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.paddingL),
                CustomButton(
                  label: 'Se connecter',
                  isLoading: vm.isLoading,
                  onPressed: _handleLogin,
                  prefixIcon: Icons.login_rounded,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Register Form ─────────────────────────────────────────────────────────────

  Widget _buildRegisterForm() {
    return Consumer<RestoViewModel>(
      key: const ValueKey('register'),
      builder: (context, vm, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppConstants.paddingL, 0,
              AppConstants.paddingL, AppConstants.paddingL),
          child: Form(
            key: _registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Créer un compte 🍽️',
                    style: AppTextStyles.headlineMedium),
                const SizedBox(height: AppConstants.paddingXS),
                Text('Renseignez les informations de votre restaurant',
                    style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppConstants.paddingL),
                CustomTextField(
                  label: 'Nom du restaurant',
                  hint: 'Le Bon Goût',
                  controller: _regNomController,
                  prefixIcon: Icons.storefront_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Nom requis' : null,
                ),
                const SizedBox(height: AppConstants.paddingM),
                CustomTextField(
                  label: 'Téléphone',
                  hint: '+213 555 00 00',
                  controller: _regTelController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Téléphone requis' : null,
                ),
                const SizedBox(height: AppConstants.paddingM),
                CustomTextField(
                  label: 'Email',
                  hint: 'resto@example.com',
                  controller: _regEmailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email requis';
                    if (!v.contains('@')) return 'Email invalide';
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.paddingM),
                CustomTextField(
                  label: 'Mot de passe',
                  hint: '••••••••',
                  controller: _regPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline_rounded,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Mot de passe requis';
                    if (v.length < 4) return 'Minimum 4 caractères';
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.paddingL),
                CustomButton(
                  label: "S'inscrire",
                  isLoading: vm.isLoading,
                  onPressed: _handleRegister,
                  prefixIcon: Icons.person_add_outlined,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
