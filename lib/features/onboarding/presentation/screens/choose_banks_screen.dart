import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/supported_banks.dart';
import '../providers/selected_banks_providers.dart';

/// Onboarding screen 4: the user ticks the banks and wallets to watch.
/// Picking none is allowed (for example, someone who only uses cash).
class ChooseBanksScreen extends ConsumerStatefulWidget {
  const ChooseBanksScreen({super.key, required this.next});

  /// The screen to open after "Continue".
  final Widget next;

  @override
  ConsumerState<ChooseBanksScreen> createState() => _ChooseBanksScreenState();
}

class _ChooseBanksScreenState extends ConsumerState<ChooseBanksScreen> {
  final Set<String> _selected = {};

  Future<void> _continue() async {
    // Keep the order of the list, not the order of tapping.
    final ids = [
      for (final bank in supportedBanks)
        if (_selected.contains(bank.id)) bank.id,
    ];
    await ref.read(selectedBanksRepositoryProvider).saveSelected(ids);
    if (!mounted) return;
    // Replace, not push: the back button must not return here.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    const Text(
                      'Choose your banks',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandWordmark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tick the banks and wallets you use. PaisaPatri only '
                      'watches these. You can change this later.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    for (final bank in supportedBanks)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        color: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: CheckboxListTile(
                          value: _selected.contains(bank.id),
                          activeColor: AppColors.brandPrimary,
                          title: Text(bank.name),
                          onChanged: (checked) => setState(() {
                            if (checked ?? false) {
                              _selected.add(bank.id);
                            } else {
                              _selected.remove(bank.id);
                            }
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _continue,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
