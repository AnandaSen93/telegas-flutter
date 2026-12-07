// import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../orders/customer_order_card.dart';
import '../orders/customer_orders_provider.dart';
import '../orders/order_list_view.dart';
import '../menu/menu_provider.dart';
import 'customer_home_provider.dart';

class CustomerHomeView extends StatelessWidget {
  const CustomerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerHomeProvider>();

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
              if (provider.hasPurchasedProducts)
                _PurchasedHome(
                  remainingPercentage: provider.remainingPercentage,
                )
              else
                CustomerPackageBrowseView(
                  selectedFilter: provider.selectedPackageFilter,
                  onFilterChanged: provider.setPackageFilter,
                ),
              // TODO(api): Remove this preview switch when product state comes from the API.
              // if (kDebugMode)
              CustomerProductPreviewToggle(
                key: const Key('home-state-preview-toggle'),
                hasPurchasedProducts: provider.hasPurchasedProducts,
                onChanged: provider.setHasPurchasedProducts,
                previewName: 'Home',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomerProductPreviewToggle extends StatelessWidget {
  const CustomerProductPreviewToggle({
    super.key,
    required this.hasPurchasedProducts,
    required this.onChanged,
    required this.previewName,
  });

  final bool hasPurchasedProducts;
  final ValueChanged<bool> onChanged;
  final String previewName;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.35),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
      ),
      child: SwitchListTile.adaptive(
        value: hasPurchasedProducts,
        onChanged: onChanged,
        activeThumbColor: AppColors.accent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        title: const Text(
          'Preview purchased products',
          style: TextStyle(color: AppColors.white, fontSize: 14),
        ),
        subtitle: Text(
          hasPurchasedProducts
              ? 'Showing $previewName with sample data'
              : 'Showing $previewName with no products',
          style: AppTypography.cardDescription,
        ),
      ),
    );
  }
}

class CustomerPackageBrowseView extends StatelessWidget {
  const CustomerPackageBrowseView({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.showNoActiveServicesMessage = false,
  });

  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final bool showNoActiveServicesMessage;

