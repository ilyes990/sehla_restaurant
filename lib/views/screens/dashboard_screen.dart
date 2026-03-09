import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_constants.dart';
import '../../core/design_system.dart';
import '../../view_models/session_provider.dart';
import '../../view_models/resto_view_model.dart';
import '../../view_models/plat_view_model.dart';
import '../../models/plat_model.dart';
import 'auth_screen.dart';
import 'plat_management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final idResto = context.read<SessionProvider>().restoId;
      if (idResto != null) {
        context.read<PlatViewModel>().fetchPlats(idResto);
      }
    });
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusL)),
        title: Text('Déconnexion', style: AppTextStyles.headlineSmall),
        content: Text('Voulez-vous vraiment vous déconnecter ?',
            style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Annuler',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<RestoViewModel>().logout();
              Navigator.of(ctx).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM)),
            ),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final resto = session.currentResto;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ─ SliverAppBar ─────────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.white,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeaderBanner(resto?.nom, resto?.tel),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout_rounded,
                      color: AppColors.white, size: 22),
                  onPressed: _logout,
                  tooltip: 'Déconnexion',
                ),
              ],
            ),
            // ─ Stats Row ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Consumer<PlatViewModel>(
                builder: (_, vm, __) => Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  child: _buildStatsRow(vm.plats),
                ).animate().fadeIn(delay: 200.ms),
              ),
            ),
            // ─ Section Header ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingM),
                child: SectionHeader(
                  title: 'Mes Plats',
                  actionLabel: 'Gérer',
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const PlatManagementScreen()),
                  ),
                ),
              ).animate().fadeIn(delay: 300.ms),
            ),
            // ─ Plats List ────────────────────────────────────────────────────
            Consumer<PlatViewModel>(
              builder: (ctx, vm, _) {
                if (vm.isLoading && vm.plats.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: AppConstants.paddingXL),
                      child: Column(
                        children: List.generate(
                          3,
                          (i) => Padding(
                            padding: const EdgeInsets.fromLTRB(
                                AppConstants.paddingM,
                                AppConstants.paddingM,
                                AppConstants.paddingM,
                                0),
                            child: ShimmerBox(
                              width: double.infinity,
                              height: 76,
                              radius: AppConstants.radiusL,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                if (vm.plats.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: AppConstants.paddingXXL),
                      child: Column(
                        children: [
                          const Icon(Icons.restaurant_menu_rounded,
                              size: 56, color: AppColors.textHint),
                          const SizedBox(height: AppConstants.paddingM),
                          Text('Aucun plat pour l\'instant',
                              style: AppTextStyles.bodyMedium),
                          const SizedBox(height: AppConstants.paddingM),
                          CustomButton(
                            label: 'Ajouter un plat',
                            width: 180,
                            prefixIcon: Icons.add_rounded,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const PlatManagementScreen()),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppConstants.paddingM,
                      AppConstants.paddingS,
                      AppConstants.paddingM,
                      AppConstants.paddingXL),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final plat = vm.plats[i];
                        return _DashboardPlatTile(plat: plat)
                            .animate(delay: (i * 50).ms)
                            .fadeIn()
                            .slideX(begin: 0.04);
                      },
                      childCount: vm.plats.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      // ─ FAB ────────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PlatManagementScreen()),
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: AppColors.white),
        label: Text('Ajouter un plat',
            style: AppTextStyles.button.copyWith(color: AppColors.white)),
      ),
    );
  }

  // ── Header Banner ─────────────────────────────────────────────────────────────

  Widget _buildHeaderBanner(String? nom, String? tel) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      padding: const EdgeInsets.fromLTRB(AppConstants.paddingL,
          AppConstants.paddingL, AppConstants.paddingL, AppConstants.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.white, size: 28),
              ),
              const SizedBox(width: AppConstants.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom ?? 'Mon Restaurant',
                      style: AppTextStyles.headlineLarge
                          .copyWith(color: AppColors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tel != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.phone_rounded,
                              color: AppColors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            tel,
                            style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.white.withOpacity(0.9)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingM),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingM, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppConstants.radiusCircle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, color: AppColors.success, size: 10),
                const SizedBox(width: 6),
                Text('En ligne',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.white)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  // ── Stats Row ─────────────────────────────────────────────────────────────────

  Widget _buildStatsRow(List<Plat> plats) {
    return Row(
      children: [
        Expanded(
            child: _StatCard(
          icon: Icons.restaurant_menu_rounded,
          label: 'Plats',
          value: plats.length.toString(),
          color: AppColors.primary,
        )),
        const SizedBox(width: AppConstants.paddingM),
        Expanded(
            child: _StatCard(
          icon: Icons.attach_money_rounded,
          label: 'Prix moy.',
          value: plats.isEmpty
              ? '—'
              : '${(plats.fold<double>(0, (s, p) => s + p.prix) / plats.length).toStringAsFixed(0)} DA',
          color: AppColors.accent,
        )),
      ],
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppConstants.paddingM),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: AppTextStyles.headlineMedium.copyWith(color: color)),
              Text(label, style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Dashboard Plat Tile ───────────────────────────────────────────────────────

class _DashboardPlatTile extends StatelessWidget {
  final Plat plat;

  const _DashboardPlatTile({required this.plat});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: AppColors.cardShadow,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingM,
            vertical: AppConstants.paddingXS),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: const Icon(Icons.fastfood_rounded,
              color: AppColors.white, size: 24),
        ),
        title: Text(plat.nom, style: AppTextStyles.headlineSmall),
        subtitle: Text(
          '${plat.prix.toStringAsFixed(0)} DA',
          style: AppTextStyles.price,
        ),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PlatManagementScreen()),
        ),
      ),
    );
  }
}
