import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/home_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/radar_view.dart';
import '../widgets/home/user_info_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().initialize();
      context.read<ProfileProvider>().loadUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Consumer<HomeProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.currentPosition == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                HomeHeader(
                  nearbyUsers: provider.nearbyUsers,
                  onUserTap: (user) => UserInfoSheet.show(context, user),
                ),
                Expanded(
                  child: RadarView(
                    onUserTap: (user) => UserInfoSheet.show(context, user),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
