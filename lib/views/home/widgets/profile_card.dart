import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/profile_model.dart';
import '../../../core/network/api_endpoints.dart';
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
                      ? NetworkImage('${ApiEndpoints.serverUrl}${profile.profilePicture}')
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
                            profile.fullName.isNotEmpty ? profile.fullName : 'User',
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
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p8, vertical: AppSizes.p4),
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
                // View Profile button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, RouteNames.profile, arguments: profile.userId);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                      ),
                    ),
                    child: const Text('View Profile', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: AppSizes.p8),
                
                // Send Request / Sent / Accept Request Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (isMatched) {
                        if (conversationId != null) {
                          Navigator.pushNamed(
                            context, 
                            RouteNames.chatRoom,
                            arguments: {
                              'conversationId': conversationId,
                              'recipientId': profile.userId,
                              'recipientName': profile.fullName,
                              'recipientPhoto': profile.profilePicture,
                            }
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Chat is not available yet. Try refreshing.'))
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                            title: const Text('Cancel Request?', style: TextStyle(fontWeight: FontWeight.bold)),
                            content: const Text('Are you sure you want to cancel this request? It will be removed from the other user as well.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('No', style: TextStyle(color: AppColors.textSecondary)),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx, true);
                                  if (onCancelPressed != null) {
                                    onCancelPressed!();
                                  }
                                },
                                child: const Text('Yes, Cancel', style: TextStyle(color: AppColors.rejectedText, fontWeight: FontWeight.bold)),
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
                      backgroundColor: isMatched || hasLikedMe ? AppColors.primary : (isLiked ? Colors.grey.shade100 : AppColors.primary),
                      foregroundColor: isMatched || hasLikedMe ? Colors.white : (isLiked ? AppColors.textPrimary : Colors.white),
                      minimumSize: const Size(110, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                      ),
                      side: isLiked && !hasLikedMe && !isMatched ? BorderSide(color: Colors.grey.shade300) : BorderSide.none,
                      elevation: isLiked && !hasLikedMe && !isMatched ? 0 : 2,
                    ),
                    icon: Icon(
                      isMatched ? Icons.chat_bubble_outline_rounded : (hasLikedMe ? Icons.mail_rounded : (isLiked ? Icons.check_circle : Icons.favorite_border_rounded)),
                      size: 18,
                      color: isMatched || hasLikedMe ? Colors.white : (isLiked ? Colors.teal : Colors.white),
                    ),
                    label: Text(
                      isMatched ? 'Message' : (hasLikedMe ? 'Accept Request' : (isLiked ? 'Sent' : 'Send Request')),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isMatched || hasLikedMe ? Colors.white : (isLiked ? AppColors.textPrimary : Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
