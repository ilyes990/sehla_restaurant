import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/app_text_styles.dart';
import '../../core/design_system.dart';
import '../../models/plat_model.dart';
import '../../view_models/plat_view_model.dart';
import '../../view_models/session_provider.dart';

class PlatManagementScreen extends StatefulWidget {
  const PlatManagementScreen({super.key});

  @override
  State<PlatManagementScreen> createState() => _PlatManagementScreenState();
}

class _PlatManagementScreenState extends State<PlatManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final idResto = context.read<SessionProvider>().restoId;
      if (idResto != null) {
        context.read<PlatViewModel>().fetchMyPlats(idResto);
      }
    });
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

  // ── Plat Bottom Sheet ────────────────────────────────────────────────────────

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
                      // ─ Handle ──────────────────────────────────────────────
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
                      // ─ Title ───────────────────────────────────────────────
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
                      // ─ Nom ─────────────────────────────────────────────────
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
                      // ─ Prix ────────────────────────────────────────────────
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
                      // ─ Button ──────────────────────────────────────────────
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

  // ── Delete Confirmation ───────────────────────────────────────────────────────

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Mes Plats', style: AppTextStyles.headlineMedium),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.paddingM),
            child: Consumer<PlatViewModel>(
              builder: (_, vm, __) => IconButton(
                icon:
                    const Icon(Icons.refresh_rounded, color: AppColors.primary),
                onPressed: vm.isLoading
                    ? null
                    : () {
                        final idResto = context.read<SessionProvider>().restoId;
                        if (idResto != null) vm.fetchMyPlats(idResto);
                      },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPlatSheet(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: AppColors.white),
        label: Text('Nouveau plat',
            style: AppTextStyles.button.copyWith(color: AppColors.white)),
      ),
      body: Consumer<PlatViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading && vm.plats.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (vm.state == PlatState.error && vm.plats.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded,
                      size: 56, color: AppColors.textHint),
                  const SizedBox(height: AppConstants.paddingM),
                  Text(vm.errorMessage ?? 'Erreur',
                      style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppConstants.paddingM),
                  CustomButton(
                    label: 'Réessayer',
                    width: 160,
                    onPressed: () {
                      final idResto = context.read<SessionProvider>().restoId;
                      if (idResto != null) vm.fetchMyPlats(idResto);
                    },
                  ),
                ],
              ),
            );
          }
          if (vm.plats.isEmpty) {
            return _buildEmptyState();
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              final idResto = context.read<SessionProvider>().restoId;
              if (idResto != null) await vm.fetchMyPlats(idResto);
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(AppConstants.paddingM,
                  AppConstants.paddingM, AppConstants.paddingM, 100),
              itemCount: vm.plats.length,
              itemBuilder: (ctx, i) {
                final plat = vm.plats[i];
                return _PlatCard(
                  plat: plat,
                  onEdit: () => _showPlatSheet(existing: plat),
                  onDelete: () => _confirmDelete(plat),
                ).animate(delay: (i * 60).ms).fadeIn().slideX(begin: 0.05);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
            ),
            child: const Icon(Icons.restaurant_menu_rounded,
                size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: AppConstants.paddingL),
          Text('Aucun plat pour l\'instant',
              style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppConstants.paddingXS),
          Text('Ajoutez votre premier plat en appuyant sur le bouton +',
              style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
        ],
      ).animate().fadeIn(delay: 200.ms),
    );
  }
}

// ── Plat Card ─────────────────────────────────────────────────────────────────

class _PlatCard extends StatelessWidget {
  final Plat plat;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PlatCard({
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
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Row(
          children: [
            // ─ Icon ──────────────────────────────────────────────────────────
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
              ),
              child: const Icon(Icons.fastfood_rounded,
                  color: AppColors.white, size: 26),
            ),
            const SizedBox(width: AppConstants.paddingM),
            // ─ Info ──────────────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plat.nom, style: AppTextStyles.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${plat.prix.toStringAsFixed(0)} DA',
                    style: AppTextStyles.price,
                  ),
                ],
              ),
            ),
            // ─ Actions ───────────────────────────────────────────────────────
            Row(
              children: [
                _ActionIcon(
                  icon: Icons.edit_rounded,
                  color: AppColors.info,
                  onTap: onEdit,
                ),
                const SizedBox(width: AppConstants.paddingXS),
                _ActionIcon(
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.error,
                  onTap: onDelete,
                ),
              ],
            ),
          ],
        ),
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
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