  static const _packages = [
    _Package(
      name: 'Gas',
      description: 'Connected gas monitoring and convenient refill requests.',
      price: 'GH¢ 469',
      icon: Icons.local_fire_department_outlined,
      features: [
        'Live LPG level monitoring',
        'Low-gas alerts',
        'Refill and service requests',
      ],
    ),
    _Package(
      name: 'Water',
      description: 'Stay informed about your water supply and tank levels.',
      price: 'GH¢ 349',
      icon: Icons.water_drop_outlined,
      features: [
        'Smart tank monitoring',
        'Supply level alerts',
        'Water delivery requests',
      ],
    ),
    _Package(
      name: 'Gas + Water',
      description: 'Both utilities, connected in one complete package.',
      price: 'GH¢ 749',
      icon: Icons.inventory_2_outlined,
      features: [
        'Gas and water monitoring',
        'Unified utility alerts',
        'Combined service support',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final packages = selectedFilter == 'All'
        ? _packages
        : _packages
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
          showNoActiveServicesMessage
              ? 'Choose Your Package'
              : 'Choose Your First Package',
          style: AppTypography.pageTitle,
        ),
        const SizedBox(height: 6),
        const Text(
          "Welcome to TeleGas. You don't have any active products or services yet. Explore our packages to get connected.",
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
        for (var index = 0; index < packages.length; index++) ...[
          _PackageCard(package: packages[index]),
          if (index != packages.length - 1) const SizedBox(height: 22),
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
  const _PackageCard({required this.package});

  final _Package package;

  void _showUnavailableMessage(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Package purchases are not connected yet.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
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
              Text(
                package.name,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(package.description, style: AppTypography.description),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                package.price,
                style: const TextStyle(
                  color: AppColors.white,
                  fontFamily: AppTypography.headingFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
          const Text(
            'Equipment, installation and refills are charged separately. Preview pricing; no payment is collected.',
            style: AppTypography.cardDescription,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => _showUnavailableMessage(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.white,
                shape: const RoundedRectangleBorder(),
              ),
              child: const Row(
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
}

class _PurchasedHome extends StatelessWidget {
  const _PurchasedHome({required this.remainingPercentage});

  final double remainingPercentage;

  @override
  Widget build(BuildContext context) {
    final recentOrder = context.watch<CustomerOrdersProvider>().orders.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _DeviceSummaryCard(),
        const SizedBox(height: 20),
        _UsageOverview(remainingPercentage: remainingPercentage),
        const SizedBox(height: 22),
        if (remainingPercentage < CustomerHomeProvider.refillThreshold)
          _RefillAlert(
            onRefill: () => _showMessage(context, 'Refill requests'),
          ),
        const SizedBox(height: 28),
        const _HomeSectionTitle('Quick actions'),
        const SizedBox(height: 12),
        _QuickAction(
          key: const Key('home-quick-action-water'),
          icon: Icons.water_drop_outlined,
          title: 'Water',
          onTap: () => _openServices(context),
        ),
        const SizedBox(height: 10),
        _QuickAction(
          key: const Key('home-quick-action-request-service'),
          icon: Icons.settings_outlined,
          title: 'Request Service',
          onTap: () => _openServices(context),
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _HomeSectionTitle('Recent Orders'),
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
        CustomerOrderCard(order: recentOrder),
        const SizedBox(height: 22),
        const _CustomerGuideCard(),
      ],
    );
  }

  static void _showMessage(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$feature are not connected yet.')),
      );
  }

  static void _openServices(BuildContext context) {
    context.read<MenuProvider>().selectTab(1);
  }
}

class _DeviceSummaryCard extends StatelessWidget {
  const _DeviceSummaryCard();

  @override
  Widget build(BuildContext context) {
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
                    const _Overline('ACTIVE PACKAGE'),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Expanded(
                          child: Text(
                            'Smart Gas Connection',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white,
                              fontFamily: AppTypography.headingFontFamily,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.white,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: const ShapeDecoration(
                        color: AppColors.navy,
                        shape: StadiumBorder(),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, color: Color(0xFF31D58A), size: 8),
                          SizedBox(width: 6),
                          Text(
                            'Live',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Physical Street Address'),
                    SizedBox(height: 3),
                    Text(
                      'Ocean view Accra, Accra, Ghana',
                      style: _smallWhiteText,
                    ),
                    SizedBox(height: 10),
                    _FieldLabel('Device Name'),
                    SizedBox(height: 3),
                    Text('Kojo-LPG1', style: _smallWhiteText),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.textMuted.withValues(alpha: 0.22)),
          const SizedBox(height: 8),
          const Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'BATTERY VOLTAGE',
                  value: '2.940 V',
                  detail: 'Health: Moderate',
                  statusColor: Color(0xFFFFB000),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  title: 'SIGNAL QUALITY',
                  value: '10%',
                  detail: 'Threshold: 20%',
                  statusColor: Color(0xFFFF6868),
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
              color: AppColors.white,
              fontFamily: AppTypography.headingFontFamily,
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
  const _UsageOverview({required this.remainingPercentage});

  final double remainingPercentage;

  @override
  Widget build(BuildContext context) {
    final percentageLabel =
        remainingPercentage == remainingPercentage.roundToDouble()
        ? '${remainingPercentage.toInt()}%'
        : '${remainingPercentage.toStringAsFixed(1)}%';
    const segmentCount = 24;
    final filledSegments = (remainingPercentage / 100 * segmentCount).round();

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
                      color: AppColors.accent,
                      fontFamily: AppTypography.headingFontFamily,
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
            const Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Overline('CURRENT LEVEL'),
                  Text(
                    '23.5 cm',
                    style: TextStyle(
                      color: AppColors.white,
                      fontFamily: AppTypography.headingFontFamily,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 7),
                  _FieldLabel('System Device ID'),
                  Text('18944', style: _smallWhiteText),
                  SizedBox(height: 7),
                  _FieldLabel('Last Telemetry Reading'),
                  Text('Tue, 11 Nov 2026 08:01:43 GMT', style: _smallWhiteText),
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
        color: AppColors.white,
        fontFamily: AppTypography.headingFontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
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
                        color: AppColors.white,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Manage your utility services.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontFamily: AppTypography.bodyFontFamily,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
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
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.features,
  });

  final String name;
  final String description;
  final String price;
  final IconData icon;
  final List<String> features;
}
