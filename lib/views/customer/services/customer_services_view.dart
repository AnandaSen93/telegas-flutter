import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/api/api_exception.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../profile/customer_address_fields.dart';
import '../profile/customer_profile_provider.dart';
import 'customer_services_api.dart';
import 'customer_services_provider.dart';
import 'order_confirmed_view.dart';

class CustomerServicesView extends StatefulWidget {
  const CustomerServicesView({super.key});

  @override
  State<CustomerServicesView> createState() => _CustomerServicesViewState();
}

class _CustomerServicesViewState extends State<CustomerServicesView> {
  var _loadStarted = false;
  var _isSubmittingOrder = false;
  final _deliveryNoteController = TextEditingController();

  @override
  void dispose() {
    _deliveryNoteController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      unawaited(_loadInitialServiceData());
    });
  }

  Future<void> _loadInitialServiceData() async {
    final provider = context.read<CustomerServicesProvider>();
    final api = context.read<CustomerServicesApi>();
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    await provider.loadActivePackages(
      api,
      accessToken: accessToken,
      forceReload: true,
    );
    if (!mounted || provider.activePackages.isEmpty) return;

    final today = DateTime.now();
    await provider.selectDeliveryDate(
      api,
      DateTime(today.year, today.month, today.day + 1),
      accessToken: accessToken,
    );
  }

  void _loadDeliveryTimeslots(
    CustomerServicesProvider provider,
    DateTime date,
  ) {
    unawaited(
      provider.selectDeliveryDate(
        context.read<CustomerServicesApi>(),
        date,
        accessToken: context.read<AuthSessionProvider>().accessToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerServicesProvider>();

    if (!provider.hasLoadedActivePackages &&
        provider.activePackagesError == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!provider.hasLoadedActivePackages &&
        provider.activePackagesError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.activePackagesError!,
                textAlign: TextAlign.center,
                style: AppTypography.description,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => unawaited(_loadInitialServiceData()),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final selectedPackage = provider.selectedSubscription;
    if (selectedPackage == null) {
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
                  'Request a refill or delivery for your connected products.',
                  style: AppTypography.description,
                ),
                const SizedBox(height: 20),
                const Text(
                  'No active packages are available for refill.',
                  style: AppTypography.description,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profileProvider = context.watch<CustomerProfileProvider>();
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
                'Request a refill or delivery for your connected products.',
                style: AppTypography.description,
              ),
              const SizedBox(height: 20),
              _PurchasedProductSelector(
                packages: provider.activePackages,
                selectedPackage: selectedPackage,
                onSelected: provider.selectSubscription,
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
                  selectedVariant: provider.selectedVariant,
                  quantity: provider.quantity,
                  onIncrement: provider.incrementQuantity,
                  onDecrement: provider.decrementQuantity,
                  onVariantSelected: provider.selectVariant,
                ),
                const SizedBox(height: 18),
                _DeliveryDetails(
                  address: _deliveryAddressSummary(profileProvider),
                  selectedDate: provider.selectedDeliveryDate,
                  selectedTimeSlot: provider.selectedTimeSlot,
                  deliveryTimeslots: provider.deliveryTimeslots,
                  isLoadingTimeslots: provider.isLoadingDeliveryTimeslots,
                  timeslotsError: provider.deliveryTimeslotsError,
                  onDateSelected: (date) =>
                      _loadDeliveryTimeslots(provider, date),
                  onTimeSlotSelected: provider.selectTimeSlot,
                  onRetryTimeslots: () {
                    final date = provider.selectedDeliveryDate;
                    if (date != null) _loadDeliveryTimeslots(provider, date);
                  },
                  onChooseDate: () => _selectDeliveryDate(context, provider),
                  onChangeAddress: () =>
                      _changeAddress(context, profileProvider),
                ),
                const SizedBox(height: 16),
                _DeliveryNote(controller: _deliveryNoteController),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('service-review-order'),
                  onPressed: _isSubmittingOrder
                      ? null
                      : () => _reviewOrder(context, provider),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: _isSubmittingOrder
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text(
                          'Review Order',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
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

    _loadDeliveryTimeslots(provider, selectedDate);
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
        initialAddressLine1: profileProvider.address.isEmpty
            ? 'Estate B14, Cantonments Gardens'
            : profileProvider.address,
        initialAddressLine2: profileProvider.addressLine2,
        initialCountry: profileProvider.country.isEmpty
            ? 'Ghana'
            : profileProvider.country,
        initialLandmark: profileProvider.landmark,
        initialPostalCode: profileProvider.postalCode,
      ),
    );
    if (!context.mounted || address == null) {
      return;
    }

    try {
      await context.read<CustomerServicesApi>().updateDeliveryAddress(
        accessToken: context.read<AuthSessionProvider>().accessToken,
        addressLine1: address.addressLine1,
        addressLine2: address.addressLine2,
        city: address.city,
        country: address.country,
        landmark: address.landmark,
        postalCode: address.postalCode,
        stateRegion: address.stateRegion,
      );
    } on Exception catch (error) {
      if (!context.mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    if (!context.mounted) return;

    profileProvider
      ..setAddress(address.addressLine1)
      ..setAddressLine2(address.addressLine2)
      ..setCity(address.city)
      ..setRegion(address.stateRegion)
      ..setCountry(address.country)
      ..setPostalCode(address.postalCode)
      ..setLandmark(address.landmark);
  }

  static String _deliveryAddressSummary(CustomerProfileProvider provider) {
    final parts = <String>[];
    if (provider.address.trim().isNotEmpty) {
      parts.add(provider.address.trim());
    }
    if (provider.addressLine2.trim().isNotEmpty) {
      parts.add(provider.addressLine2.trim());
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

  Future<void> _reviewOrder(
    BuildContext context,
    CustomerServicesProvider provider,
  ) async {
    if (_isSubmittingOrder) return;
    final validationMessage = switch ((
      provider.selectedDeliveryDate,
      provider.selectedTimeSlot,
      provider.quantity,
      provider.selectedVariant,
      provider.selectedSubscription,
    )) {
      (_, _, final quantity, _, _) when quantity < 1 =>
        'Choose a quantity before continuing.',
      (null, _, _, _, _) => 'Select a delivery date before continuing.',
      (_, null, _, _, _) => 'Select a delivery time slot before continuing.',
      (_, _, _, null, _) => 'Choose a product variant before continuing.',
      (_, _, _, _, null) => 'Choose an active package before continuing.',
      _ => null,
    };

    if (validationMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(validationMessage)));
      return;
    }

    final subscription = provider.selectedSubscription!;
    final variant = provider.selectedVariant!;
    setState(() {
      _isSubmittingOrder = true;
    });
    try {
      await context.read<CustomerServicesApi>().createRefillOrder(
        accessToken: context.read<AuthSessionProvider>().accessToken,
        customerNotes: _deliveryNoteController.text.trim(),
        deliveryDate: provider.selectedDeliveryDate!,
        deliverySlotId: provider.selectedTimeSlot!,
        productId: subscription.product.id,
        quantity: provider.quantity,
        variationId: variant.id,
      );
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const OrderConfirmedView()),
      );
    } on Exception catch (error) {
      if (!context.mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingOrder = false;
        });
      }
    }
  }
}

