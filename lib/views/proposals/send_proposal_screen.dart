import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/proposal_provider.dart';
import '../../widgets/custom_button.dart';

class SendProposalScreen extends ConsumerStatefulWidget {
  final String receiverId;
  final String receiverName;

  const SendProposalScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  ConsumerState<SendProposalScreen> createState() => _SendProposalScreenState();
}

class _SendProposalScreenState extends ConsumerState<SendProposalScreen> {
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final List<String> _templates = [
    "Assalam-o-Alaikum, I read your story and felt a strong connection. I would love to connect and get to know you better. 😊",
    "Hello, I found your profile inspiring. Your independent mindset matches what I am looking for. Let's talk!",
    "Hi, I believe our partner preferences align well. I'd appreciate the opportunity to connect and learn about your journey.",
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _handleSend() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref.read(proposalInboxProvider.notifier).sendProposal(
            receiverId: widget.receiverId,
            message: _messageController.text.trim(),
          );

      if (success && mounted) {
        Helpers.showSnackBar(context, 'Matrimonial proposal sent successfully! 💌');
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(proposalInboxProvider).error ?? 'Failed to send proposal';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final proposalInbox = ref.watch(proposalInboxProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Send Proposal to ${widget.receiverName}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Start with a Warm Greeting 💌',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose a template below or write your own custom message.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 16),
                
                // Horizontal Templates list
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _templates.length,
                    itemBuilder: (context, index) {
                      final template = _templates[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _messageController.text = template;
                          });
                        },
                        child: Container(
                          width: 250,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppSizes.r12),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Text(
                            template,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                
                // Proposal Message input
                const Text(
                  'Your Proposal Message',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _messageController,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    hintText: 'Describe yourself, why you want to connect, and what you hope to discover together...',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please write a message to send';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                
                // Send button
                CustomButton(
                  text: '👉 Send Proposal',
                  isLoading: proposalInbox.isLoading,
                  onPressed: _handleSend,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
