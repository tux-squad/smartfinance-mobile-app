import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/sf_kanban_tab_bar.dart';
import '../../../../core/presentation/widgets/sf_page_header.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../catalog/domain/entities/vehicle.dart';
import '../../../crm/domain/entities/crm_entities.dart';
import '../../domain/entities/financing_entities.dart';
import '../controllers/applications_controller.dart';
import '../providers/financing_providers.dart';

/// Buyer Applications hub displaying submitted Credit Applications and
/// scheduled Dealership Test Drives with a minimalist collapsible header.
class ApplicationsPage extends ConsumerStatefulWidget {
  const ApplicationsPage({super.key});

  @override
  ConsumerState<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends ConsumerState<ApplicationsPage>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0; // 0 = Credits, 1 = Test Drives
  late final TabController _kanbanTabController;

  @override
  void initState() {
    super.initState();
    _kanbanTabController = TabController(length: 2, vsync: this)
      ..addListener(_handleTabChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(applicationsControllerProvider.notifier).loadInitial();
    });
  }

  void _handleTabChange() {
    if (_kanbanTabController.index != _selectedTab && mounted) {
      setState(() => _selectedTab = _kanbanTabController.index);
    }
  }

  @override
  void dispose() {
    _kanbanTabController.removeListener(_handleTabChange);
    _kanbanTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationsControllerProvider);
    final controller = ref.read(applicationsControllerProvider.notifier);
    final colors = Theme.of(context).extension<SmartFinanceColors>() ??
        SmartFinanceColors.light;

    ref.listen<ApplicationsState>(applicationsControllerProvider, (prev, next) {
      if (next.infoMessage != null && next.infoMessage != prev?.infoMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.infoMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.brandNavy,
          ),
        );
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: colors.danger,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.surface50,
      body: SfCollapsibleHeaderBody(
        header: SfPageHeader(
          title: 'Applications',
          subtitle: 'Credit applications & test drive bookings',
          actions: [
            _HeaderNewButton(
              label: _selectedTab == 0 ? 'Apply' : 'Book',
              onTap: () => _selectedTab == 0
                  ? _openNewApplicationSheet(context, state)
                  : _openScheduleTestDriveSheet(context, state),
            ),
          ],
        ),
        body: Column(
          children: [
            SfKanbanTabBar(
              controller: _kanbanTabController,
              tabs: [
                SfKanbanTabItem(
                  label: 'Credits',
                  count: state.applications.length,
                ),
                SfKanbanTabItem(
                  label: 'Test Drives',
                  count: state.testDrives.length,
                ),
              ],
            ),
            Expanded(
              child: state.isLoading &&
                      state.applications.isEmpty &&
                      state.testDrives.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _kanbanTabController,
                      children: [
                        RefreshIndicator(
                          onRefresh: () => controller.loadInitial(),
                          child: _CreditsList(
                            key: const ValueKey('credits_tab'),
                            items: state.applications,
                            state: state,
                            colors: colors,
                            onNewApplication: () =>
                                _openNewApplicationSheet(context, state),
                          ),
                        ),
                        RefreshIndicator(
                          onRefresh: () => controller.loadInitial(),
                          child: _TestDrivesList(
                            key: const ValueKey('test_drives_tab'),
                            items: state.testDrives,
                            state: state,
                            colors: colors,
                            onBookTestDrive: () =>
                                _openScheduleTestDriveSheet(context, state),
                            onCancel: (id) => controller.cancelTestDrive(id),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNewApplicationSheet(
    BuildContext context,
    ApplicationsState state,
  ) async {
    if (state.vehicles.isEmpty || state.financialEntities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicles or financial entities not loaded yet.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    var selectedVehicleId = state.vehicles.first.id;
    var selectedBankId = state.financialEntities.first.id;
    var selectedTerm = 48;
    var selectedEmployment = 'EMPLOYED';
    final amountCtrl = TextEditingController(
      text: (state.vehicles.first.priceAmount * 0.8).toStringAsFixed(0),
    );
    final incomeCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isSubmitting =
                ref.watch(applicationsControllerProvider).isSubmitting;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  16 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.surface200,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'New Credit Application',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandNavy,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: selectedVehicleId,
                        dropdownColor: AppColors.surface0,
                        decoration: const InputDecoration(labelText: 'Vehicle'),
                        items: state.vehicles
                            .map(
                              (v) => DropdownMenuItem(
                                value: v.id,
                                child: Text(
                                  v.displayName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) {
                          if (val == null) return;
                          final v = state.vehicleById(val);
                          setModalState(() {
                            selectedVehicleId = val;
                            if (v != null) {
                              amountCtrl.text =
                                  (v.priceAmount * 0.8).toStringAsFixed(0);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedBankId,
                        decoration: const InputDecoration(
                          labelText: 'Financial Entity',
                        ),
                        items: state.financialEntities
                            .map(
                              (b) => DropdownMenuItem(
                                value: b.id,
                                child: Text(
                                  b.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedBankId = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: amountCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText:
                                    'Amount (${state.vehicleById(selectedVehicleId)?.currency ?? 'USD'})',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: incomeCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Monthly Income',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: selectedTerm,
                              decoration: const InputDecoration(
                                labelText: 'Term',
                              ),
                              items: [24, 36, 48, 60]
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text('$m months'),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => selectedTerm = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedEmployment,
                              decoration: const InputDecoration(
                                labelText: 'Employment',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'EMPLOYED',
                                  child: Text('Employed'),
                                ),
                                DropdownMenuItem(
                                  value: 'SELF_EMPLOYED',
                                  child: Text('Self-employed'),
                                ),
                                DropdownMenuItem(
                                  value: 'BUSINESS_OWNER',
                                  child: Text('Business'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => selectedEmployment = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  final amount =
                                      double.tryParse(amountCtrl.text.trim()) ??
                                          0;
                                  final income =
                                      double.tryParse(incomeCtrl.text.trim()) ??
                                          0;
                                  final currency =
                                      state.vehicleById(selectedVehicleId)
                                              ?.currency ??
                                          'USD';
                                  final ok = await ref
                                      .read(applicationsControllerProvider
                                          .notifier)
                                      .submitCreditApplication(
                                        vehicleId: selectedVehicleId,
                                        financialEntityId: selectedBankId,
                                        requestedAmount: amount,
                                        termMonths: selectedTerm,
                                        monthlyIncome: income,
                                        currency: currency,
                                        employmentStatus: selectedEmployment,
                                      );
                                  if (ok && sheetCtx.mounted) {
                                    Navigator.of(sheetCtx).pop();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            foregroundColor: AppColors.surface0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isSubmitting
                                ? 'Submitting...'
                                : 'Submit Application',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openScheduleTestDriveSheet(
    BuildContext context,
    ApplicationsState state,
  ) async {
    if (state.vehicles.isEmpty || state.dealerships.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicles or dealerships not loaded yet.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    var selectedVehicleId = state.vehicles.first.id;
    var selectedDealershipId = state.dealerships.first.id;
    var selectedDate = DateTime.now().add(const Duration(days: 1));
    DateTime? selectedSlot;
    var reminderConsent = true;
    final notesCtrl = TextEditingController();

    await ref.read(applicationsControllerProvider.notifier).loadSuggestedSlots(
          dealershipId: selectedDealershipId,
          date: selectedDate,
        );

    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final appState = ref.watch(applicationsControllerProvider);
            final slots = appState.suggestedSlots;
            selectedSlot ??= slots.isNotEmpty ? slots.first : null;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  16 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.surface200,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Schedule Test Drive',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandNavy,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: selectedVehicleId,
                        dropdownColor: AppColors.surface0,
                        decoration: const InputDecoration(labelText: 'Vehicle'),
                        items: state.vehicles
                            .map(
                              (v) => DropdownMenuItem(
                                value: v.id,
                                child: Text(
                                  v.displayName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedVehicleId = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedDealershipId,
                        dropdownColor: AppColors.surface0,
                        decoration: const InputDecoration(
                          labelText: 'Dealership',
                        ),
                        items: state.dealerships
                            .map(
                              (d) => DropdownMenuItem(
                                value: d.id,
                                child: Text(
                                  d.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (val) async {
                          if (val == null) return;
                          setModalState(() {
                            selectedDealershipId = val;
                            selectedSlot = null;
                          });
                          await ref
                              .read(applicationsControllerProvider.notifier)
                              .loadSuggestedSlots(
                                dealershipId: val,
                                date: selectedDate,
                              );
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text(
                            DateFormat('MMMM yyyy').format(selectedDate),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandNavy,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: selectedDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 60)),
                                builder: (pickerCtx, child) {
                                  return Theme(
                                    data: Theme.of(pickerCtx).copyWith(
                                      colorScheme: Theme.of(pickerCtx)
                                          .colorScheme
                                          .copyWith(
                                            primary: AppColors.brandPrimary,
                                            onPrimary: AppColors.surface0,
                                            surface: AppColors.surface0,
                                            onSurface: AppColors.brandNavy,
                                          ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setModalState(() {
                                  selectedDate = picked;
                                  selectedSlot = null;
                                });
                                await ref
                                    .read(
                                      applicationsControllerProvider.notifier,
                                    )
                                    .loadSuggestedSlots(
                                      dealershipId: selectedDealershipId,
                                      date: picked,
                                    );
                              }
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.brandPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                            icon: const Icon(
                              Icons.calendar_month_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'Calendar',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _HorizontalDateStrip(
                        selectedDate: selectedDate,
                        onSelectDate: (picked) async {
                          setModalState(() {
                            selectedDate = picked;
                            selectedSlot = null;
                          });
                          await ref
                              .read(applicationsControllerProvider.notifier)
                              .loadSuggestedSlots(
                                dealershipId: selectedDealershipId,
                                date: picked,
                              );
                        },
                      ),
                      const SizedBox(height: 14),
                      if (appState.isLoadingSlots)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (slots.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.surface200),
                          ),
                          child: const Text(
                            'No suggested slots available for this date. Try another day.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.surface700,
                            ),
                          ),
                        )
                      else
                        _CategorizedTimeGrid(
                          slots: slots,
                          selectedSlot: selectedSlot,
                          onSelectSlot: (slot) =>
                              setModalState(() => selectedSlot = slot),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: notesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: reminderConsent,
                        activeTrackColor: AppColors.brandPrimary,
                        title: const Text(
                          'Send reminder before appointment',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandNavy,
                          ),
                        ),
                        subtitle: const Text(
                          'Receive an email/push notification prior to your slot',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.surface700,
                          ),
                        ),
                        onChanged: (val) =>
                            setModalState(() => reminderConsent = val),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: FilledButton(
                          onPressed: appState.isSubmitting || selectedSlot == null
                              ? null
                              : () async {
                                  final ok = await ref
                                      .read(applicationsControllerProvider
                                          .notifier)
                                      .scheduleTestDrive(
                                        vehicleId: selectedVehicleId,
                                        dealershipId: selectedDealershipId,
                                        scheduledDateTime: selectedSlot!,
                                        notes: notesCtrl.text,
                                        reminderConsent: reminderConsent,
                                      );
                                  if (ok && sheetCtx.mounted) {
                                    Navigator.of(sheetCtx).pop();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            foregroundColor: AppColors.surface0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            appState.isSubmitting
                                ? 'Scheduling...'
                                : 'Confirm Booking',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HeaderNewButton extends StatelessWidget {
  const _HeaderNewButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: AppColors.surface0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: const Icon(Icons.add_rounded, size: 17),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _CreditsList extends StatelessWidget {
  const _CreditsList({
    required this.items,
    required this.state,
    required this.colors,
    required this.onNewApplication,
    super.key,
  });

  final List<CreditApplication> items;
  final ApplicationsState state;
  final SmartFinanceColors colors;
  final VoidCallback onNewApplication;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 108),
        children: [
          _EmptyStateCard(
            icon: Icons.assignment_outlined,
            title: 'No Credit Applications',
            subtitle:
                'Submit a financing application from the simulator or create one here.',
            buttonLabel: 'New Credit Application',
            onAction: onNewApplication,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = items[index];
        final vehicle = state.vehicleById(app.vehicleId);
        final bank = state.bankById(app.financialEntityId);
        return _CreditApplicationCard(
          application: app,
          vehicle: vehicle,
          bankName: bank?.name ?? 'Partner Bank',
          colors: colors,
        );
      },
    );
  }
}

class _CreditApplicationCard extends StatelessWidget {
  const _CreditApplicationCard({
    required this.application,
    required this.vehicle,
    required this.bankName,
    required this.colors,
  });

  final CreditApplication application;
  final Vehicle? vehicle;
  final String bankName;
  final SmartFinanceColors colors;

  Color _statusColor(String status) {
    return switch (status.toUpperCase()) {
      'APPROVED' => colors.success,
      'REJECTED' => colors.danger,
      'UNDER_REVIEW' || 'PENDING' => colors.warning,
      _ => AppColors.brandPrimary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(application.status);
    final amountFormatted = NumberFormat.currency(
      symbol: '${application.currency} ',
      decimalDigits: 0,
    ).format(application.requestedAmount);
    final imgUrl = vehicle?.images.isNotEmpty == true
        ? vehicle!.images.first
        : vehicle?.imagePath;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniVehicleThumb(imageUrl: imgUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle?.displayName ?? 'Vehicle Financing',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bankName,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.surface700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  application.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: AppColors.surface100),
          Row(
            children: [
              Expanded(
                child: _CardMetric(label: 'Requested', value: amountFormatted),
              ),
              Expanded(
                child: _CardMetric(
                  label: 'Term',
                  value: '${application.termMonths} mos',
                ),
              ),
              Expanded(
                child: _CardMetric(
                  label: 'Submitted',
                  value: DateFormat('MMM d').format(application.createdAt),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TestDrivesList extends StatelessWidget {
  const _TestDrivesList({
    required this.items,
    required this.state,
    required this.colors,
    required this.onBookTestDrive,
    required this.onCancel,
    super.key,
  });

  final List<TestDrive> items;
  final ApplicationsState state;
  final SmartFinanceColors colors;
  final VoidCallback onBookTestDrive;
  final ValueChanged<String> onCancel;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 108),
        children: [
          _EmptyStateCard(
            icon: Icons.event_available_outlined,
            title: 'No Test Drives Scheduled',
            subtitle:
                'Book a test drive slot at a partner dealership to try your next car.',
            buttonLabel: 'Schedule Test Drive',
            onAction: onBookTestDrive,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final drive = items[index];
        final vehicle = state.vehicleById(drive.vehicleId);
        final dealer = state.dealershipById(drive.dealershipId);
        return _TestDriveCard(
          testDrive: drive,
          vehicle: vehicle,
          dealershipName: dealer?.name ?? 'Partner Dealership',
          colors: colors,
          onCancel: () => onCancel(drive.id),
        );
      },
    );
  }
}

class _TestDriveCard extends StatelessWidget {
  const _TestDriveCard({
    required this.testDrive,
    required this.vehicle,
    required this.dealershipName,
    required this.colors,
    required this.onCancel,
  });

  final TestDrive testDrive;
  final Vehicle? vehicle;
  final String dealershipName;
  final SmartFinanceColors colors;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final imgUrl = vehicle?.images.isNotEmpty == true
        ? vehicle!.images.first
        : vehicle?.imagePath;
    final isCancelled = testDrive.status.toUpperCase() == 'CANCELLED';
    final statusColor = isCancelled
        ? colors.danger
        : (testDrive.status.toUpperCase() == 'CONFIRMED'
            ? colors.success
            : AppColors.brandPrimary);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniVehicleThumb(imageUrl: imgUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle?.displayName ?? 'Vehicle Test Drive',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dealershipName,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.surface700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  testDrive.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.surface100),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  DateFormat('EEE, MMM d · HH:mm')
                      .format(testDrive.scheduledDateTime),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandNavy,
                  ),
                ),
              ),
              if (!isCancelled)
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.danger,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          if (testDrive.notes != null && testDrive.notes!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              testDrive.notes!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.surface700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniVehicleThumb extends StatelessWidget {
  const _MiniVehicleThumb({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final valid = imageUrl != null && imageUrl!.startsWith('http');
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 52,
        height: 40,
        color: AppColors.primary50,
        child: valid
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 20,
                  color: AppColors.primary400,
                ),
              )
            : const Icon(
                Icons.directions_car_filled_rounded,
                size: 20,
                color: AppColors.primary400,
              ),
      ),
    );
  }
}

class _CardMetric extends StatelessWidget {
  const _CardMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.surface700),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.brandNavy,
          ),
        ),
      ],
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface0,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surface200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: AppColors.brandPrimary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.brandNavy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.surface700),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _HorizontalDateStrip extends StatelessWidget {
  const _HorizontalDateStrip({
    required this.selectedDate,
    required this.onSelectDate,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    final days = List.generate(7, (i) => base.add(Duration(days: i)));

    return SizedBox(
      height: 68,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = days[index];
          final isSelected = day.year == selectedDate.year &&
              day.month == selectedDate.month &&
              day.day == selectedDate.day;
          return GestureDetector(
            onTap: () => onSelectDate(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 54,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandPrimary : AppColors.surface50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandPrimary
                      : AppColors.surface200,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(day).toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.primary200
                          : AppColors.surface700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? AppColors.surface0
                          : AppColors.brandNavy,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategorizedTimeGrid extends StatelessWidget {
  const _CategorizedTimeGrid({
    required this.slots,
    required this.selectedSlot,
    required this.onSelectSlot,
  });

  final List<DateTime> slots;
  final DateTime? selectedSlot;
  final ValueChanged<DateTime> onSelectSlot;

  @override
  Widget build(BuildContext context) {
    final morning = slots.where((s) => s.hour < 12).toList(growable: false);
    final afternoon = slots
        .where((s) => s.hour >= 12 && s.hour < 18)
        .toList(growable: false);
    final evening = slots.where((s) => s.hour >= 18).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Time (1-hour slots)',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.surface700,
          ),
        ),
        if (morning.isNotEmpty) ...[
          const SizedBox(height: 10),
          _TimePeriodSection(
            title: 'MORNING',
            icon: Icons.wb_sunny_outlined,
            slots: morning,
            selectedSlot: selectedSlot,
            onSelectSlot: onSelectSlot,
          ),
        ],
        if (afternoon.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TimePeriodSection(
            title: 'AFTERNOON',
            icon: Icons.wb_twilight_rounded,
            slots: afternoon,
            selectedSlot: selectedSlot,
            onSelectSlot: onSelectSlot,
          ),
        ],
        if (evening.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TimePeriodSection(
            title: 'EVENING',
            icon: Icons.nights_stay_outlined,
            slots: evening,
            selectedSlot: selectedSlot,
            onSelectSlot: onSelectSlot,
          ),
        ],
      ],
    );
  }
}

class _TimePeriodSection extends StatelessWidget {
  const _TimePeriodSection({
    required this.title,
    required this.icon,
    required this.slots,
    required this.selectedSlot,
    required this.onSelectSlot,
  });

  final String title;
  final IconData icon;
  final List<DateTime> slots;
  final DateTime? selectedSlot;
  final ValueChanged<DateTime> onSelectSlot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.surface700),
            const SizedBox(width: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.surface700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: slots.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: 44,
          ),
          itemBuilder: (context, index) {
            final slot = slots[index];
            final isSelected = selectedSlot == slot;
            return GestureDetector(
              onTap: () => onSelectSlot(slot),
              child: AnimatedScale(
                scale: isSelected ? 1.02 : 1.0,
                duration: const Duration(milliseconds: 160),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brandPrimary
                        : AppColors.surface50,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.brandPrimary
                          : AppColors.surface200,
                    ),
                  ),
                  child: Text(
                    DateFormat('HH:mm').format(slot),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.surface0
                          : AppColors.brandNavy,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