UtilityType? _utilityForPackage(CustomerRefillSubscription package) {
  return switch (package.package.serviceType.toUpperCase()) {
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

  final List<CustomerRefillSubscription> packages;
  final CustomerRefillSubscription selectedPackage;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = packages.length < 3 ? packages.length : 3;
        final itemWidth =
            (constraints.maxWidth - 8 * (columnCount - 1)) / columnCount;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final package in packages)
              SizedBox(
                width: itemWidth,
                child: _PurchasedProductChoice(
                  package: package,
                  selected:
                      package.subscriptionId == selectedPackage.subscriptionId,
                  onTap: () => onSelected(package.subscriptionId),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PurchasedProductChoice extends StatelessWidget {
  const _PurchasedProductChoice({
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final CustomerRefillSubscription package;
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
        key: Key('service-utility-${package.subscriptionId}'),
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
              Icon(icon, color: AppColors.white, size: 22),
              const SizedBox(height: 5),
              Text(
                package.package.name,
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
    required this.selectedVariant,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onVariantSelected,
  });

  final UtilityType utility;
  final CustomerRefillSubscription package;
  final CustomerProductVariant? selectedVariant;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final ValueChanged<int> onVariantSelected;

  @override
  Widget build(BuildContext context) {
    final product = package.product;
    final unitPrice =
        product.unitPrice + (selectedVariant?.effectivePrice ?? 0);
    final total = unitPrice * quantity;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mediumBlue.withValues(alpha: 0.82),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (utility) {
            UtilityType.gas => 'Refill your gas',
            UtilityType.water => 'Request water delivery',
            UtilityType.waterAndGas => 'Refill your water + gas',
          }, style: AppTypography.cardTitle),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                color: AppColors.navy.withValues(alpha: 0.55),
                child: Icon(
                  switch (utility) {
                    UtilityType.gas => Icons.local_fire_department_outlined,
                    UtilityType.water => Icons.water_drop_outlined,
                    UtilityType.waterAndGas => Icons.inventory_2_outlined,
                  },
                  color: AppColors.accent,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(package.package.name, style: AppTypography.cardTitle),
                    const SizedBox(height: 3),
                    Text(
                      package.package.description,
                      style: AppTypography.cardDescription,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (product.variations.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              key: const Key('service-variant-section'),
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  key: const Key('service-variant-dropdown'),
                  value: selectedVariant?.id,
                  isExpanded: true,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.navy,
                  ),
                  items: [
                    for (final variant in product.variations)
                      DropdownMenuItem(
                        value: variant.id,
                        child: Text(
                          '${variant.label} - ${_formatPrice(product.currency, variant.effectivePrice)}',
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) onVariantSelected(value);
                  },
                ),
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.textMuted),
          ),
          Container(
            key: const Key('service-quantity-section'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.borderMuted),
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
                ),
                _QuantityButton(
                  key: const Key('service-quantity-decrement'),
                  icon: Icons.remove,
                  onTap: onDecrement,
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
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
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Refill price',
                  style: AppTypography.cardDescription,
                ),
              ),
              Text(
                _formatPrice(product.currency, total),
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatPrice(String currency, num amount) {
  final symbol = currency == 'GHS' ? 'GH¢' : currency;
  final formattedAmount = amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return '$symbol $formattedAmount';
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
    required this.deliveryTimeslots,
    required this.isLoadingTimeslots,
    required this.timeslotsError,
    required this.onDateSelected,
    required this.onTimeSlotSelected,
    required this.onRetryTimeslots,
    required this.onChooseDate,
    required this.onChangeAddress,
  });

  final String address;
  final DateTime? selectedDate;
  final int? selectedTimeSlot;
  final List<CustomerDeliveryTimeslot> deliveryTimeslots;
  final bool isLoadingTimeslots;
  final String? timeslotsError;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onTimeSlotSelected;
  final VoidCallback onRetryTimeslots;
  final VoidCallback onChooseDate;
  final VoidCallback onChangeAddress;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dateChoices = [
      DateTime(today.year, today.month, today.day + 1),
      DateTime(today.year, today.month, today.day + 2),
    ];
    CustomerDeliveryTimeslot? selectedTimeslot;
    for (final timeslot in deliveryTimeslots) {
      if (timeslot.id == selectedTimeSlot) {
        selectedTimeslot = timeslot;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mediumBlue.withValues(alpha: 0.82),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Delivery details', style: AppTypography.cardTitle),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.accent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Home', style: AppTypography.cardTitle),
                    const SizedBox(height: 3),
                    Text(address, style: AppTypography.cardDescription),
                  ],
                ),
              ),
              TextButton(
                key: const Key('service-change-address'),
                onPressed: onChangeAddress,
                child: const Text(
                  'Change',
                  style: TextStyle(color: AppColors.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Delivery date', style: AppTypography.cardDescription),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var index = 0; index < dateChoices.length; index++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: _DeliveryDateChoice(
                      key: Key('service-delivery-date-$index'),
                      title: index == 0
                          ? 'Tomorrow'
                          : _formatDate(dateChoices[index]),
                      date: dateChoices[index],
                      selected: _isSameDate(selectedDate, dateChoices[index]),
                      onTap: () => onDateSelected(dateChoices[index]),
                    ),
                  ),
                ),
              Expanded(
                child: _CalendarDateChoice(
                  selectedDate:
                      selectedDate != null &&
                          !dateChoices.any(
                            (date) => _isSameDate(selectedDate, date),
                          )
                      ? selectedDate
                      : null,
                  onTap: onChooseDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Time slot', style: AppTypography.cardDescription),
          const SizedBox(height: 8),
          if (isLoadingTimeslots)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  key: Key('service-time-slots-loading'),
                  strokeWidth: 2,
                ),
              ),
            )
          else if (timeslotsError != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    timeslotsError!,
                    style: AppTypography.cardDescription,
                  ),
                ),
                TextButton(
                  key: const Key('service-time-slots-retry'),
                  onPressed: onRetryTimeslots,
                  child: const Text('Retry'),
                ),
              ],
            )
          else if (deliveryTimeslots.isEmpty)
            const Text(
              'No delivery time slots are available for this date.',
              style: AppTypography.cardDescription,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = deliveryTimeslots.length < 3
                    ? deliveryTimeslots.length
                    : 3;
                final width =
                    (constraints.maxWidth - 7 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final timeslot in deliveryTimeslots)
                      SizedBox(
                        width: width,
                        child: Material(
                          color: selectedTimeSlot == timeslot.id
                              ? AppColors.blue
                              : AppColors.navy.withValues(alpha: 0.45),
                          child: InkWell(
                            key: Key('service-time-slot-${timeslot.id}'),
                            onTap: selectedDate == null
                                ? null
                                : () => onTimeSlotSelected(timeslot.id),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 58),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: selectedTimeSlot == timeslot.id
                                      ? AppColors.accent
                                      : AppColors.textMuted,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                timeslot.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          if (selectedDate != null && selectedTimeslot != null) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('service-selected-delivery-summary'),
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              color: AppColors.navy.withValues(alpha: 0.45),
              child: Text(
                'Selected: ${_formatDate(selectedDate!)} · '
                '${selectedTimeslot.label}',
                style: AppTypography.cardDescription,
              ),
            ),
          ],
        ],
      ),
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
      '${date.day} ${_months[date.month - 1]} ${date.year}';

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
    required this.initialAddressLine1,
    required this.initialAddressLine2,
    required this.initialCountry,
    required this.initialLandmark,
    required this.initialPostalCode,
  });

  final String initialCity;
  final String initialRegion;
  final String initialAddressLine1;
  final String initialAddressLine2;
  final String initialCountry;
  final String initialLandmark;
  final String initialPostalCode;

  @override
  State<_DeliveryAddressSheet> createState() => _DeliveryAddressSheetState();
}

