import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/api/api_exception.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../orders/customer_order_card.dart';
import '../orders/customer_orders_provider.dart';
import '../orders/order_list_view.dart';
import '../menu/menu_provider.dart';
import 'customer_home_api.dart';
import 'customer_home_provider.dart';

class CustomerHomeView extends StatefulWidget {
  const CustomerHomeView({super.key});

  @override
  State<CustomerHomeView> createState() => _CustomerHomeViewState();
}

class _CustomerHomeViewState extends State<CustomerHomeView> {
  var _loadStarted = false;
  var _showOtherProducts = false;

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
    final provider = context.watch<CustomerHomeProvider>();

    if (!provider.hasLoadedHomepage && provider.homepageError == null) {
      return const _CustomerHomeLoader();
    }
    if (provider.homepageError != null && !provider.hasLoadedHomepage) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.homepageError!,
                textAlign: TextAlign.center,
                style: AppTypography.description,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => unawaited(
                  provider.loadHomepage(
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
              if (_showOtherProducts) ...[
                CustomerActionCard(
                  key: const Key('home-other-products-back'),
                  icon: Icons.arrow_back,
                  title: 'Product Dashboard',
                  description: 'Back to your product dashboard',
                  showChevron: false,
                  onTap: () => setState(() {
                    _showOtherProducts = false;
                  }),
                ),
                const SizedBox(height: 12),
                CustomerPackageBrowseView(
                  selectedFilter: provider.selectedPackageFilter,
                  onFilterChanged: provider.setPackageFilter,
                  packages: provider.availablePackages,
                  showAdditionalProducts: true,
                  onPackagePurchased: _returnToProductDashboard,
                ),
              ] else if (provider.hasPurchasedProducts) ...[
                if (provider.availablePackages.isNotEmpty) ...[
                  CustomerActionCard(
                    key: const Key('home-check-other-products'),
                    icon: Icons.inventory_2_outlined,
                    title: 'Check other products',
                    description: 'Browse packages not currently purchased.',
                    onTap: () => setState(() {
                      _showOtherProducts = true;
                    }),
                  ),
                  const SizedBox(height: 12),
                ],
                _PurchasedHome(
                  remainingPercentage: provider.remainingPercentage,
                ),
              ] else
                CustomerPackageBrowseView(
                  selectedFilter: provider.selectedPackageFilter,
                  onFilterChanged: provider.setPackageFilter,
                  packages: provider.availablePackages,
                  onPackagePurchased: _returnToProductDashboard,
                ),
              if (provider.latestOrder case final latestOrder?) ...[
                const SizedBox(height: 26),
                _HomeOrderSection(order: latestOrder),
              ],
              if (provider.hasPurchasedProducts && !_showOtherProducts) ...[
                const SizedBox(height: 20),
                const _CustomerGuideCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _showMacDialog(
    BuildContext context,
    CustomerHomeProvider provider,
  ) async {
    final packageKey = provider.selectedPackageKey;
    if (packageKey == null || provider.selectedMacAddress != null) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          _MacAddressDialog(provider: provider, packageKey: packageKey),
    );
  }

  void _returnToProductDashboard() {
    if (!mounted) return;
    setState(() {
      _showOtherProducts = false;
    });
  }
}

class _CustomerHomeLoader extends StatefulWidget {
  const _CustomerHomeLoader();

  @override
  State<_CustomerHomeLoader> createState() => _CustomerHomeLoaderState();
}

class _CustomerHomeLoaderState extends State<_CustomerHomeLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 0.94,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Loading customer products',
        child: ScaleTransition(
          scale: _scale,
          child: Image.asset(
            'assets/images/horizontal_logo.png',
            width: 148,
            height: 48,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _MacAddressDialog extends StatefulWidget {
  const _MacAddressDialog({required this.provider, required this.packageKey});

  final CustomerHomeProvider provider;
  final String packageKey;

  @override
  State<_MacAddressDialog> createState() => _MacAddressDialogState();
}

class _MacAddressDialogState extends State<_MacAddressDialog> {
  final _formKey = GlobalKey<FormState>();
  String _macAddress = '';
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.navy,
      title: const Text(
        'Add MAC ID',
        style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('device-mac-input'),
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(color: AppColors.white),
              decoration: const InputDecoration(
                labelText: 'MAC Address',
                hintText: 'a0:jk:66:55:88:4f',
                hintStyle: TextStyle(color: AppColors.textMuted),
                labelStyle: TextStyle(color: AppColors.textMuted),
                errorStyle: AppTypography.formError,
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textMuted),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.accent),
                ),
              ),
              onChanged: (value) => _macAddress = value,
              validator: (value) {
                final mac = value?.trim() ?? '';
                if (mac.isEmpty) return 'Enter a MAC ID';
                if (!RegExp(
                  r'^(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$',
                ).hasMatch(mac)) {
                  return 'Enter a valid MAC address';
                }
                return null;
              },
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(_errorMessage!, style: AppTypography.formError),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
        FilledButton(
          key: const Key('device-mac-submit'),
          onPressed: _isSubmitting ? null : _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.white,
            shape: const RoundedRectangleBorder(),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : const Text('Add'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await widget.provider.assignMacAddress(
        context.read<CustomerHomeApi>(),
        packageKey: widget.packageKey,
        macAddress: _macAddress.trim().toLowerCase(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
      );
      if (mounted) Navigator.pop(context);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error is ApiException
            ? error.message
            : error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

class CustomerPackageBrowseView extends StatelessWidget {
  const CustomerPackageBrowseView({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.showNoActiveServicesMessage = false,
    this.showAdditionalProducts = false,
    this.onPackagePurchased,
    required this.packages,
  });

  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final bool showNoActiveServicesMessage;
  final bool showAdditionalProducts;
  final VoidCallback? onPackagePurchased;
  final List<CustomerHomePackage> packages;

  @override
  Widget build(BuildContext context) {
    final availablePackages = packages
        .map(_Package.fromHomePackage)
        .toList(growable: false);
    final filteredPackages = selectedFilter == 'All'
        ? availablePackages
        : availablePackages
              .where(
                (package) =>
                    package.name == selectedFilter ||
                    (selectedFilter == 'Water + Gas' &&
                        package.name == 'Gas + Water'),
              )
              .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          showAdditionalProducts
              ? 'Explore Other Products'
              : showNoActiveServicesMessage
              ? 'Choose Your Package'
              : 'Choose Your First Package',
          style: AppTypography.pageTitle,
        ),
        const SizedBox(height: 6),
        Text(
          showAdditionalProducts
              ? 'Explore other packages available for your account.'
              : "Welcome to TeleGas. You don't have any active products or services yet. Explore our packages to get connected.",
          style: AppTypography.description,
        ),
        if (showNoActiveServicesMessage) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            color: AppColors.mediumBlue.withValues(alpha: 0.82),
            child: const Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.brightBlue,
                  size: 25,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No active services',
                        style: AppTypography.cardTitle,
                      ),
                      Text(
                        'Your devices and usage will appear once a purchased service is activated.',
                        style: AppTypography.cardDescription,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in const ['All', 'Gas', 'Water', 'Water + Gas'])
              _PackageFilter(
                label: filter,
                selected: selectedFilter == filter,
                onTap: () => onFilterChanged(filter),
              ),
          ],
        ),
        const SizedBox(height: 22),
        if (filteredPackages.isEmpty)
          const Text(
            'No packages are available right now.',
            style: AppTypography.description,
          )
        else
          for (var index = 0; index < filteredPackages.length; index++) ...[
            _PackageCard(
              package: filteredPackages[index],
              onPurchaseCompleted: onPackagePurchased,
            ),
            if (index != filteredPackages.length - 1)
              const SizedBox(height: 22),
          ],
      ],
    );
  }
}

