import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/common/app_section_header.dart';
import '../widgets/common/status_badge.dart';

enum _TravelMode {
  car('Car', Icons.directions_car_rounded),
  bus('Bus', Icons.directions_bus_rounded),
  bicycle('Bicycle', Icons.pedal_bike_rounded),
  walking('Walking', Icons.directions_walk_rounded);

  const _TravelMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _TravelModeGuidance {
  const _TravelModeGuidance({
    required this.headline,
    required this.summary,
    required this.safetyLabel,
    required this.isHighRisk,
    required this.steps,
    required this.dos,
    required this.donts,
  });

  final String headline;
  final String summary;
  final String safetyLabel;
  final bool isHighRisk;
  final List<String> steps;
  final List<String> dos;
  final List<String> donts;
}

/// Practical, plain-language Travel Safety guide covering thunderstorm
/// precautions for people travelling by Car, Bus, Bicycle, or Walking.
class TravelSafetyScreen extends StatefulWidget {
  const TravelSafetyScreen({super.key});

  @override
  State<TravelSafetyScreen> createState() => _TravelSafetyScreenState();
}

class _TravelModeData {
  static const Map<_TravelMode, _TravelModeGuidance> all = {
    _TravelMode.car: _TravelModeGuidance(
      headline: 'Travelling by Car',
      summary:
          'A hard-top metal car with windows fully closed gives strong shelter by guiding lightning around the outer frame.',
      safetyLabel: 'Good Shelter',
      isHighRisk: false,
      steps: [
        'Slow down smoothly and turn on your headlights when heavy rain reduces visibility.',
        'Pull completely off the road onto safe, flat ground away from tall trees and power poles.',
        'Switch on hazard lights, shift to Park, and keep all windows tightly rolled up.',
        'Stay inside until 30 minutes after the last thunder rumble before stepping out.',
      ],
      dos: [
        'Keep extra space behind other cars to allow safe braking on wet roads.',
        'Wait for standing water to drain before crossing flooded streets.',
      ],
      donts: [
        'Do not touch metal door handles, radio dials, or plugged-in EV charging cables.',
        'Do not park under highway overpasses, tall trees, or billboards.',
      ],
    ),
    _TravelMode.bus: _TravelModeGuidance(
      headline: 'Travelling by Bus',
      summary:
          'Enclosed metal buses protect passengers well when doors and windows remain shut during active lightning.',
      safetyLabel: 'Safe Inside',
      isHighRisk: false,
      steps: [
        'Stay seated calmly inside the bus with windows closed until the storm eases.',
        'Hold handrails securely while moving in strong gusts or slippery conditions.',
        'Wait for the driver to pull into a safe, covered stop before getting off.',
        'If dropped off during heavy rain, head straight into a nearby closed building.',
      ],
      dos: [
        'Keep aisles clear and follow driver announcements during delays.',
        'Check for puddles, mud, and fallen cables before stepping off the bus.',
      ],
      donts: [
        'Do not wait at exposed open-sided metal bus shelters when thunder is overhead.',
        'Do not rush across wet roads right in front of or behind a stopping bus.',
      ],
    ),
    _TravelMode.bicycle: _TravelModeGuidance(
      headline: 'Travelling by Bicycle',
      summary:
          'Bicycles offer zero lightning protection. Metal frames and open roads make stopping early essential.',
      safetyLabel: 'High Risk',
      isHighRisk: true,
      steps: [
        'Stop riding at the first rumble of thunder — do not try to outrun the storm.',
        'Park your bicycle safely away from footpaths and walk straight into a closed building.',
        'Keep distance from metal handlebars, wet brakes, and slippery painted road lines.',
        'Wait at least 30 minutes after the last thunder before riding again.',
      ],
      dos: [
        'Wear bright rain gear and use blinking lights when rain limits visibility.',
        'Walk your bike carefully if roads are still slick or covered in branches after the storm.',
      ],
      donts: [
        'Never shelter under tall trees, bridges, or open sheds with your bike.',
        'Never ride through puddles or flooded lanes — hidden potholes can throw you off.',
      ],
    ),
    _TravelMode.walking: _TravelModeGuidance(
      headline: 'Travelling on Foot',
      summary:
          'Walking outdoors leaves you directly exposed. Move indoors early and avoid water, metal, and tall trees.',
      safetyLabel: 'High Risk',
      isHighRisk: true,
      steps: [
        'Head straight to the nearest sturdy, enclosed building (shop, school, library, or home).',
        'Avoid open parks, hilltops, rooftops, beaches, and wide empty streets.',
        'If trapped with no shelter nearby, stay low away from tall objects and crouch if tingling begins.',
        'Resume walking only after 30 full minutes without thunder.',
      ],
      dos: [
        'Watch for falling branches, loose signs, and slippery sidewalks in strong winds.',
        'Keep phones safely stored in a dry pouch so you can call for help if stranded.',
      ],
      donts: [
        'Do not carry metal-tipped umbrellas or walk right next to metal fences.',
        'Never step into flooded roads or walk near downed power lines.',
      ],
    ),
  };
}

class _TravelSafetyScreenState extends State<TravelSafetyScreen> {
  _TravelMode _selectedMode = _TravelMode.car;