class _DeliveryAddressSheetState extends State<_DeliveryAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  late String? _city;
  late String? _region;
  late String _addressLine1;
  late String _addressLine2;
  late String _country;
  late String _landmark;
  late String _postalCode;

  @override
  void initState() {
    super.initState();
    _city = widget.initialCity;
    _region = widget.initialRegion;
    _addressLine1 = widget.initialAddressLine1;
    _addressLine2 = widget.initialAddressLine2;
    _country = widget.initialCountry;
    _landmark = widget.initialLandmark;
    _postalCode = widget.initialPostalCode;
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
      _DeliveryAddress(
        addressLine1: _addressLine1.trim(),
        addressLine2: _addressLine2.trim(),
        city: city.trim(),
        country: _country.trim(),
        landmark: _landmark.trim(),
        postalCode: _postalCode.trim(),
        stateRegion: region.trim(),
      ),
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
                    address: _addressLine1,
                    addressLine2: _addressLine2,
                    landmark: _landmark,
                    postalCode: _postalCode,
                    country: _country,
                    onCityChanged: (value) => _city = value,
                    onRegionChanged: (value) => _region = value,
                    onAddressChanged: (value) => _addressLine1 = value,
                    onAddressLine2Changed: (value) => _addressLine2 = value,
                    onLandmarkChanged: (value) => _landmark = value,
                    onPostalCodeChanged: (value) => _postalCode = value,
                    onCountryChanged: (value) => _country = value,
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
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.country,
    required this.landmark,
    required this.postalCode,
    required this.stateRegion,
  });

  final String addressLine1;
  final String addressLine2;
  final String city;
  final String country;
  final String landmark;
  final String postalCode;
  final String stateRegion;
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
    return Material(
      color: selected ? AppColors.blue : AppColors.navy.withValues(alpha: 0.45),
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.textMuted,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${date.day} ${_months[date.month - 1]}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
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
}