class _PackageFilter extends StatelessWidget {
  const _PackageFilter({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'Gas' => AppColors.accent,
      'Water' => AppColors.brightBlue,
      'Water + Gas' => AppColors.navy,
      _ => AppColors.white,
    };

    return Material(
      key: Key('package-filter-$label'),
      color: selected ? color : Colors.white.withValues(alpha: 0.06),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? color
                  : AppColors.textMuted.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected && label == 'All'
                  ? AppColors.mediumBlue
                  : AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.package, this.onPurchaseCompleted});

  final _Package package;
  final VoidCallback? onPurchaseCompleted;

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<CustomerHomeProvider>();
    final isPurchasing = homeProvider.purchasingPackageId == package.packageId;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mediumBlue.withValues(alpha: 0.82),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(package.icon, color: AppColors.white, size: 25),
              const SizedBox(width: 10),
              Text(package.name, style: AppTypography.cardTitle),
            ],
          ),
          const SizedBox(height: 14),
          Text(package.description, style: AppTypography.description),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(package.price, style: AppTypography.price),
              const SizedBox(width: 5),
              const Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Text('/ month', style: AppTypography.cardDescription),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final feature in package.features)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(Icons.check, color: AppColors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: homeProvider.isPurchasingPackage
                  ? null
                  : () => _purchasePackage(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.white,
                shape: const RoundedRectangleBorder(),
              ),
              child: isPurchasing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Select Package'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _purchasePackage(BuildContext context) async {
    try {
      await context.read<CustomerHomeProvider>().purchasePackage(
        context.read<CustomerHomeApi>(),
        packageId: package.packageId,
        accessToken: context.read<AuthSessionProvider>().accessToken,
      );
      onPurchaseCompleted?.call();
    } on Exception catch (error) {
      if (!context.mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _PurchasedHome extends StatelessWidget {
  const _PurchasedHome({required this.remainingPercentage});

  final double remainingPercentage;

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<CustomerHomeProvider>();
    final package = homeProvider.selectedPackage;
    final device = homeProvider.selectedDevice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DeviceSummaryCard(device: device),
        if (device == null) ...[
          const SizedBox(height: 12),
          Text(
            package?.description ??
                'Your package is active. Device details will appear once a device is connected.',
            style: AppTypography.description,
          ),
        ],
        const SizedBox(height: 20),
        _UsageOverview(
          remainingPercentage: remainingPercentage,
          device: device,
        ),
        const SizedBox(height: 22),
        if (device != null &&
            remainingPercentage < CustomerHomeProvider.refillThreshold)
          _RefillAlert(onRefill: () => _openServices(context)),
        const SizedBox(height: 28),
        const _HomeSectionTitle('Quick actions'),
        const SizedBox(height: 12),
        CustomerActionCard(
          key: const Key('home-quick-action-water'),
          icon: Icons.water_drop_outlined,
          title: homeProvider.purchasedPackages.first.name,
          onTap: () => _openServices(context),
        ),
        const SizedBox(height: 10),
        CustomerActionCard(
          key: const Key('home-quick-action-request-service'),
          icon: Icons.settings_outlined,
          title: 'Request Service',
          onTap: () => _openServices(context),
        ),
      ],
    );
  }

  static void _openServices(BuildContext context) {
    context.read<MenuProvider>().selectTab(1);
  }
}

