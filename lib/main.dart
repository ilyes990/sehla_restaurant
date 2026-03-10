import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'services/resto_api_service.dart';
import 'view_models/commande_view_model.dart';
import 'view_models/plat_view_model.dart';
import 'view_models/resto_view_model.dart';
import 'view_models/session_provider.dart';
import 'views/screens/auth_screen.dart';

void main() {
  runApp(const RestaurantPartnerApp());
}

class RestaurantPartnerApp extends StatelessWidget {
  const RestaurantPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ── Singleton service ────────────────────────────────────────────────────
    final apiService = RestoApiService();

    return MultiProvider(
      providers: [
        // Session – holds the logged-in restaurant
        ChangeNotifierProvider<SessionProvider>(
          create: (_) => SessionProvider(),
        ),

        // Auth view-model – depends on SessionProvider
        ChangeNotifierProxyProvider<SessionProvider, RestoViewModel>(
          create: (ctx) => RestoViewModel(
            apiService: apiService,
            sessionProvider: ctx.read<SessionProvider>(),
          ),
          update: (ctx, session, previous) =>
              previous ??
              RestoViewModel(
                apiService: apiService,
                sessionProvider: session,
              ),
        ),

        // Plat view-model – independent (reads session inline)
        ChangeNotifierProvider<PlatViewModel>(
          create: (_) => PlatViewModel(apiService: apiService),
        ),
        // Commande view-model
        ChangeNotifierProvider<CommandeViewModel>(
          create: (_) => CommandeViewModel(apiService: apiService),
        ),
      ],
      child: MaterialApp(
        title: 'Restaurant Partner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthScreen(),
      ),
    );
  }
}
