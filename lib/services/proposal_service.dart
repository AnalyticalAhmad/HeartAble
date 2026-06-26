import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../models/proposal_model.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ProposalService {
  final ApiClient _apiClient;
  IO.Socket? _socket;

  ProposalService(this._apiClient);

  // Send a proposal message (Step 10)
  Future<ProposalModel> sendProposal({
    required String receiverId,
    required String message,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.sendProposal,
        data: {
          'receiverId': receiverId,
          'proposalMessage': message,
        },
      );
      return ProposalModel.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Get sent/received proposals lists (Step 11)
  Future<Map<String, List<ProposalModel>>> getProposals() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.getProposals);
      final data = response.data['data'];

      final List receivedList = data['received'] ?? [];
      final List sentList = data['sent'] ?? [];

      return {
        'received': receivedList.map((item) => ProposalModel.fromJson(item)).toList(),
        'sent': sentList.map((item) => ProposalModel.fromJson(item)).toList(),
      };
    } catch (e) {
      rethrow;
    }
  }

  // Respond Accept/Reject
  Future<void> respondToProposal({
    required String proposalId,
    required String status, // 'Accepted' | 'Rejected'
  }) async {
    try {
      await _apiClient.put(
        ApiEndpoints.respondProposal,
        data: {
          'proposalId': proposalId,
          'status': status,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Withdraw/Cancel a sent proposal
  Future<void> withdrawProposal({required String proposalId}) async {
    try {
      await _apiClient.delete(ApiEndpoints.withdrawProposal(proposalId));
    } catch (e) {
      rethrow;
    }
  }

  void initGlobalSocket(String userId, Function onUpdate, {Function? onProfileUpdate}) {
    if (_socket != null) {
      _socket?.disconnect();
      _socket?.dispose();
    }

    _socket = IO.io(
      ApiEndpoints.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket?.connect();

    _socket?.onConnect((_) {
      print('Global Socket Connected');
      _socket?.emit('joinGlobal', {'userId': userId});
    });

    _socket?.on('newProposalReceived', (data) {
      onUpdate();
    });

    _socket?.on('proposalUpdated', (data) {
      onUpdate();
    });

    _socket?.on('profileVerified', (data) {
      if (onProfileUpdate != null) onProfileUpdate();
    });

    _socket?.on('profileRejected', (data) {
      if (onProfileUpdate != null) onProfileUpdate();
    });
  }

  void disconnectSocket() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