class _HomeOrderSection extends StatelessWidget {
  const _HomeOrderSection({required this.order});

  final CustomerHomeOrder order;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _HomeSectionTitle('Orders'),
            TextButton(
              key: const Key('home-view-all-orders'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const OrderListView()),
              ),
              child: const Text(
                'View All',
                style: TextStyle(
                  color: AppColors.white,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        CustomerOrderCard(
          key: const Key('home-latest-order-card'),
          order: CustomerOrder.fromOrderData(
            orderId: order.id,
            orderNumber: order.orderNumber,
            itemName: order.itemSummary.itemName,
            orderStatus: order.orderStatus,
            deliveryStatus: order.deliveryStatus,
          ),
        ),
      ],
    );
  }
}

class _ActivePackageSelector extends StatelessWidget {
  const _ActivePackageSelector();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerHomeProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Overline('ACTIVE PACKAGE'),
        const SizedBox(height: 8),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            key: const Key('active-package-dropdown'),
            value: provider.selectedPackageKey,
            isExpanded: true,
            dropdownColor: AppColors.navy,
            icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.white),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
            items: [
              for (final package in provider.purchasedPackages)
                DropdownMenuItem(
                  value: package.selectionKey,
                  child: Text(
                    package.serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) provider.selectPackage(value);
            },
          ),
        ),
      ],
    );
  }
}

