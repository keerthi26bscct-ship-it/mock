import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stormsafe/app.dart';
import 'package:stormsafe/screens/safety_hub_screen.dart';
import 'package:stormsafe/widgets/dashboard/weather_status_card.dart';
import 'package:stormsafe/widgets/onboarding/onboarding_illustration.dart';
import 'package:stormsafe/widgets/storm/stormsafe_logo.dart';
import 'package:stormsafe/widgets/storm/thunderstorm_illustration.dart';

void main() {
  testWidgets('Splash screen displays logo, illustration, tagline and transitions to onboarding', (tester) async {
    await tester.pumpWidget(const StormSafeApp());

    expect(find.byType(StormSafeLogo), findsOneWidget);
    expect(find.byType(ThunderstormIllustration), findsOneWidget);
    expect(find.text('StormSafe'), findsOneWidget);
    expect(find.text('Stay Alert. Stay Safe.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Thunderstorm Awareness'), findsOneWidget);
    expect(find.byType(OnboardingIllustration), findsOneWidget);
  });

  testWidgets('Completing all three onboarding slides navigates to Home', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: true));

    expect(find.text('Thunderstorm Awareness'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Safety Precautions'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Preparedness'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Tracker'), findsOneWidget);
    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
  });

  testWidgets('Main dashboard shows weather placeholder, alerts, tips, contacts and navigation', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    expect(find.textContaining('Welcome!'), findsOneWidget);
    expect(find.byType(WeatherStatusCard), findsOneWidget);
    expect(find.text('Local Weather & Alerts'), findsOneWidget);
    expect(find.text('Thunderstorm Safety Alerts'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Quick Safety Tips'), 250);
    expect(find.text('Quick Safety Tips'), findsOneWidget);
    expect(find.text('Before Storm'), findsOneWidget);
    expect(find.text('During Storm'), findsOneWidget);
    expect(find.text('After Storm'), findsOneWidget);

    await tester.tap(find.text('Before Storm'));
    await tester.pumpAndSettle();
    expect(find.text('Charge Devices'), findsOneWidget);

    await tester.tap(find.text('During Storm'));
    await tester.pumpAndSettle();
    expect(find.text('Move Indoors'), findsOneWidget);

    await tester.tap(find.text('After Storm'));
    await tester.pumpAndSettle();
    expect(find.text('Watch Downed Lines'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Emergency Contacts'), 250);
    expect(find.text('Emergency Contacts'), findsOneWidget);
    expect(find.text('National Emergency Helpline'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Tracker'), findsOneWidget);
    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
  });

  testWidgets('Switching to Safety hub shows Guides and Storm Kit', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    final safetyHub = find.byType(SafetyHubScreen);
    expect(find.descendant(of: safetyHub, matching: find.text('Storm Safety')), findsOneWidget);
    expect(find.descendant(of: safetyHub, matching: find.text('Safety Guides')), findsOneWidget);

    final kitTab = find.descendant(of: safetyHub, matching: find.text('Storm Kit'));
    await tester.tap(kitTab);
    await tester.pumpAndSettle();

    expect(find.descendant(of: safetyHub, matching: find.text('Storm Readiness')), findsOneWidget);
  });

  testWidgets('Navigating to Tracker and logging a manual reading works offline', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();

    expect(find.text('Lightning Tracker'), findsOneWidget);
    expect(find.text('Log Manual Reading'), findsOneWidget);

    await tester.tap(find.text('Log Manual Reading'));
    await tester.pumpAndSettle();

    expect(find.text('Recent Readings (1)'), findsOneWidget);
  });

  testWidgets('Thunderstorm Awareness screen explains basics, lightning, risks and safety', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Storm Awareness Basics'));
    await tester.pumpAndSettle();

    expect(find.text('Thunderstorm Awareness'), findsOneWidget);
    expect(find.text('What Are Thunderstorms?'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Why Does Lightning Happen?'), 250);
    expect(find.text('Why Does Lightning Happen?'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Common Risks to Watch For'), 250);
    expect(find.text('Common Risks to Watch For'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Important Safety Information'), 250);
    expect(find.text('Important Safety Information'), findsOneWidget);
  });

  testWidgets('Situation-wise safety guidance switches between all five scenarios', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    final safetyHub = find.byType(SafetyHubScreen);
    expect(find.descendant(of: safetyHub, matching: find.text('Safety by Situation')), findsOneWidget);
    expect(find.descendant(of: safetyHub, matching: find.text('Indoor Shelter Basics')), findsOneWidget);

    await tester.tap(find.descendant(of: safetyHub, matching: find.text('At School')).first);
    await tester.pumpAndSettle();
    expect(find.descendant(of: safetyHub, matching: find.text('Safety at School')), findsOneWidget);

    await tester.tap(find.descendant(of: safetyHub, matching: find.text('Near Water')).first);
    await tester.pumpAndSettle();
    expect(find.descendant(of: safetyHub, matching: find.text('Safety Near Water')), findsOneWidget);

    await tester.tap(find.descendant(of: safetyHub, matching: find.text('Vehicle')).first);
    await tester.pumpAndSettle();
    expect(find.descendant(of: safetyHub, matching: find.text('Driving & Vehicle Shelter')), findsOneWidget);
  });

  testWidgets('Do’s and Don’ts page separates safe and dangerous actions with filters', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Do’s & Don’ts Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Do’s & Don’ts'), findsOneWidget);
    expect(find.text('Safe Actions (Do’s)'), findsOneWidget);

    await tester.tap(find.text('Don’ts'));
    await tester.pumpAndSettle();
    expect(find.text('Safe Actions (Do’s)'), findsNothing);
    expect(find.text('Dangerous Actions (Don’ts)'), findsOneWidget);

    await tester.tap(find.text('Both'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Dangerous Actions (Don’ts)'), 300);
    expect(find.text('Dangerous Actions (Don’ts)'), findsOneWidget);
  });

  testWidgets('Indoor Safety Guide displays during-storm advice, stay away items and safer choices', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    final safetyHub = find.byType(SafetyHubScreen);
    final openIndoorButton = find.descendant(
      of: safetyHub,
      matching: find.text('Read full indoors guide'),
    );
    await tester.scrollUntilVisible(openIndoorButton, 250);
    await tester.tap(openIndoorButton);
    await tester.pumpAndSettle();

    expect(find.text('Indoor Safety Guide'), findsOneWidget);
    expect(find.text('How to Stay Safe Indoors'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('During a Thunderstorm'), 250);
    expect(find.text('During a Thunderstorm'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Stay Away From These Inside'), 250);
    expect(find.text('Stay Away From These Inside'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Safer Choices vs. Actions to Avoid'), 250);
    expect(find.text('Safer Choices vs. Actions to Avoid'), findsOneWidget);
  });

  testWidgets('Outdoor Safety Guide explains steps, unsafe spots and safer choices', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    final safetyHub = find.byType(SafetyHubScreen);
    await tester.tap(find.descendant(of: safetyHub, matching: find.text('Outdoors')).first);
    await tester.pumpAndSettle();

    final openOutdoorButton = find.descendant(
      of: safetyHub,
      matching: find.text('Read full outdoors guide'),
    );
    await tester.scrollUntilVisible(openOutdoorButton, 250);
    await tester.tap(openOutdoorButton);
    await tester.pumpAndSettle();

    expect(find.text('Outdoor Safety Guide'), findsOneWidget);
    expect(find.text('Caught Outdoors? Act Fast.'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('What to Do Step by Step'), 250);
    expect(find.text('What to Do Step by Step'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Unsafe Outdoor Spots to Avoid'), 250);
    expect(find.text('Unsafe Outdoor Spots to Avoid'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Safer Choices vs. Actions to Avoid'), 250);
    expect(find.text('Safer Choices vs. Actions to Avoid'), findsOneWidget);
  });

  testWidgets('Travel Safety Guide covers car, bus, bicycle and walking', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Travel Safety Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Safe Travel During Storms'), findsOneWidget);
    expect(find.text('Travelling by Car'), findsOneWidget);

    await tester.tap(find.text('Bus'));
    await tester.pumpAndSettle();
    expect(find.text('Travelling by Bus'), findsOneWidget);

    await tester.tap(find.text('Bicycle'));
    await tester.pumpAndSettle();
    expect(find.text('Travelling by Bicycle'), findsOneWidget);

    await tester.tap(find.text('Walking'));
    await tester.pumpAndSettle();
    expect(find.text('Travelling on Foot'), findsOneWidget);
  });

  testWidgets('Interactive pre-storm checklist lets users mark tasks completed', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    final safetyHub = find.byType(SafetyHubScreen);
    await tester.tap(find.descendant(of: safetyHub, matching: find.text('Storm Kit')));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: safetyHub, matching: find.text('Pre-Storm')));
    await tester.pumpAndSettle();

    expect(find.text('Pre-Storm: 0/7'), findsOneWidget);
    expect(find.text('Charge phones & power banks'), findsOneWidget);
    expect(find.text('Prepare a torch & spare batteries'), findsOneWidget);
    expect(find.text('Check emergency supplies'), findsOneWidget);
    expect(find.text('Secure loose outdoor objects'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Monitor official weather alerts'), 200);
    expect(find.text('Monitor official weather alerts'), findsOneWidget);

    await tester.tap(find.text('Monitor official weather alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Pre-Storm: 1/7'), findsOneWidget);
  });

  testWidgets('Emergency Kit page lists essential items and tracks checkboxes', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Emergency Kit Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Kit'), findsOneWidget);
    expect(find.text('0 / 8 Packed'), findsOneWidget);
    expect(find.text('Drinking water (3L per person/day)'), findsOneWidget);
    expect(find.text('Torch (LED flashlight)'), findsOneWidget);
    expect(find.text('Spare batteries'), findsOneWidget);
    expect(find.text('First-aid supplies'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Power banks & charging cables'), 200);
    expect(find.text('Essential medicines'), findsOneWidget);
    expect(find.text('Power banks & charging cables'), findsOneWidget);

    await tester.tap(find.text('Power banks & charging cables'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('1 / 8 Packed'), -200);
    expect(find.text('1 / 8 Packed'), findsOneWidget);
  });

  testWidgets('Weather Alerts screen shows Normal, Watch, Warning with zero fake live alerts', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Weather Alerts & Levels'), 250);
    await tester.tap(find.text('Weather Alerts & Levels'));
    await tester.pumpAndSettle();

    expect(find.text('Weather Alerts'), findsOneWidget);
    expect(find.text('Select a Location for Official Alerts'), findsOneWidget);
    expect(find.text('Official Alerts (0)'), findsOneWidget);
    expect(find.text('Your Logged Storm Alerts (0)'), findsOneWidget);
    expect(find.text('Normal'), findsWidgets);
    expect(find.text('Watch'), findsWidgets);
    expect(find.text('Warning'), findsWidgets);

    await tester.tap(find.text('Warning').first);
    await tester.pumpAndSettle();
    expect(find.text('Thunderstorm Warning'), findsOneWidget);
  });

  testWidgets('After-Storm Safety page covers power lines, electrical gear, floods and trees', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('Safety'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('After-Storm Safety Guide'), 250);
    await tester.tap(find.text('After-Storm Safety Guide'));
    await tester.pumpAndSettle();

    expect(find.text('After-Storm Safety'), findsOneWidget);
    expect(find.text('After the Storm Passes'), findsOneWidget);
    expect(find.text('Fallen Power Lines'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Damaged Electrical Equipment'), 250);
    expect(find.text('Damaged Electrical Equipment'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Flooded Areas'), 250);
    expect(find.text('Flooded Areas'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Unstable Trees & Debris'), 250);
    expect(find.text('Unstable Trees & Debris'), findsOneWidget);
  });

  testWidgets('Settings allows enabling and disabling local notifications', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Enable local notifications'), 250);
    expect(find.text('Enable local notifications'), findsOneWidget);
    expect(find.text('Safety reminders'), findsOneWidget);
    expect(find.text('Checklist reminders'), findsOneWidget);

    await tester.tap(find.text('Enable local notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Send Test'), findsOneWidget);
    expect(find.text('Checklist Alert'), findsOneWidget);

    await tester.tap(find.text('Enable local notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Send Test'), findsNothing);
  });

  testWidgets('Settings displays offline safety pack status and save button', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Essential Offline Safety Pack'), 250);
    expect(find.text('Essential Offline Safety Pack'), findsOneWidget);
    expect(find.text('Offline Ready'), findsOneWidget);
    expect(find.text('Save / Refresh Offline Copy'), findsOneWidget);
  });

  testWidgets('Settings covers language, accessibility, app info and privacy policy', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Language Selection'), 250);
    expect(find.text('Language Selection'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    await tester.tap(find.text('தமிழ் (Tamil)'));
    await tester.pumpAndSettle();
    expect(find.text('TA'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Accessibility Options'), 250);
    expect(find.text('Larger text size'), findsOneWidget);
    expect(find.text('High contrast borders'), findsOneWidget);
    expect(find.text('Reduce animations'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('App Information'), 250);
    expect(find.text('App Information'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Privacy Policy'), 250);
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text('Your Privacy Comes First'), findsOneWidget);
    expect(find.text('Local On-Device Storage'), findsOneWidget);
  });

  testWidgets('Emergency contacts support adding and deleting offline', (tester) async {
    await tester.pumpWidget(const StormSafeApp(showSplash: false, showOnboarding: false));

    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Add first contact'), 250);
    await tester.tap(find.text('Add first contact'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Maya Patel');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.enterText(fields.at(2), 'Sister');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Maya Patel'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Maya Patel'), findsNothing);
  });
}
