import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../home/customer_home_api.dart';
import '../home/customer_home_provider.dart';
import '../home/customer_home_view.dart';
import '../menu/menu_provider.dart';
import '../profile/customer_address_fields.dart';
import '../profile/customer_profile_provider.dart';
import 'customer_services_provider.dart';
import 'order_confirmed_view.dart';


class CustomerServicesView extends StatefulWidget {
  const CustomerServicesView({super.key});

  @override
  State<CustomerServicesView> createState() => _CustomerServicesViewState();
}

class _CustomerServicesViewState extends State<CustomerServicesView> {
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<CustomerHomeProvider>().loadHomepage(
          context.read<CustomerHomeApi>(),
          accessToken: context.read<AuthSessionProvider>().accessToken,
          forceReload: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<CustomerHomeProvider>();

    if (!homeProvider.hasLoadedHomepage && homeProvider.homepageError == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!homeProvider.hasLoadedHomepage && homeProvider.homepageError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                homeProvider.homepageError!,
                textAlign: TextAlign.center,
                style: AppTypography.description,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => unawaited(
                  homeProvider.loadHomepage(
                    context.read<CustomerHomeApi>(),
                    accessToken: context
                        .read<AuthSessionProvider>()
                        .accessToken,
                    forceReload: true,
                  ),
                ),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (!homeProvider.hasPurchasedProducts) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomerPackageBrowseView(
                  selectedFilter: homeProvider.selectedPackageFilter,
                  onFilterChanged: homeProvider.setPackageFilter,
                  showNoActiveServicesMessage: true,
                  packages: homeProvider.availablePackages,
                  onPackagePurchased: () =>
                      context.read<MenuProvider>().selectTab(0),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final provider = context.watch<CustomerServicesProvider>();
    final profileProvider = context.watch<CustomerProfileProvider>();
    final selectedPackage =
        homeProvider.selectedPackage ?? homeProvider.purchasedPackages.first;
    final utility = _utilityForPackage(selectedPackage);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Customer Service', style: AppTypography.pageTitle),
              const SizedBox(height: 5),
              const Text(
                'Manage your service in one place.',
                style: AppTypography.description,
              ),
              const SizedBox(height: 20),
              _PurchasedProductSelector(
                packages: homeProvider.purchasedPackages,
                selectedPackage: selectedPackage,
                onSelected: homeProvider.selectPackage,
              ),
              const SizedBox(height: 18),
              if (utility == null)
                const Text(
                  'Service requests are not available for this product yet.',
                  style: AppTypography.description,
                )
              else ...[
                _RefillCard(
                  utility: utility,
                  package: selectedPackage,
                  quantity: provider.quantity,
                  onIncrement: provider.incrementQuantity,
                  onDecrement: provider.decrementQuantity,
                ),
                const SizedBox(height: 18),
                _DeliveryDetails(
                  address: _deliveryAddressSummary(profileProvider),
                  selectedDate: provider.selectedDeliveryDate,
                  selectedTimeSlot: provider.selectedTimeSlot,
                  onDateSelected: provider.selectDeliveryDate,
                  onTimeSlotSelected: provider.selectTimeSlot,
                  onChooseDate: () => _selectDeliveryDate(context, provider),
                  onChangeAddress: () =>
                      _changeAddress(context, profileProvider),
                ),
                const SizedBox(height: 16),
                const _DeliveryNote(),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('service-review-order'),
                  onPressed: () => _reviewOrder(context, provider),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: const Text(
                    'Review Order',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDeliveryDate(
    BuildContext context,
    CustomerServicesProvider provider,
  ) async {
    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day + 1);
    final lastDate = firstDate.add(const Duration(days: 365));
    final currentDate = provider.selectedDeliveryDate;
    final initialDate =
        currentDate == null ||
            currentDate.isBefore(firstDate) ||
            currentDate.isAfter(lastDate)
        ? firstDate
        : currentDate;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colors.copyWith(
              primary: AppColors.accent,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.navy,
            ),
          ),
          child: child!,
        );
      },
    );
    if (!context.mounted || selectedDate == null) {
      return;
    }

    provider.selectDeliveryDate(selectedDate);
  }

  Future<void> _changeAddress(
    BuildContext context,
    CustomerProfileProvider profileProvider,
  ) async {
    final address = await showModalBottomSheet<_DeliveryAddress>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.navy,
      builder: (context) => _DeliveryAddressSheet(
        initialCity: profileProvider.city ?? 'Accra',
        initialRegion: profileProvider.region ?? 'Greater Accra',
        initialAddress: profileProvider.address.isEmpty
            ? 'Estate B14, Cantonments Gardens'
            : profileProvider.address,
      ),
    );
    if (!context.mounted || address == null) {
      return;
    }