class _DeviceSummaryCard extends StatelessWidget {
  const _DeviceSummaryCard({required this.device});

  final CustomerHomeDevice? device;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerHomeProvider>();
    final macAddress = device?.macAddress ?? provider.selectedMacAddress;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mediumBlue.withValues(alpha: 0.82),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ActivePackageSelector(),

                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          key: Key(
                            device == null
                                ? 'device-pending-status'
                                : 'device-live-status',
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: const ShapeDecoration(
                            color: AppColors.navy,
                            shape: StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                color: device == null
                                    ? AppColors.textMuted
                                    : const Color(0xFF31D58A),
                                size: 8,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                device == null ? 'Device pending' : 'Live',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          key: const Key('device-mac-action'),
                          onPressed: () =>
                              _CustomerHomeViewState._showMacDialog(
                                context,
                                provider,
                              ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            side: BorderSide(
                              color: macAddress == null
                                  ? AppColors.accent
                                  : AppColors.textMuted.withValues(alpha: 0.7),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 7,
                            ),
                            minimumSize: const Size(0, 34),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: const StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                macAddress == null
                                    ? Icons.add_circle_outline
                                    : Icons.check_circle_outline,
                                size: 15,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                macAddress == null
                                    ? 'Add MAC ID'
                                    : 'MAC ID added',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel('Physical Street Address'),
                    const SizedBox(height: 3),
                    Text(
                      device?.address ?? 'Address not available yet',
                      style: _smallWhiteText,
                    ),
                    const SizedBox(height: 10),
                    const _FieldLabel('Device Name'),
                    const SizedBox(height: 3),
                    Text(
                      device?.name ?? 'Waiting for device assignment',
                      style: _smallWhiteText,
                    ),
                    if (macAddress != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'MAC ID: $macAddress',
                        style: AppTypography.cardDescription,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.textMuted.withValues(alpha: 0.22)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'BATTERY VOLTAGE',
                  value: device?.batteryVoltage ?? 'N/A',
                  detail: device?.batteryHealth ?? 'Waiting for device data',
                  statusColor: device == null
                      ? AppColors.textMuted
                      : const Color(0xFFFFB000),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  title: 'SIGNAL QUALITY',
                  value: device?.signalQuality ?? 'N/A',
                  detail: device?.signalThreshold ?? 'Waiting for device data',
                  statusColor: device == null
                      ? AppColors.textMuted
                      : const Color(0xFFFF6868),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.detail,
    required this.statusColor,
  });

  final String title;
  final String value;
  final String detail;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: AppColors.navy.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Overline(title),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTypography.headingFontFamily,
              color: AppColors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.circle, color: statusColor, size: 7),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardDescription,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UsageOverview extends StatelessWidget {
  const _UsageOverview({
    required this.remainingPercentage,
    required this.device,
  });

  final double remainingPercentage;
  final CustomerHomeDevice? device;

  @override
  Widget build(BuildContext context) {
    final percentageLabel = device == null
        ? 'N/A'
        : remainingPercentage == remainingPercentage.roundToDouble()
        ? '${remainingPercentage.toInt()}%'
        : '${remainingPercentage.toStringAsFixed(1)}%';
    const segmentCount = 24;
    final filledSegments = device == null
        ? 0
        : (remainingPercentage / 100 * segmentCount).round();

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Remaining', style: AppTypography.cardDescription),
                  SizedBox(height: 10),
                  Text(
                    percentageLabel,
                    key: const Key('remaining-percentage'),
                    style: const TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: AppColors.accent,
                      fontSize: 72,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 104,
              color: AppColors.textMuted.withValues(alpha: 0.35),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Overline('CURRENT LEVEL'),
                  Text(
                    device?.currentLevel ?? 'Not available',
                    style: const TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: AppColors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const _FieldLabel('System Device ID'),
                  Text(device?.id ?? 'Not assigned', style: _smallWhiteText),
                  const SizedBox(height: 7),
                  const _FieldLabel('Last Telemetry Reading'),
                  Text(
                    device?.lastTelemetry ?? 'Waiting for device connection',
                    style: _smallWhiteText,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(
            segmentCount,
            (index) => Expanded(
              child: Container(
                key: Key('level-progress-$index'),
                height: 14,
                margin: const EdgeInsets.only(right: 4),
                color: index < filledSegments
                    ? AppColors.accent
                    : AppColors.textMuted.withValues(alpha: 0.28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RefillAlert extends StatelessWidget {
  const _RefillAlert({required this.onRefill});

  final VoidCallback onRefill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      color: const Color(0xFFDCE5EE),
      child: Column(
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_outlined,
                color: AppColors.navy,
                size: 24,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time to plan your refill',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Gas level is below your 30% threshold.',
                      style: TextStyle(color: AppColors.navy, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              key: const Key('home-refill-now'),
              onPressed: onRefill,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.white,
                shape: const RoundedRectangleBorder(),
              ),
              child: const Text('Refill Now'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSectionTitle extends StatelessWidget {
  const _HomeSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: AppTypography.headingFontFamily,
        color: AppColors.white,
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class CustomerActionCard extends StatelessWidget {
  const CustomerActionCard({
    super.key,
    required this.icon,
    required this.title,
    this.description = 'Manage your utility services.',
    this.showChevron = true,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mediumBlue.withValues(alpha: 0.8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                color: AppColors.accent,
                child: Icon(icon, color: AppColors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(description, style: AppTypography.cardDescription),
                  ],
                ),
              ),
              if (showChevron)
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerGuideCard extends StatelessWidget {
  const _CustomerGuideCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      color: AppColors.mediumBlue.withValues(alpha: 0.82),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.picture_as_pdf_outlined, color: AppColors.white),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TeleGas Customer Guide',
                      style: TextStyle(
                        color: AppColors.white,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Setup, safety and service instructions · 1 page',
                      style: AppTypography.cardDescription,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _GuideButton(
                  label: 'Preview',
                  icon: Icons.visibility_outlined,
                  color: AppColors.navy,
                  onTap: () => _showMessage(context, 'Guide preview'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _GuideButton(
                  label: 'Download',
                  icon: Icons.download_outlined,
                  color: AppColors.accent,
                  onTap: () => _showMessage(context, 'Guide download'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static void _showMessage(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is not connected yet.')));
  }
}

class _GuideButton extends StatelessWidget {
  const _GuideButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 19),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: color == AppColors.navy
              ? AppColors.accent
              : AppColors.white,
          shape: const RoundedRectangleBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
    );
  }
}

class _Overline extends StatelessWidget {
  const _Overline(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        letterSpacing: 1,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTypography.cardDescription);
  }
}

const _smallWhiteText = TextStyle(
  color: AppColors.white,
  fontSize: 12,
  height: 1.35,
);

class _Package {
  const _Package({
    required this.packageId,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.features,
  });

  factory _Package.fromHomePackage(CustomerHomePackage package) {
    final icon = switch (package.serviceType) {
      'GAS' => Icons.local_fire_department_outlined,
      'WATER' => Icons.water_drop_outlined,
      _ => Icons.inventory_2_outlined,
    };
    return _Package(
      packageId: package.packageId,
      name: package.serviceName,
      description: package.description,
      price: package.formattedPrice,
      icon: icon,
      features: package.includedServices,
    );
  }

  final int packageId;
  final String name;
  final String description;
  final String price;
  final IconData icon;
  final List<String> features;
}