class _CalendarDateChoice extends StatelessWidget {
  const _CalendarDateChoice({required this.selectedDate, required this.onTap});

  final DateTime? selectedDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navy.withValues(alpha: 0.45),
      child: InkWell(
        key: const Key('service-choose-delivery-date'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: selectedDate == null
                  ? AppColors.textMuted
                  : AppColors.accent,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: selectedDate == null
                    ? AppColors.textMuted
                    : AppColors.accent,
                size: 19,
              ),
              const SizedBox(height: 3),
              Text(
                selectedDate == null
                    ? 'Choose date'
                    : _formatDate(selectedDate!),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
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
      '${date.day} ${_months[date.month - 1]}';
}

class _DeliveryNote extends StatelessWidget {
  const _DeliveryNote({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('service-delivery-note-section'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.borderMuted),
      ),
      child: TextField(
        key: const Key('service-delivery-note'),
        controller: controller,
        minLines: 2,
        maxLines: 3,
        style: const TextStyle(color: AppColors.navy),
        decoration: InputDecoration(
          labelText: 'Delivery note (optional)',
          labelStyle: const TextStyle(color: AppColors.mediumBlue),
          hintText: 'Add instructions for the delivery team',
          hintStyle: TextStyle(
            color: AppColors.mediumBlue.withValues(alpha: 0.72),
            fontSize: 13,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
