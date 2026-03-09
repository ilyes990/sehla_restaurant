import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/app_text_styles.dart';
import '../../core/design_system.dart';
import '../../models/plat_model.dart';
import '../../view_models/plat_view_model.dart';
import '../../view_models/resto_view_model.dart';
import '../../view_models/session_provider.dart';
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

  // ── Snack Bar ──────────────────────────────────────────────────────────────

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

  // ── Add / Edit Plat Bottom Sheet ───────────────────────────────────────────

  void _showPlatSheet({Plat? existing}) {
    final nomController = TextEditingController(text: existing?.nom ?? '');
    final prixController = TextEditingController(
        text: existing != null ? existing.prix.toString() : '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusXL)),
            ),
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Consumer<PlatViewModel>(
              builder: (context, vm, _) {
                return Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─ Handle ────────────────────────────────────────────
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(
                              bottom: AppConstants.paddingL),
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      // ─ Title ─────────────────────────────────────────────
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusM),
                            ),
                            child: const Icon(Icons.restaurant_menu_rounded,
                                color: AppColors.white, size: 20),
                          ),
                          const SizedBox(width: AppConstants.paddingM),
                          Text(
                            existing == null
                                ? 'Nouveau plat'
                                : 'Modifier le plat',
                            style: AppTextStyles.headlineMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.paddingL),
                      // ─ Nom ───────────────────────────────────────────────
                      CustomTextField(
                        label: 'Nom du plat',
                        hint: 'Ex: Couscous royal',
                        controller: nomController,
                        prefixIcon: Icons.fastfood_outlined,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Nom requis' : null,
                      ),
                      const SizedBox(height: AppConstants.paddingM),
                      // ─ Prix ──────────────────────────────────────────────
                      CustomTextField(
                        label: 'Prix (DA)',
                        hint: 'Ex: 450',
                        controller: prixController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        prefixIcon: Icons.attach_money_rounded,
                        textInputAction: TextInputAction.done,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Prix requis';
                          if (double.tryParse(v) == null)
                            return 'Prix invalide';
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.paddingL),
                      // ─ Submit Button ─────────────────────────────────────
                      CustomButton(
                        label: existing == null
                            ? 'Ajouter le plat'
                            : 'Enregistrer',
                        isLoading: vm.isLoading,
                        prefixIcon: existing == null
                            ? Icons.add_rounded
                            : Icons.save_outlined,
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final idResto =
                              context.read<SessionProvider>().restoId!;
                          bool ok;
                          if (existing == null) {
                            ok = await vm.createPlat(
                              nom: nomController.text.trim(),
                              prix: double.parse(prixController.text.trim()),
                              idResto: idResto,
                            );
                          } else {
                            ok = await vm.updatePlat(
                              id: existing.id,
                              nom: nomController.text.trim(),
                              prix: double.parse(prixController.text.trim()),
                              idResto: idResto,
                            );
                          }
                          if (ok && ctx.mounted) {
                            Navigator.of(ctx).pop();
                            _showSnackBar(
                                existing == null
                                    ? 'Plat ajouté avec succès !'
                                    : 'Plat mis à jour !',
                                isError: false);
                          } else if (!ok && vm.errorMessage != null) {
                            _showSnackBar(vm.errorMessage!);
                          }
                        },
                      ),
                      const SizedBox(height: AppConstants.paddingS),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  // ── Delete Confirmation ────────────────────────────────────────────────────

  void _confirmDelete(Plat plat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusL)),
        title: Text('Supprimer le plat', style: AppTextStyles.headlineSmall),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${plat.nom}" ?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Annuler',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.textSecondary)),
          ),
          Consumer<PlatViewModel>(
            builder: (context, vm, _) => ElevatedButton(
              onPressed: vm.isLoading
                  ? null
                  : () async {
                      final idResto = context.read<SessionProvider>().restoId!;
                      final ok = await vm.deletePlat(plat.id, idResto);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (ok) {
                        _showSnackBar('Plat supprimé.', isError: false);
                      } else if (vm.errorMessage != null) {
                        _showSnackBar(vm.errorMessage!);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusM)),
              ),
              child: vm.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.white))
                  : const Text('Supprimer'),
            ),
          ),
        ],
      ),
    );
  }

  // ── Logout ─────────────────────────────────────────────────────────────────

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
                // Loading skeleton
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

                // Error state
                if (vm.state == PlatState.error && vm.plats.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: AppConstants.paddingXXL),
                      child: Column(
                        children: [
                          const Icon(Icons.wifi_off_rounded,
                              size: 56, color: AppColors.textHint),
                          const SizedBox(height: AppConstants.paddingM),
                          Text(vm.errorMessage ?? 'Erreur réseau',
                              style: AppTextStyles.bodyMedium),
                          const SizedBox(height: AppConstants.paddingM),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppConstants.paddingXL),
                            child: CustomButton(
                              label: 'Réessayer',
                              onPressed: () {
                                final idResto =
                                    context.read<SessionProvider>().restoId;
                                if (idResto != null) vm.fetchPlats(idResto);
                              },
                            ),
                          ),
                        ],
                      ).animate().fadeIn(),
                    ),
                  );
                }

                // Empty state
                if (vm.plats.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: AppConstants.paddingXXL),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusXL),
                            ),
                            child: const Icon(Icons.restaurant_menu_rounded,
                                size: 40, color: AppColors.primary),
                          ),
                          const SizedBox(height: AppConstants.paddingL),
                          Text('Aucun plat pour l\'instant',
                              style: AppTextStyles.headlineSmall),
                          const SizedBox(height: AppConstants.paddingXS),
                          Text(
                            'Appuyez sur le bouton + pour ajouter votre premier plat',
                            style: AppTextStyles.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppConstants.paddingL),
                          // Fixed: use horizontal padding instead of fixed width
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppConstants.paddingXL),
                            child: CustomButton(
                              label: 'Ajouter un plat',
                              prefixIcon: Icons.add_rounded,
                              // Opens the add sheet — no navigation, no fetch error
                              onPressed: () => _showPlatSheet(),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(),
                    ),
                  );
                }

                // Plats list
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
                        return _DashboardPlatTile(
                          plat: plat,
                          onEdit: () => _showPlatSheet(existing: plat),
                          onDelete: () => _confirmDelete(plat),
                        )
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
      // ─ FAB — opens add-plat sheet directly (no navigation, no re-fetch) ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPlatSheet(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: AppColors.white),
        label: Text('Ajouter un plat',
            style: AppTextStyles.button.copyWith(color: AppColors.white)),
      ),
    );
  }

  // ── Header Banner ──────────────────────────────────────────────────────────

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

  // ── Stats Row ──────────────────────────────────────────────────────────────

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

// ── Stat Card ──────────────────────────────────────────────────────────────────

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

// ── Dashboard Plat Tile ────────────────────────────────────────────────────────

class _DashboardPlatTile extends StatelessWidget {
  final Plat plat;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DashboardPlatTile({
    required this.plat,
    required this.onEdit,
    required this.onDelete,
  });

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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionIcon(
              icon: Icons.edit_rounded,
              color: AppColors.info,
              onTap: onEdit,
            ),
            const SizedBox(width: 6),
            _ActionIcon(
              icon: Icons.delete_outline_rounded,
              color: AppColors.error,
              onTap: onDelete,
            ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
