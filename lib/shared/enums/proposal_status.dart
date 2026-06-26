enum ProposalStatus {
  pending,
  accepted,
  rejected,
}

extension ProposalStatusExtension on ProposalStatus {
  String get name {
    switch (this) {
      case ProposalStatus.pending:
        return 'Pending';
      case ProposalStatus.accepted:
        return 'Accepted';
      case ProposalStatus.rejected:
        return 'Rejected';
    }
  }
}
