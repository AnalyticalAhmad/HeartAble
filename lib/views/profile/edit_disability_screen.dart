import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/custom_button.dart';

class EditDisabilityScreen extends ConsumerStatefulWidget {
  const EditDisabilityScreen({super.key});

  @override
  ConsumerState<EditDisabilityScreen> createState() =>
      _EditDisabilityScreenState();
}

class _EditDisabilityScreenState extends ConsumerState<EditDisabilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _categories = [
    'Mobility',
    'Hearing',
    'Vision',
    'Speech',
    'Cognitive',
    'Chronic condition',
    'Dwarfism',
    'Other'
  ];
  final _otherController = TextEditingController();
  final _categoryDetailsController = TextEditingController();
  final _otherSupportController = TextEditingController();
  List<String> _selectedCategories = []; // Load properly below
  String _mobilitySupport = 'No support needed';

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final disabilityState = ref.read(currentProfileProvider).disability;
      if (disabilityState != null &&
          disabilityState.disabilityCategory.isNotEmpty) {
        _selectedCategories = List.from(disabilityState.disabilityCategory);
        _otherController.text = disabilityState.additionalNotes;
        _categoryDetailsController.text = disabilityState.categoryDetails;
        _otherSupportController.text = disabilityState.otherSupportDetails;
      } else {
        _selectedCategories = ['Mobility'];
      }
      _isInit = true;
    }
  }

  void _handleContinue() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategories.isEmpty) {
        Helpers.showSnackBar(
            context, 'Please select at least one ability need category',
            isError: true);
        return;
      }

      final success =
          await ref.read(currentProfileProvider.notifier).setupDisability(
                categories: _selectedCategories,
                description: _selectedCategories.contains('Mobility')
                    ? 'Mobility support: $_mobilitySupport'
                    : 'General support',
                wheelchair: _mobilitySupport == 'Wheelchair user' ||
                    _mobilitySupport == 'Wheelchair',
                independentLiving: true,
                notes: _selectedCategories.contains('Other')
                    ? _otherController.text.trim()
                    : '',
                categoryDetails: _categoryDetailsController.text.trim(),
                otherSupportDetails: _mobilitySupport == 'Other support'
                    ? _otherSupportController.text.trim()
                    : '',
              );

      if (success && mounted) {
        Helpers.showSnackBar(context, 'Disability info updated successfully!');
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(currentProfileProvider).error ??
            'Failed to save ability info';
        Helpers.showSnackBar(context, error, isError: true);
      }
    }
  }

  @override
  void dispose() {
    _otherController.dispose();
    _categoryDetailsController.dispose();
    _otherSupportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentProfileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Edit Disability Info',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p24, vertical: AppSizes.p16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSizes.p20),

                // Lock banner (matches mockup Image 6)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p16, vertical: AppSizes.p12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDE7), // Soft gold/yellow
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    border: Border.all(color: const Color(0xFFFFF59D)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          color: Color(0xFFF57F17), size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Only share what you are comfortable sharing. Every field here is optional.',
                          style: TextStyle(
                            color: Color(0xFF5D4037),
                            fontSize: AppSizes.f12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p24),

                if (_selectedCategories.isNotEmpty) ...[
                  const Text(
                    'More details (optional)',
                    style: TextStyle(
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p8),
                  TextFormField(
                    controller: _categoryDetailsController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Add any details you want to share',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSizes.p24),
                ],

                // Chip select heading
                const Text(
                  'Type of ability need (select all that apply) *',
                  style: TextStyle(
                    fontSize: AppSizes.f14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p12),

                // Category Chips (matches Image 6)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategories.contains(cat);
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.grey.shade50,
                      labelStyle: TextStyle(
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r24),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade200,
                        ),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedCategories.add(cat);
                          } else {
                            _selectedCategories.remove(cat);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSizes.p24),

                // Other text field
                if (_selectedCategories.contains('Other')) ...[
                  const Text(
                    'Please specify *',
                    style: TextStyle(
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p8),
                  TextFormField(
                    controller: _otherController,
                    decoration: InputDecoration(
                      hintText: 'Describe your ability need',
                      hintStyle: TextStyle(
                          color: Colors.grey.shade400, fontSize: AppSizes.f14),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                    validator: (value) {
                      if (_selectedCategories.contains('Other') &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Please specify your ability need';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.p32),
                ],

                // Mobility support dropdown (if Mobility is selected, matches Image 6)
                if (_selectedCategories.contains('Mobility')) ...[
                  const Text(
                    'Mobility support *',
                    style: TextStyle(
                      fontSize: AppSizes.f14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _mobilitySupport,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                              value: 'No support needed',
                              child: Text('No support needed')),
                          DropdownMenuItem(
                              value: 'Wheelchair user',
                              child: Text('Wheelchair user')),
                          DropdownMenuItem(
                              value: 'Crutches', child: Text('Crutches')),
                          DropdownMenuItem(
                              value: 'Walker', child: Text('Walker')),
                          DropdownMenuItem(
                              value: 'Other support',
                              child: Text('Other support')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _mobilitySupport = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  if (_mobilitySupport == 'Other support') ...[
                    const SizedBox(height: AppSizes.p16),
                    const Text('Other support details',
                        style: TextStyle(
                            fontSize: AppSizes.f14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: AppSizes.p8),
                    TextFormField(
                      controller: _otherSupportController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          hintText: 'Describe the support you need',
                          border: OutlineInputBorder()),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Please describe the other support'
                              : null,
                    ),
                  ],
                  const SizedBox(height: AppSizes.p32),
                ],

                CustomButton(
                  text: 'Save Changes',
                  onPressed: _handleContinue,
                  isLoading: profileState.isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
