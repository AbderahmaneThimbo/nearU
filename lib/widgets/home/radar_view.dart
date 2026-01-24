import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/home_provider.dart';
import '../../providers/profile_provider.dart';
import '../../theme/app_colors.dart';
import 'radar_painter.dart';

class RadarView extends StatefulWidget {
  final Function(UserModel) onUserTap;

  const RadarView({super.key, required this.onUserTap});

  @override
  State<RadarView> createState() => _RadarViewState();
}

class _RadarViewState extends State<RadarView>
    with SingleTickerProviderStateMixin {
  static const double maxRangeMeters = 5000.0;
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        if (provider.currentPosition == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final center = Offset(
              constraints.maxWidth / 2,
              constraints.maxHeight / 2 - 40,
            );
            final radius =
                math.min(constraints.maxWidth, constraints.maxHeight) / 2 - 20;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Animated Radar Background
                AnimatedBuilder(
                  animation: _radarController,
                  builder: (context, child) {
                    return CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: RadarPainter(
                        center: center,
                        maxRadius: radius,
                        color: AppColors.primary.withOpacity(0.3),
                        animationValue: _radarController.value,
                      ),
                    );
                  },
                ),

                // Central User Marker (Me)
                Positioned(
                  left: center.dx - 40,
                  top: center.dy - 40,
                  child: _buildCurrentUserAvatar(),
                ),

                // Nearby Users
                ...provider.nearbyUsers.map((user) {
                  if (user.location == null) {
                    return const SizedBox.shrink();
                  }

                  final pos = _calculateRelativePosition(
                    center: center,
                    maxRadius: radius,
                    myLoc: provider.currentPosition!,
                    userLoc: LatLng(
                        user.location!.latitude, user.location!.longitude),
                  );

                  return Positioned(
                    left: pos.dx - 22,
                    top: pos.dy - 22,
                    child: _buildNearbyUserAvatar(user),
                  );
                }).toList(),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCurrentUserAvatar() {
    final profileProvider = context.watch<ProfileProvider>();
    final currentUser = profileProvider.currentUser;

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: CircleAvatar(
        radius: 36,
        backgroundColor: AppColors.primary,
        backgroundImage: null,
        child: currentUser?.photoUrl != null
            ? ClipOval(
                child: Image.network(
                  currentUser!.photoUrl!,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Text(
                      currentUser?.displayName != null &&
                              currentUser!.displayName.isNotEmpty
                          ? currentUser!.displayName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              )
            : Text(
                currentUser?.displayName != null &&
                        currentUser!.displayName.isNotEmpty
                    ? currentUser!.displayName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildNearbyUserAvatar(UserModel user) {
    return GestureDetector(
      onTap: () => widget.onUserTap(user),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.backgroundLight, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CircleAvatar(
              backgroundImage: null,
              child: user.photoUrl != null
                  ? ClipOval(
                      child: Image.network(
                        user.photoUrl!,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Text(
                            user.displayName.isNotEmpty
                                ? user.displayName[0]
                                : '?',
                            style: const TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    )
                  : Text(
                      user.displayName.isNotEmpty ? user.displayName[0] : '?',
                      style: const TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              user.displayName.split(' ')[0],
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Offset _calculateRelativePosition({
    required Offset center,
    required double maxRadius,
    required LatLng myLoc,
    required LatLng userLoc,
  }) {
    const distanceCalc = Distance();

    final double distMeters = distanceCalc.as(LengthUnit.Meter, myLoc, userLoc);
    final double bearing = distanceCalc.bearing(myLoc, userLoc);

    double r = (distMeters / maxRangeMeters) * maxRadius;
    if (r > maxRadius) r = maxRadius;
    if (r < 60) r = 60;

    final rad = bearing * (math.pi / 180.0);
    final dx = r * math.sin(rad);
    final dy = -r * math.cos(rad);

    return Offset(center.dx + dx, center.dy + dy);
  }
}