  static const Color _safeGreenLight = Color(0xFF15803D);
  static const Color _safeGreenBgLight = Color(0xFFDCFCE7);
  static const Color _safeGreenDark = Color(0xFF4ADE80);
  static const Color _safeGreenBgDark = Color(0xFF143523);

  static const Color _dangerRedLight = Color(0xFFB91C1C);
  static const Color _dangerRedBgLight = Color(0xFFFEE2E2);
  static const Color _dangerRedDark = Color(0xFFF87171);
  static const Color _dangerRedBgDark = Color(0xFF3F1317);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final palette = context.stormColors;
    final textTheme = Theme.of(context).textTheme;

    final safeFg = isDark ? _safeGreenDark : _safeGreenLight;
    final safeBg = isDark ? _safeGreenBgDark : _safeGreenBgLight;
    final dangerFg = isDark ? _dangerRedDark : _dangerRedLight;
    final dangerBg = isDark ? _dangerRedBgDark : _dangerRedBgLight;

    final info = _TravelModeData.all[_selectedMode]!;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.directions_car_rounded, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Travel Safety Guide',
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
          // Navy-to-Sky hero card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDeep, Color(0xFF0E4F88), AppColors.skyPrimary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.commute_rounded, color: AppColors.white, size: 26),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Safe Travel During Storms',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Choose how you are travelling below for simple, practical thunderstorm precautions you can follow right away.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    height: 1.42,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4-mode travel selector strip
          Row(
            children: _TravelMode.values.map((mode) {
              final selected = _selectedMode == mode;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: mode == _TravelMode.walking ? 0 : 8),
                  child: Material(
                    color: selected ? AppColors.navyPrimary : colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() => _selectedMode = mode),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? AppColors.skyBright : colors.outlineVariant,
                            width: selected ? 1.8 : 1.0,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              mode.icon,
                              size: 22,
                              color: selected ? AppColors.skySoft : AppColors.skyPrimary,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              mode.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: selected ? AppColors.white : colors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Active travel mode details
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Column(
              key: ValueKey(_selectedMode),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: info.isHighRisk ? dangerBg : colors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                _selectedMode.icon,
                                color: info.isHighRisk ? dangerFg : AppColors.skyPrimary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                info.headline,
                                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            StatusBadge(
                              label: info.safetyLabel,
                              foregroundColor: info.isHighRisk ? dangerFg : safeFg,
                              backgroundColor: info.isHighRisk ? dangerBg : safeBg,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          info.summary,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Step-by-step instructions
                const AppSectionHeader(title: 'Practical Steps to Follow'),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: List.generate(info.steps.length, (index) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: index == info.steps.length - 1 ? 0 : 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: AppColors.skyPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    info.steps[index],
                                    style: textTheme.bodyMedium?.copyWith(height: 1.4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Do's & Don'ts
                _CompactRuleBox(
                  title: 'Safer Choices',
                  icon: Icons.check_circle_rounded,
                  foregroundColor: safeFg,
                  backgroundColor: safeBg,
                  items: info.dos,
                ),
                const SizedBox(height: 12),
                _CompactRuleBox(
                  title: 'Actions to Avoid',
                  icon: Icons.warning_amber_rounded,
                  foregroundColor: dangerFg,
                  backgroundColor: dangerBg,
                  items: info.donts,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Universal road safety reminder
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.cautionContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.caution.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.flood_rounded, color: palette.caution, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Turn Around, Don’t Drown',
                        style: textTheme.titleSmall?.copyWith(
                          color: palette.caution,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Never walk, bike, or drive through flooded streets. Keep at least 10 meters (35 ft) away from fallen power lines and puddles near them.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                          height: 1.4,
                        ),
                      ),
                    ],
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

class _CompactRuleBox extends StatelessWidget {
  const _CompactRuleBox({
    required this.title,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: foregroundColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: foregroundColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: foregroundColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: textTheme.bodySmall?.copyWith(
                        color: foregroundColor,
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
