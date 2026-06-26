import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/profile_provider.dart';
import '../home/widgets/profile_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../providers/proposal_provider.dart';
import '../../core/utils/helpers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggestedMatches = ref.watch(suggestedMatchesProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Search Matches', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
          child: Column(
            children: [
              const SizedBox(height: AppSizes.p8),
              // Search input field
              TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by city, country, religion, or profession...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase().trim();
                  });
                },
              ),
              const SizedBox(height: AppSizes.p16),
              
              // Search results list
              Expanded(
                child: suggestedMatches.when(
                  data: (list) {
                    // Filter matching list details dynamically
                    final filteredList = list.where((item) {
                      final profile = item['profile'];
                      final city = profile.city.toLowerCase();
                      final country = profile.country.toLowerCase();
                      final religion = profile.religion.toLowerCase();
                      final profession = profile.profession.toLowerCase();
                      final name = profile.fullName.toLowerCase();

                      return city.contains(_searchQuery) ||
                          country.contains(_searchQuery) ||
                          religion.contains(_searchQuery) ||
                          profession.contains(_searchQuery) ||
                          name.contains(_searchQuery);
                    }).toList();

                    if (filteredList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 64, color: AppColors.textSecondary),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty ? 'No matches found.' : 'No matches found for "$_searchQuery".',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return ProfileCard(
                          profile: item['profile'],
                          disability: item['disability'],
                          matchPercentage: item['matchPercentage'],
                          isLiked: item['isLiked'] ?? false,
                          hasLikedMe: item['hasLikedMe'] ?? false,
                          isProposed: item['isProposed'] ?? false,
                          isMatched: item['isMatched'] ?? false,
                          conversationId: item['conversationId'],
                          requestToMeId: item['requestToMeId'],
                          onLikePressed: () {
                            ref.read(suggestedMatchesProvider.notifier).likeProfile(item['profile'].userId);
                          },
                          onCancelPressed: () {
                            ref.read(suggestedMatchesProvider.notifier).cancelInterest(item['profile'].userId);
                          },
                          onAcceptPressed: () async {
                            final id = item['requestToMeId'];
                            if (id != null) {
                              final success = await ref.read(proposalInboxProvider.notifier).respondToProposal(proposalId: id, status: 'Accepted');
                              if (success && context.mounted) {
                                Helpers.showSnackBar(context, 'Request Accepted! 💖');
                                ref.invalidate(suggestedMatchesProvider);
                              }
                            }
                          },
                        );
                      },
                    );
                  },
                  loading: () => const LoadingWidget(message: 'Searching matches...'),
                  error: (error, _) => CustomErrorWidget(
                    message: error.toString(),
                    onRetry: () => ref.read(suggestedMatchesProvider.notifier).loadSuggestions(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
