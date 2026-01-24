import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  final List<UserModel> nearbyUsers;
  final Function(UserModel) onUserTap;

  const HomeHeader({
    super.key,
    required this.nearbyUsers,
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const Center(
            child: Column(
              children: [
                Text(
                  "NearU",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.backgroundDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "See Who's Around You",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0x99000000),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 85,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: nearbyUsers.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: CircleAvatar(
                            backgroundColor: AppColors.backgroundDark,
                            child: Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text("Add", style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  );
                }

                final user = nearbyUsers[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: GestureDetector(
                    onTap: () => onUserTap(user),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundImage: null,
                            child: user.photoUrl != null
                                ? ClipOval(
                                    child: Image.network(
                                      user.photoUrl!,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Text(user.displayName.isNotEmpty
                                            ? user.displayName[0]
                                            : '?');
                                      },
                                    ),
                                  )
                                : Text(user.displayName.isNotEmpty
                                    ? user.displayName[0]
                                    : '?'),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 60,
                          child: Text(
                            user.displayName.split(' ')[0],
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
