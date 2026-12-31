import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/common/status_badge.dart';

enum _DosDontsFilter {
  all('Both'),
  dos('Do’s'),
  donts('Don’ts');

  const _DosDontsFilter(this.label);

  final String label;
}

class _SafetyActionEntry {
  const _SafetyActionEntry({
    required this.title,
    required this.explanation,
  });

  final String title;
  final String explanation;
}

/// Dedicated Do's & Don'ts page with clearly separated sections for Safe Actions
/// (green check icons) and Dangerous Actions (warning icons) during thunderstorms.
class DosAndDontsScreen extends StatefulWidget {
  const DosAndDontsScreen({super.key});

  @override
  State<DosAndDontsScreen> createState() => _DosAndDontsScreenState();
}

class _DosAndDontsScreenState extends State<DosAndDontsScreen> {
  _DosDontsFilter _filter = _DosDontsFilter.all;

  static const Color _safeGreenLight = Color(0xFF15803D);
  static const Color _safeGreenBgLight = Color(0xFFDCFCE7);
  static const Color _safeGreenDark = Color(0xFF4ADE80);
  static const Color _safeGreenBgDark = Color(0xFF143523);

  static const Color _dangerRedLight = Color(0xFFB91C1C);
  static const Color _dangerRedBgLight = Color(0xFFFEE2E2);
  static const Color _dangerRedDark = Color(0xFFF87171);
  static const Color _dangerRedBgDark = Color(0xFF3F1317);

  static const List<_SafetyActionEntry> _safeActions = [
    _SafetyActionEntry(
      title: 'Move Indoors Immediately',
      explanation: 'Go inside a sturdy, fully enclosed building as soon as you hear thunder.',
    ),
    _SafetyActionEntry(
      title: 'Follow the 30-30 Rule',
      explanation: 'Wait at least 30 minutes after the last rumble of thunder before going back outside.',
    ),
    _SafetyActionEntry(
      title: 'Stay Away from Windows & Doors',
      explanation: 'Move to an interior room on a lower floor to avoid wind-blown debris and glass.',
    ),
    _SafetyActionEntry(
      title: 'Unplug Sensitive Electronics',
      explanation: 'Disconnect TVs, routers, and chargers before the storm arrives to prevent surge damage.',
    ),
    _SafetyActionEntry(
      title: 'Use a Hard-Top Metal Vehicle',
      explanation: 'If no building is nearby, stay inside a closed metal car with windows rolled up.',
    ),
    _SafetyActionEntry(
      title: 'Keep Phones & Flashlights Charged',
      explanation: 'Use battery-powered LED lights and mobile alerts safely during blackouts.',
    ),
    _SafetyActionEntry(
      title: 'Leave Water Areas Right Away',
      explanation: 'Exit beaches, pools, lakes, and boats at the very first sign of darkening storm clouds.',
    ),
    _SafetyActionEntry(
      title: 'Call Help for Strike Victims',
      explanation: 'Victims do not hold a charge — start CPR if unresponsive and call emergency services.',
    ),
  ];

  static const List<_SafetyActionEntry> _dangerousActions = [
    _SafetyActionEntry(
      title: 'Do Not Shelter Under Tall Trees',
      explanation: 'Isolated trees attract lightning and falling branches can cause serious injury.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Use Running Water',
      explanation: 'Lightning can travel through metal plumbing into showers, sinks, and bathtubs.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Use Corded Devices',
      explanation: 'Wall-plugged phones, laptops, and appliances can carry electrical surges indoors.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Stay in Open Fields or Water',
      explanation: 'Playgrounds, rooftops, pools, and shorelines leave you dangerously exposed.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Walk or Drive in Floods',
      explanation: 'Hidden debris, deep currents, or live cables may sit beneath muddy floodwater.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Touch Downed Power Lines',
      explanation: 'Stay at least 10 meters away — fallen wires can still be live even without sparks.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Lie Flat on the Ground',
      explanation: 'Lying flat increases your body contact with ground current from nearby strikes.',
    ),
    _SafetyActionEntry(
      title: 'Do Not Use Open-Flame Candles',
      explanation: 'Candles create fire hazards during blackouts; always choose LED flashlights instead.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final safeFg = isDark ? _safeGreenDark : _safeGreenLight;
    final safeBg = isDark ? _safeGreenBgDark : _safeGreenBgLight;
    final dangerFg = isDark ? _dangerRedDark : _dangerRedLight;
    final dangerBg = isDark ? _dangerRedBgDark : _dangerRedBgLight;

    final showDos = _filter == _DosDontsFilter.all || _filter == _DosDontsFilter.dos;
    final showDonts = _filter == _DosDontsFilter.all || _filter == _DosDontsFilter.donts;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.fact_check_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Do’s & Don’ts',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Navy hero summary card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDeep, Color(0xFF0E4F88)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick Thunderstorm Rules',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Keep these clear safe actions and dangerous mistakes in mind before and during a storm.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13.5,
                    height: 1.42,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    StatusBadge(
                      label: '${_safeActions.length} Safe Actions',
                      foregroundColor: _safeGreenDark,
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      icon: Icons.check_circle_rounded,
                    ),
                    StatusBadge(
                      label: '${_dangerousActions.length} Dangerous Actions',
                      foregroundColor: const Color(0xFFFCA5A5),
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      icon: Icons.warning_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter pill bar
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: _DosDontsFilter.values.map((option) {
                final selected = _filter == option;
                final activeColor = switch (option) {
                  _DosDontsFilter.all => colors.primary,
                  _DosDontsFilter.dos => safeFg,
                  _DosDontsFilter.donts => dangerFg,
                };
                return Expanded(
                  child: Material(
                    color: selected ? activeColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _filter = option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: selected ? AppColors.white : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // Section 1: Safe Actions (Do's)
          if (showDos) ...[
            _SectionBanner(
              title: 'Safe Actions (Do’s)',
              subtitle: 'Follow these steps to protect yourself and your family',
              icon: Icons.check_circle_rounded,
              foregroundColor: safeFg,
              backgroundColor: safeBg,
            ),
            const SizedBox(height: 10),
            ..._safeActions.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ActionRuleCard(
                  entry: entry,
                  icon: Icons.check_circle_rounded,
                  iconColor: safeFg,
                  iconBg: safeBg,
                ),
              ),
            ),
            if (showDonts) const SizedBox(height: 16),
          ],

          // Section 2: Dangerous Actions (Don'ts)
          if (showDonts) ...[
            _SectionBanner(
              title: 'Dangerous Actions (Don’ts)',
              subtitle: 'Avoid these common hazards during active thunderstorms',
              icon: Icons.warning_rounded,
              foregroundColor: dangerFg,
              backgroundColor: dangerBg,
            ),
            const SizedBox(height: 10),
            ..._dangerousActions.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ActionRuleCard(
                  entry: entry,
                  icon: Icons.warning_amber_rounded,
                  iconColor: dangerFg,
                  iconBg: dangerBg,
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),
          Text(
            'Remember: When thunder roars, go indoors.',
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _SectionBanner extends StatelessWidget {
  const _SectionBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: foregroundColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: foregroundColor, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: foregroundColor.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRuleCard extends StatelessWidget {
  const _ActionRuleCard({
    required this.entry,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });

  final _SafetyActionEntry entry;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconColor, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    entry.explanation,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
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
}
