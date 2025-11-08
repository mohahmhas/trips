import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mohamed_hassan_trips/core/helpers/extensions.dart';
import 'package:mohamed_hassan_trips/core/routing/routes.dart';
import 'package:mohamed_hassan_trips/core/theme/styles.dart';
import 'package:mohamed_hassan_trips/generated/assets.dart';
import 'package:responsive_framework/responsive_framework.dart';


class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final String userName;
  final String userImage;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onNotificationsPressed;

  const CustomAppBar({
    super.key,
    this.onMenuPressed,
    required this.userName,
    required this.userImage,
    this.onSettingsPressed,
    this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return AppBar(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          children: [
            if (isMobile) ...[
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: onMenuPressed,
              ),
              const SizedBox(width: 8),
            ],

            // Logo
            SvgPicture.asset(Assets.imagesLogo, width: 82, height: 40),

            const Spacer(),

            if (!isMobile) ...[
              _buildNavItem(context, 'Items'),
              _buildNavItem(context, 'Pricing'),
              _buildNavItem(context, 'Info'),
              _buildNavItem(context, 'Tasks'),
              _buildNavItem(context, 'Analytics'),
              const SizedBox(width: 24),
            ],

            // Icons (settings + notifications)
            InkWell(
              onTap: () {
                // ref.read(themeControllerProvider.notifier).toggleTheme();
                context.pussNamed(Routes.settingsScreen);
              },
              child: SvgPicture.asset(
                Assets.imagesSettings,
                width: 20,
                height: 18,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                  BlendMode.srcIn,
                ),
              ),
            ),
            SizedBox(
              width: 24,
            ),
            InkWell(
              onTap: () {},
              child: SvgPicture.asset(
                Assets.imagesNotification,
                width: 20,
                height: 18,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                  BlendMode.srcIn,
                ),
              ),
            ),

            const SizedBox(width: 16),

            // User image
            CircleAvatar(radius: 18, backgroundColor: Colors.grey.shade200,
                child: Text(userName[0].toUpperCase(),style: TextStyles.font18Medium(context)),),
            

            const SizedBox(width: 8),

            if (!isMobile)
              Text(userName, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: InkWell(
        onTap: () {
          // TODO: handle navigation
        },
        borderRadius: BorderRadius.circular(8),
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(44);
}
