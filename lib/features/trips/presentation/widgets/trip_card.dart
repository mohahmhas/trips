import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mohamed_hassan_trips/core/theme/styles.dart';
import 'package:mohamed_hassan_trips/generated/assets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/trip.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TripCard extends StatelessWidget {
  final Trip trip;

  const TripCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 282,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme
            .of(context)
            .brightness == Brightness.dark
            ? ColorsManager.cardBackground : ColorsManager.cardBackgroundWhite,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black12,
            blurRadius: 4,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Stack(
        children: [

          /// -------------------- Cover Image --------------------
          Container(
            height: 182.53,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              width: double.infinity,
              imageUrl: trip.coverImage,
              fit: BoxFit.cover,

              placeholder: (context, url) =>
              const Center(
                child: CircularProgressIndicator(),
              ),

              errorWidget: (context, url, error) =>
              const Center(
                child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
              ),
            ),
          ),

          /// -------------------- Card Content --------------------
          Positioned(
            top: 142,
            child: Container(
              width: 400,
              height: 180,

              decoration: BoxDecoration(
                color: ColorsManager.cardBackground,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    ColorsManager.cardBackground.withOpacity(0.9),
                  ],
                  stops: [0.0, 0.23],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),

                  /// -------------------- Title --------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      trip.title,
                      style: TextStyles.font18PrimaryBold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// -------------------- Date Row --------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormatter.formatDateRange(
                            trip.dates.start,
                            trip.dates.end,
                          ),
                          style: Theme
                              .of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  /// -------------------- Divider --------------------
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    child: Divider(color: ColorsManager.divider),
                  ),

                  /// -------------------- Participants Avatars --------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _buildParticipantsAvatars(context),
                  ),
                ],
              ),
            ),
          ),

          /// -------------------- More Button (Top Right) --------------------
          Positioned(
            top: 8,
            right: 8,
            child: InkWell(
              onTap: () {},
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorsManager.cardBackground,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    Assets.imagesMoreHorizontal,
                    colorFilter: const ColorFilter.mode(
                      ColorsManager.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// -------------------- Status Button (Bottom Left on Image) --------------------
          Positioned(
            top: 156,
            left: 5,
            child: InkWell(
              onTap: () {},
              child: Container(
                width: 156,
                height: 28,
                margin:
                const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: ColorsManager.cardBackground,
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        trip.status,
                        style: TextStyles.font14RegularWhite(context),
                      ),
                      const SizedBox(width: 5),
                      SvgPicture.asset(
                        Assets.imagesChevronDown,
                        width: 16,
                        height: 16,
                        colorFilter: const ColorFilter.mode(
                          ColorsManager.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// -------------------- Participants Avatars Builder --------------------
  Widget _buildParticipantsAvatars(BuildContext context) {
    final participants = trip.participants.isEmpty
        ? [
      Participant(
        name: 'Emily Clarke',
        avatarUrl: 'https://randomuser.me/photos/1.jpg',
      ),
      Participant(
        name: 'Nina Müller',
        avatarUrl: 'https://randomuser.me/photos/5.jpg',
      ),
      Participant(
        name: 'Sofia Rossi',
        avatarUrl: 'https://randomuser.me/photos/21.jpg',
      ),
    ]
        : trip.participants;

    const maxVisible = 3;
    final visibleParticipants = participants.take(maxVisible).toList();
    final remainingCount = participants.length - maxVisible;

    return Row(
      children: [
        SizedBox(
          height: 32,
          width: (visibleParticipants.length * 20) + 12,
          child: Stack(
            children: visibleParticipants.asMap().entries.map((entry) {
              final index = entry.key;
              final participant = entry.value;

              return Positioned(
                left: index * 20.0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 0.3),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      participant.avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (remainingCount > 0) ...[
          const SizedBox(width: 8),
          Text(
            '+$remainingCount',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

}
