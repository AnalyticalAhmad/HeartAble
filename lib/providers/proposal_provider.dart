import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../services/proposal_service.dart';
import '../models/proposal_model.dart';

// 1. Proposal Service Provider
final proposalServiceProvider = Provider<ProposalService>((ref) {
  return ProposalService(ref.watch(apiClientProvider));
});

// 2. Proposal Inbox State Class
class ProposalInboxState {
  final List<ProposalModel> received;
  final List<ProposalModel> sent;
  final bool isLoading;
  final String? error;

  ProposalInboxState({
    this.received = const [],
    this.sent = const [],
    this.isLoading = false,
    this.error,
  });

  ProposalInboxState copyWith({
    List<ProposalModel>? received,
    List<ProposalModel>? sent,
    bool? isLoading,
    String? error,
  }) {
    return ProposalInboxState(
      received: received ?? this.received,
      sent: sent ?? this.sent,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// 3. Proposal Inbox Notifier
class ProposalInboxNotifier extends StateNotifier<ProposalInboxState> {
  final ProposalService _proposalService;

  ProposalInboxNotifier(this._proposalService) : super(ProposalInboxState()) {
    fetchInbox();
  }

  void initRealTimeUpdates(
    String userId, {
    Function? onProfileUpdate,
    Function? onMessageAlert,
    Function? onMatchRemoved,
  }) {
    _proposalService.initGlobalSocket(userId, () {
      // Refresh inbox when real-time updates arrive
      fetchInbox();
    },
        onProfileUpdate: onProfileUpdate,
        onMessageAlert: onMessageAlert,
        onMatchRemoved: onMatchRemoved);
  }

  @override
  void dispose() {
    _proposalService.disconnectSocket();
    super.dispose();
  }

  Future<void> fetchInbox() async {
    state = state.copyWith(isLoading: true);
    try {
      final inbox = await _proposalService.getProposals();
      state = ProposalInboxState(
        received: inbox['received'] ?? [],
        sent: inbox['sent'] ?? [],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  // Send a proposal
  Future<bool> sendProposal(
      {required String receiverId, required String message}) async {
    state = state.copyWith(isLoading: true);
    try {
      await _proposalService.sendProposal(
          receiverId: receiverId, message: message);
      await fetchInbox(); // Reload
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Respond: Accept or Reject
  Future<bool> respondToProposal(
      {required String proposalId, required String status}) async {
    state = state.copyWith(isLoading: true);
    try {
      await _proposalService.respondToProposal(
          proposalId: proposalId, status: status);
      await fetchInbox(); // Reload
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Withdraw/Cancel a sent proposal
  Future<bool> withdrawProposal({required String proposalId}) async {
    state = state.copyWith(isLoading: true);
    try {
      await _proposalService.withdrawProposal(proposalId: proposalId);
      await fetchInbox(); // Reload
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }
}

final proposalInboxProvider =
    StateNotifierProvider<ProposalInboxNotifier, ProposalInboxState>((ref) {
  return ProposalInboxNotifier(ref.watch(proposalServiceProvider));
});