    profileProvider
      ..setCity(address.city)
      ..setRegion(address.region)
      ..setAddress(address.address);
  }

  static String _deliveryAddressSummary(CustomerProfileProvider provider) {
    final parts = <String>[];
    if (provider.address.trim().isNotEmpty) {
      parts.add(provider.address.trim());
    }
    final city = provider.city?.trim();
    if (city != null && city.isNotEmpty) {
      parts.add(city);
    }
    final region = provider.region?.trim();
    if (region != null && region.isNotEmpty) {
      parts.add(region);
    }

    return parts.isEmpty
        ? 'Estate B14, Cantonments Gardens, Accra'
        : parts.join(', ');
  }

  void _reviewOrder(BuildContext context, CustomerServicesProvider provider) {
    final validationMessage = switch ((
      provider.selectedDeliveryDate,
      provider.selectedTimeSlot,
      provider.quantity,
    )) {
      (_, _, final quantity) when quantity < 1 =>
        'Choose a quantity before continuing.',
      (null, _, _) => 'Select a delivery date before continuing.',
      (_, null, _) => 'Select a delivery time slot before continuing.',
      _ => null,
    };

    if (validationMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(validationMessage)));
      return;
    }

    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const OrderConfirmedView()));
  }
}

UtilityType? _utilityForPackage(CustomerHomePackage package) {
  return switch (package.serviceType.toUpperCase()) {
    'GAS' => UtilityType.gas,
    'WATER' => UtilityType.water,
    'GAS_WATER' => UtilityType.waterAndGas,
    _ => null,
  };
}

class _PurchasedProductSelector extends StatelessWidget {
  const _PurchasedProductSelector({
    required this.packages,
    required this.selectedPackage,
    required this.onSelected,
  });

  final List<CustomerHomePackage> packages;
  final CustomerHomePackage selectedPackage;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    CustomerHomePackage? packageFor(UtilityType utility) {
      CustomerHomePackage? firstMatch;
      for (final package in packages) {
        if (_utilityForPackage(package) != utility) continue;
        firstMatch ??= package;
        if (package.selectionKey == selectedPackage.selectionKey)
          return package;
      }
      return firstMatch;
    }

    return Row(
      children: [
        for (var index = 0; index < UtilityType.values.length; index++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == UtilityType.values.length - 1 ? 0 : 8,
              ),
              child: _packageChoice(
                packageFor(UtilityType.values[index]),
                selectedPackage,
                onSelected,
              ),
            ),
          ),
      ],
    );
  }

  Widget _packageChoice(
    CustomerHomePackage? package,
    CustomerHomePackage selectedPackage,
    ValueChanged<String> onSelected,
  ) {
    if (package == null) return const SizedBox.shrink();
    return _PurchasedProductChoice(
      package: package,
      selected: package.selectionKey == selectedPackage.selectionKey,
      onTap: () => onSelected(package.selectionKey),
    );
  }
}

