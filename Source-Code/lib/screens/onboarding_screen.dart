import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../services/local_storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/onboarding/onboarding_illustration.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.type,
    required this.badge,
    required this.badgeIcon,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final OnboardingIllustrationType type;
  final String badge;
  final IconData badgeIcon;
  final String title;
  final String description;
  final List<String> highlights;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.nextScreen,
    this.storage,
    this.isReplay = false,
  });

  final Widget nextScreen;
  final LocalStorageService? storage;
  final bool isReplay;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      type: OnboardingIllustrationType.awareness,
      badge: 'Step 1 • Awareness',
      badgeIcon: Icons.thunderstorm_rounded,
      title: 'Thunderstorm Awareness',
      description:
          'Recognize approaching storms early using the flash-to-bang timer and track whether lightning is moving closer.',
      highlights: ['Flash-to-bang timer', '30-30 rule alerts', 'Distance trend'],
    ),
    _OnboardingSlideData(
      type: OnboardingIllustrationType.safety,
      badge: 'Step 2 • Safety',
      badgeIcon: Icons.shield_rounded,
      title: 'Safety Precautions',
      description:
          'Follow clear, proven shelter rules indoors, outdoors, and in vehicles. Stay away from windows, plumbing, and tall trees.',
      highlights: ['Indoor shelter', 'Vehicle protection', 'Do’s & Don’ts'],
    ),
    _OnboardingSlideData(
      type: OnboardingIllustrationType.preparedness,
      badge: 'Step 3 • Readiness',
      badgeIcon: Icons.medical_services_rounded,
      title: 'Emergency Preparedness',
      description:
          'Build your storm kit ahead of time, keep emergency contacts offline, and signal for help with the Morse SOS strobe.',
      highlights: ['Offline storm kit', 'SOS light beacon', 'Saved helplines'],
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _currentPage == _slides.length - 1;

  void _nextPage() {
    if (_isLastPage) {
      _completeOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _completeOnboarding() async {
    await widget.storage?.writeBool(AppConstants.keyOnboardingCompleted, true);
    if (!mounted) return;

    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (_, _, _) => widget.nextScreen,
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with page counter & Skip button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  Text(
                    AppConstants.appName,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  const Spacer(),
                  if (!_isLastPage)
                    TextButton(
                      onPressed: _completeOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.onSurfaceVariant,
                      ),
                      child: const Text('Skip'),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),

            // Swipeable onboarding slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return _OnboardingSlideView(slide: slide);
                },
              ),
            ),

            // Bottom indicator dots & CTA button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.skyPrimary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _nextPage,
                      style: FilledButton.styleFrom(
                        backgroundColor: _isLastPage
                            ? AppColors.skyPrimary
                            : colors.primary,
                        foregroundColor: _isLastPage
                            ? AppColors.white
                            : colors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: Icon(
                        _isLastPage
                            ? Icons.rocket_launch_rounded
                            : Icons.arrow_forward_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _isLastPage ? 'Get Started' : 'Next',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({required this.slide});

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          const SizedBox(height: 8),
          OnboardingIllustration(type: slide.type, size: 256),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(slide.badgeIcon, size: 15, color: colors.secondary),
                const SizedBox(width: 6),
                Text(
                  slide.badge,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: slide.highlights
                .map(
                  (label) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 15,
                          color: colors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
