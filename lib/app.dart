import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'app/router/app_router.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

import 'core/services/connectivity_service.dart';

/// Root widget for the ParkEase application.
class ParkEaseApp extends StatefulWidget {
  const ParkEaseApp({super.key});

  @override
  State<ParkEaseApp> createState() => _ParkEaseAppState();
}

class _ParkEaseAppState extends State<ParkEaseApp> {
  final _connectivityService = ConnectivityService();

  @override
  void initState() {
    super.initState();
    _connectivityService.initialize();
  }

  @override
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return MaterialApp.router(
      title: 'ParkEase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router(authProvider),
      builder: (context, child) {
        return Directionality(
           textDirection: TextDirection.ltr,
           child: Stack(
             children: [
               if (child != null) child,
               _ConnectivityBanner(connectivityService: _connectivityService),
             ],
           ),
        );
      },
    );
  }
}

class _ConnectivityBanner extends StatelessWidget {
  final ConnectivityService connectivityService;
  
  const _ConnectivityBanner({required this.connectivityService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: connectivityService.onConnectivityChanged,
      initialData: connectivityService.isConnected,
      builder: (context, snapshot) {
        final isConnected = snapshot.data ?? true;
        
        return AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          top: isConnected ? -50 : 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Material(
              color: Colors.redAccent,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'No Internet Connection',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