class _PurchasedProductChoice extends StatelessWidget {
  const _PurchasedProductChoice({
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final CustomerHomePackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final utility = _utilityForPackage(package);
    final color = switch (utility) {
      UtilityType.gas => AppColors.accent,
      UtilityType.water => AppColors.brightBlue,
      UtilityType.waterAndGas => AppColors.navy,
      null => AppColors.mediumBlue,
    };
    final icon = switch (utility) {
      UtilityType.gas => Icons.local_fire_department_outlined,
      UtilityType.water => Icons.water_drop_outlined,
      UtilityType.waterAndGas => Icons.inventory_2_outlined,
      null => Icons.inventory_2_outlined,
    };
    return Material(
      color: selected ? color : AppColors.navy.withValues(alpha: 0.45),
      child: InkWell(
        key: Key(
          'service-utility-${utility?.name ?? package.packageId.toString()}',
        ),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.white : AppColors.textMuted,
              width: selected ? 1.5 : 0.7,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                _utilityImage(utility),
                key: Key('service-utility-icon-${utility.name}'),
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 8),
              Text(
                package.serviceName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RefillCard extends StatelessWidget {
  const _RefillCard({
    required this.utility,
    required this.package,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final UtilityType utility;
  final CustomerHomePackage package;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final device = package.device;
    final details = (
      title: package.serviceName,
      subtitle: device == null
          ? package.description
          : '${device.name} · ID: ${device.id}',
      unitPrice: switch (utility) {
        UtilityType.gas => 460,
        UtilityType.water => 349,
        UtilityType.waterAndGas => 749,
      },
    );
    final total = details.unitPrice * quantity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          switch (utility) {
            UtilityType.gas => 'Refill your gas',
            UtilityType.water => 'Request water delivery',
            UtilityType.waterAndGas => 'Refill your water + gas',
          },
          style: const TextStyle(
            color: AppColors.white,
            fontFamily: AppTypography.headingFontFamily,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          switch (utility) {
            UtilityType.gas => 'Gas Details',
            UtilityType.water => 'Water Details',
            UtilityType.waterAndGas => 'Water + Gas Details',
          },
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.mediumBlue.withValues(alpha: 0.82),
            border: Border.all(
              color: AppColors.textMuted.withValues(alpha: 0.35),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Quantity',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          details.title,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          details.subtitle,
                          style: AppTypography.cardDescription,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                key: const Key('service-quantity-section'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.borderMuted),
                ),
                child: Row(
                  children: [
                    _QuantityButton(
                      key: const Key('service-quantity-decrement'),
                      icon: Icons.remove,
                      onTap: onDecrement,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '$quantity',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            details.capacity,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _QuantityButton(
                      key: const Key('service-quantity-increment'),
                      icon: Icons.add,
                      onTap: onIncrement,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Text('Refill price', style: AppTypography.cardDescription),
            ),
            Text(
              'GH¢ ${total.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderMuted),
          ),
          child: Icon(icon, color: AppColors.blue, size: 18),
        ),
      ),
    );
  }
}

class _DeliveryDetails extends StatelessWidget {
  const _DeliveryDetails({
    required this.address,
    required this.selectedDate,
    required this.selectedTimeSlot,
    required this.onDateSelected,
    required this.onTimeSlotSelected,
    required this.onChooseDate,
    required this.onChangeAddress,
  });

  final String address;
  final DateTime? selectedDate;
  final int? selectedTimeSlot;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onTimeSlotSelected;
  final VoidCallback onChooseDate;
  final VoidCallback onChangeAddress;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dateChoices = List.generate(
      10,
      (index) => DateTime(today.year, today.month, today.day + index + 1),
    );
    final customDate =
        selectedDate != null &&
        !dateChoices.any((date) => _isSameDate(selectedDate, date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery details',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.mediumBlue.withValues(alpha: 0.82),
            border: Border.all(
              color: AppColors.textMuted.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery address',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    color: const Color(0xFFEAF4FE),
                    child: const Icon(
                      Icons.map_outlined,
                      color: AppColors.brightBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Home', style: AppTypography.cardTitle),
                        const SizedBox(height: 2),
                        Text(address, style: AppTypography.cardDescription),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('service-change-address'),
                    tooltip: 'Change delivery address',
                    onPressed: onChangeAddress,
                    icon: const Icon(
                      Icons.check,
                      color: Color(0xFF35D6B0),
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(
                color: AppColors.textMuted.withValues(alpha: 0.3),
                height: 1,
              ),
              const SizedBox(height: 18),
              const Text(
                'Delivery date',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 78,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var index = 0; index < dateChoices.length; index++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _DeliveryDateChoice(
                            key: Key('service-delivery-date-$index'),
                            title: index == 0
                                ? 'Tomorrow'
                                : _formatDate(dateChoices[index]),
                            date: dateChoices[index],
                            selected: _isSameDate(
                              selectedDate,
                              dateChoices[index],
                            ),
                            onTap: () => onDateSelected(dateChoices[index]),
                          ),
                        ),
                      _CalendarDateChoice(
                        selectedDate: customDate ? selectedDate : null,
                        onTap: onChooseDate,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Time slot',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(
                  CustomerServicesProvider.deliveryTimeSlots.length,
                  (index) {
                    final selected = selectedTimeSlot == index;
                    final enabled = selectedDate != null;

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right:
                              index ==
                                  CustomerServicesProvider
                                          .deliveryTimeSlots
                                          .length -
                                      1
                              ? 0
                              : 7,
                        ),
                        child: Material(
                          key: Key('service-time-slot-background-$index'),
                          color: selected
                              ? AppColors.white
                              : AppColors.navy.withValues(
                                  alpha: enabled ? 0.45 : 0.2,
                                ),
                          child: InkWell(
                            key: Key('service-time-slot-$index'),
                            onTap: enabled
                                ? () => onTimeSlotSelected(index)
                                : null,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 58),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: selected
                                      ? AppColors.brightBlue
                                      : AppColors.textMuted.withValues(
                                          alpha: enabled ? 1 : 0.4,
                                        ),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                CustomerServicesProvider
                                    .deliveryTimeSlots[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.navy
                                      : enabled
                                      ? AppColors.white
                                      : AppColors.textMuted.withValues(
                                          alpha: 0.55,
                                        ),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (selectedDate != null && selectedTimeSlot != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('service-selected-delivery-summary'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  color: AppColors.navy.withValues(alpha: 0.45),
                  child: Text(
                    'Selected: ${_formatDate(selectedDate!)} · '
                    '${CustomerServicesProvider.deliveryTimeSlots[selectedTimeSlot!]}',
                    style: AppTypography.cardDescription,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const _DeliveryNote(),
            ],
          ),
        ),
      ],
    );
  }

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String _formatDate(DateTime date) =>
      '${_dayWithOrdinal(date.day)} ${_months[date.month - 1]}';

  static String _dayWithOrdinal(int day) {
    final suffix = day % 100 >= 11 && day % 100 <= 13
        ? 'th'
        : switch (day % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$day$suffix';
  }

  static bool _isSameDate(DateTime? first, DateTime second) =>
      first != null &&
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _DeliveryAddressSheet extends StatefulWidget {
  const _DeliveryAddressSheet({
    required this.initialCity,
    required this.initialRegion,
    required this.initialAddress,
  });

  final String initialCity;
  final String initialRegion;
  final String initialAddress;

  @override
  State<_DeliveryAddressSheet> createState() => _DeliveryAddressSheetState();
}

class _DeliveryAddressSheetState extends State<_DeliveryAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  late String? _city;
  late String? _region;
  late String _address;

  @override
  void initState() {
    super.initState();
    _city = widget.initialCity;
    _region = widget.initialRegion;
    _address = widget.initialAddress;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final city = _city;
    final region = _region;
    if (city == null || region == null) {
      return;
    }

    Navigator.of(context).pop(
      _DeliveryAddress(city: city, region: region, address: _address.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + bottomInset),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.maxContentWidth,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Change delivery address',
                    style: AppTypography.pageTitle,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Update where your order should be delivered.',
                    style: AppTypography.description,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Address Details',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CustomerAddressFields(
                    keyPrefix: 'service-address',
                    city: _city,
                    region: _region,
                    address: _address,
                    postalCode: '00000',
                    country: 'Ghana',
                    onCityChanged: (value) => _city = value,
                    onRegionChanged: (value) => _region = value,
                    onAddressChanged: (value) => _address = value,
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      key: const Key('service-address-save'),
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const Text('Save Address'),
                    ),
                  ),
                  TextButton(
                    key: const Key('service-address-cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryAddress {
  const _DeliveryAddress({
    required this.city,
    required this.region,
    required this.address,
  });

  final String city;
  final String region;
  final String address;
}

class _DeliveryDateChoice extends StatelessWidget {
  const _DeliveryDateChoice({
    super.key,
    required this.title,
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 78,
      child: Material(
        key: Key('service-delivery-date-background-${date.day}'),
        color: selected ? AppColors.white : const Color(0xFF638BB5),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color: selected ? AppColors.brightBlue : Colors.transparent,
                width: selected ? 1.5 : 0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: selected ? AppColors.brightBlue : AppColors.white,
                      size: 19,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? AppColors.navy : AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _DeliveryDetails._formatDate(date),
                  style: TextStyle(
                    color: selected
                        ? AppColors.mediumBlue
                        : AppColors.white.withValues(alpha: 0.82),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarDateChoice extends StatelessWidget {
  const _CalendarDateChoice({required this.selectedDate, required this.onTap});

  final DateTime? selectedDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 78,
      child: Material(
        color: selectedDate == null ? const Color(0xFF638BB5) : AppColors.white,
        child: InkWell(
          key: const Key('service-choose-delivery-date'),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color: selectedDate == null
                    ? Colors.transparent
                    : AppColors.brightBlue,
                width: selectedDate == null ? 0 : 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: selectedDate == null
                          ? AppColors.white
                          : AppColors.brightBlue,
                      size: 19,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        selectedDate == null
                            ? 'Choose date'
                            : _DeliveryDetails._formatDate(selectedDate!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selectedDate == null
                              ? AppColors.white
                              : AppColors.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  selectedDate == null ? 'Select date' : 'Change date',
                  style: TextStyle(
                    color: selectedDate == null
                        ? AppColors.white.withValues(alpha: 0.82)
                        : AppColors.mediumBlue,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryNote extends StatelessWidget {
  const _DeliveryNote();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery note',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          key: const Key('service-delivery-note'),
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.borderMuted),
          ),
          child: TextField(
            expands: true,
            maxLines: null,
            textAlignVertical: TextAlignVertical.top,
            style: const TextStyle(color: AppColors.navy),
            decoration: const InputDecoration(
              hintText: 'e.g. Call on arrival',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
