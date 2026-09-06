import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/profile_model.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/helpers.dart';
import '../../../routes/route_names.dart';

class ProfileCard extends StatelessWidget {
  final ProfileModel profile;
  final DisabilityInfoModel? disability;
  final int matchPercentage;
  final bool isLiked;
  final bool hasLikedMe;
  final String? requestToMeId;
  final bool isProposed;
  final bool isMatched;
  final String? conversationId;
  final VoidCallback onLikePressed;
  final VoidCallback? onCancelPressed;
  final VoidCallback? onAcceptPressed;
  final Future<void> Function()? onUnfriendPressed;

  const ProfileCard({
    super.key,
    required this.profile,
    this.disability,
    required this.matchPercentage,
    required this.isLiked,
    this.hasLikedMe = false,
    this.requestToMeId,
    required this.isProposed,
    this.isMatched = false,
    this.conversationId,
    required this.onLikePressed,
    this.onCancelPressed,
    this.onAcceptPressed,
    this.onUnfriendPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Generate initials for placeholder avatar
    final initials = profile.aboutMe.isNotEmpty
        ? profile.aboutMe.substring(0, 2).toUpperCase()
        : 'AK';

    // Choose ability category icon and colors
    IconData abilityIcon = Icons.accessibility_new_rounded;
    Color tagBg = AppColors.generalTagBg;
    Color tagText = AppColors.generalTagText;
    String tagLabel = 'Verified User';

    if (disability != null && disability!.disabilityCategory.isNotEmpty) {
      final mainCat = disability!.disabilityCategory.first;
      tagLabel = mainCat;

      if (disability!.wheelchairUser) {
        tagLabel = 'Wheelchair user';
        abilityIcon = Icons.accessible_rounded;
        tagBg = AppColors.physicalBg;
        tagText = AppColors.physicalText;
      } else if (mainCat == 'Hearing') {
        tagLabel = 'Hearing aid user';
        abilityIcon = Icons.hearing_rounded;
        tagBg = AppColors.hearingBg;
        tagText = AppColors.hearingText;
      } else if (mainCat == 'Visual') {
        tagLabel = 'Visual support';
        abilityIcon = Icons.visibility_rounded;
        tagBg = AppColors.visualBg;
        tagText = AppColors.visualText;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.p16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          RouteNames.profile,
          arguments: profile.userId,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar Circle with letters or photo
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.3),
                    backgroundImage: profile.profilePicture.isNotEmpty
                        ? NetworkImage(
                            '${ApiEndpoints.serverUrl}${profile.profilePicture}')
                        : null,
                    child: profile.profilePicture.isEmpty
                        ? Text(
                            initials,
                            style: const TextStyle(
                              fontSize: AppSizes.f18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSizes.p12),

                  // Name & Metadata
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              profile.fullName.isNotEmpty
                                  ? profile.fullName
                                  : 'User',
                              style: const TextStyle(
                                fontSize: AppSizes.f16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.verifiedBg,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: AppColors.verifiedText,
                                size: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.dateOfBirth} • ${profile.city}, ${profile.country} • ${profile.profession.isNotEmpty ? profile.profession : "Teacher"}',
                          style: const TextStyle(
                            fontSize: AppSizes.f12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),

                        // Physical capability soft tag
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.p8, vertical: AppSizes.p4),
                          decoration: BoxDecoration(
                            color: tagBg,
                            borderRadius: BorderRadius.circular(AppSizes.r8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(abilityIcon, size: 14, color: tagText),
                              const SizedBox(width: 4),
                              Text(
                                tagLabel,
                                style: TextStyle(
                                  fontSize: AppSizes.f12,
                                  color: tagText,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Match Percentage Card
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$matchPercentage%',
                        style: const TextStyle(
                          fontSize: AppSizes.f18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Text(
                        'match',
                        style: TextStyle(
                          fontSize: AppSizes.f10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p16),

              // Actions Row
              Row(
                children: [
                  // Matched users can disconnect here. The card itself opens
                  // the full profile for every user.
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        if (!isMatched) {
                          Navigator.pushNamed(
                            context,
                            RouteNames.profile,
                            arguments: profile.userId,
                          );
                          return;
                        }

                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.r12),
                            ),
                            title: Text(
                              'Unfriend ${profile.fullName}?',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: const Text(
                              'This will remove the match for both of you. Your existing conversation and messages will remain available.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton.icon(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.rejectedText,
                                ),
                                icon: const Icon(Icons.person_remove_outlined),
                                label: const Text('Unfriend'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await onUnfriendPressed?.call();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isMatched
                            ? AppColors.rejectedText
                            : AppColors.textPrimary,
                        minimumSize: const Size(0, 44),
                        side: BorderSide(
                          color: isMatched
                              ? AppColors.rejectedText
                              : Colors.grey.shade300,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                        ),
                      ),
                      child: Text(
                        isMatched ? 'Unfriend' : 'View Profile',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),

                  // Send Request / Sent / Accept Request Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (isMatched) {
                          if (conversationId != null) {
                            Navigator.pushNamed(context, RouteNames.chatRoom,
                                arguments: <String, dynamic>{
                                  'conversationId': conversationId,
                                  'recipientId': profile.userId,
                                  'recipientName': profile.fullName,
                                  'recipientPhoto': profile.profilePicture,
                                });
                          } else {
                            Helpers.showSnackBar(
                              context,
                              'Chat is not available yet. Try refreshing.',
                              isError: true,
                            );
                          }
                        } else if (hasLikedMe) {
                          if (onAcceptPressed != null) {
                            onAcceptPressed!();
                          }
                        } else if (isLiked) {
                          // Already sent — show cancel confirmation
                          showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.r12)),
                              title: const Text('Cancel Request?',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              content: const Text(
                                  'Are you sure you want to cancel this request? It will be removed from the other user as well.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('No',
                                      style: TextStyle(
                                          color: AppColors.textSecondary)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx, true);
                                    if (onCancelPressed != null) {
                                      onCancelPressed!();
                                    }
                                  },
                                  child: const Text('Yes, Cancel',
                                      style: TextStyle(
                                          color: AppColors.rejectedText,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        } else {
                          // Send new request
                          onLikePressed();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isMatched || hasLikedMe
                            ? AppColors.primary
                            : (isLiked
                                ? Colors.grey.shade100
                                : AppColors.primary),
                        foregroundColor: isMatched || hasLikedMe
                            ? Colors.white
                            : (isLiked ? AppColors.textPrimary : Colors.white),
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                        ),
                        side: isLiked && !hasLikedMe && !isMatched
                            ? BorderSide(color: Colors.grey.shade300)
                            : BorderSide.none,
                        elevation: isLiked && !hasLikedMe && !isMatched ? 0 : 2,
                      ),
                      icon: Icon(
                        isMatched
                            ? Icons.chat_bubble_outline_rounded
                            : (hasLikedMe
                                ? Icons.mail_rounded
                                : (isLiked
                                    ? Icons.check_circle
                                    : Icons.favorite_border_rounded)),
                        size: 18,
                        color: isMatched || hasLikedMe
                            ? Colors.white
                            : (isLiked ? Colors.teal : Colors.white),
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isMatched
                              ? 'Message'
                              : (hasLikedMe
                                  ? 'Accept Request'
                                  : (isLiked ? 'Sent' : 'Send Request')),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isMatched || hasLikedMe
                                ? Colors.white
                                : (isLiked
                                    ? AppColors.textPrimary
                                    : Colors.white),
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
