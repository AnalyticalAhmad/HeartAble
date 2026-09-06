import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../core/network/token_store.dart';
import '../models/proposal_model.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class ProposalService {
  final ApiClient _apiClient;
  io.Socket? _socket;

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
        'received':
            receivedList.map((item) => ProposalModel.fromJson(item)).toList(),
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

  void initGlobalSocket(String userId, Function onUpdate,
      {Function? onProfileUpdate,
      Function? onMessageAlert,
      Function? onMatchRemoved}) {
    if (_socket != null) {
      _socket?.disconnect();
      _socket?.dispose();
    }

    _socket = io.io(
      ApiEndpoints.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': TokenStore.token})
          .disableAutoConnect()
          .build(),
    );

    _socket?.connect();

    _socket?.onConnect((_) {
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

    _socket?.on('newMessageAlert', (data) {
      if (onMessageAlert != null) onMessageAlert();
    });

    _socket?.on('matchRemoved', (data) {
      if (onMatchRemoved != null && data is Map) {
        onMatchRemoved(Map<String, dynamic>.from(data));
      }
    });
  }

  void disconnectSocket() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
