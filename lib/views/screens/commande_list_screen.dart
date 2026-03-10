import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/app_text_styles.dart';
import '../../core/design_system.dart';
import '../../models/commande_model.dart';
import '../../view_models/commande_view_model.dart';
import '../../view_models/session_provider.dart';

class CommandeListScreen extends StatefulWidget {
  const CommandeListScreen({super.key});

  @override
  State<CommandeListScreen> createState() => _CommandeListScreenState();
}

class _CommandeListScreenState extends State<CommandeListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final idResto = context.read<SessionProvider>().restoId;
      if (idResto != null) {
        context.read<CommandeViewModel>().fetchCommandes(idResto);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Commandes Clients', style: AppTextStyles.headlineMedium),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.paddingM),
            child: Consumer<CommandeViewModel>(
              builder: (_, vm, __) => IconButton(
                icon:
                    const Icon(Icons.refresh_rounded, color: AppColors.primary),
                onPressed: vm.isLoading
                    ? null
                    : () {
                        final idResto = context.read<SessionProvider>().restoId;
                        if (idResto != null) vm.fetchCommandes(idResto);
                      },
              ),
            ),
          ),
        ],
      ),
      body: Consumer<CommandeViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading && vm.commandes.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (vm.state == CommandeState.error && vm.commandes.isEmpty) {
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
                      if (idResto != null) vm.fetchCommandes(idResto);
                    },
                  ),
                ],
              ),
            );
          }
          if (vm.commandes.isEmpty) {
            return _buildEmptyState();
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              final idResto = context.read<SessionProvider>().restoId;
              if (idResto != null) await vm.fetchCommandes(idResto);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              itemCount: vm.commandes.length,
              itemBuilder: (ctx, i) {
                final commande = vm.commandes[i];
                return _CommandeCard(commande: commande)
                    .animate(delay: (i * 50).ms)
                    .fadeIn()
                    .slideY(begin: 0.1);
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
            child: const Icon(Icons.shopping_bag_outlined,
                size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: AppConstants.paddingL),
          Text('Aucune commande active', style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppConstants.paddingXS),
          Text('Les nouvelles commandes apparaîtront ici.',
              style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
        ],
      ).animate().fadeIn(),
    );
  }
}

class _CommandeCard extends StatelessWidget {
  final Commande commande;

  const _CommandeCard({required this.commande});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: AppColors.cardShadow,
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        tilePadding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingM, vertical: AppConstants.paddingS),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: const Icon(Icons.person_pin_rounded,
              color: AppColors.primary, size: 28),
        ),
        title: Text(commande.customer.nom, style: AppTextStyles.headlineSmall),
        subtitle: Text('Total: ${commande.prixTotal.toStringAsFixed(0)} DA',
            style: AppTextStyles.price.copyWith(fontSize: 14)),
        children: [
          const Divider(
              height: 1,
              indent: AppConstants.paddingM,
              endIndent: AppConstants.paddingM),
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.phone_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(commande.customer.tel,
                        style: AppTextStyles.bodyMedium),
                    const Spacer(),
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(commande.customer.location,
                        style: AppTextStyles.bodyMedium),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingM),
                Text('Plats commandés :', style: AppTextStyles.labelLarge),
                const SizedBox(height: AppConstants.paddingS),
                ...commande.plats.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('${p.quantite}x',
                                style: AppTextStyles.labelSmall
                                    .copyWith(fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.nom,
                                    style: AppTextStyles.bodyMedium
                                        .copyWith(fontWeight: FontWeight.w600)),
                                if (p.note.isNotEmpty)
                                  Text('Note: ${p.note}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.warning,
                                          fontStyle: FontStyle.italic)),
                              ],
                            ),
                          ),
                          Text('${(p.prix * p.quantite).toStringAsFixed(0)} DA',
                              style: AppTextStyles.labelMedium),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
