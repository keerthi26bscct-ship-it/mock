import 'package:material_ui/material_ui.dart';

import '../../models/checklist_item.dart';
import '../../models/emergency_contact.dart';
import '../../models/safety_guide.dart';
import '../enums/storm_enums.dart';

abstract final class StormSafetyData {
  static const List<SafetyGuide> guides = [
    SafetyGuide(
      id: 'indoors-core',
      title: 'Indoor Shelter Basics',
      subtitle: 'Stay away from wiring, plumbing, and windows',
      category: SafetyCategory.indoors,
      icon: Icons.home_outlined,
      priorityLabel: 'Essential',
      summary:
          'A sturdy, fully enclosed building with electrical wiring and plumbing offers the strongest protection against lightning because current travels through grounded frames instead of people.',
      doList: [
        'Close all exterior doors, windows, and blinds to reduce flying glass risk.',
        'Move to an interior room on a lower floor away from skylights and glass doors.',
        'Unplug non-essential electronics and appliances before the storm arrives.',
        'Use battery-powered radios, phones, or flashlights for updates and light.',
        'Keep pets inside and away from exterior doors and metal crates.',
      ],
      dontList: [
        'Do not take showers, wash dishes, or touch faucets — lightning travels through pipes.',
        'Do not use corded landline phones or plug-in electronics during the storm.',
        'Do not lean against concrete walls or lie on concrete floors containing metal rebar.',
        'Do not stand near open porches, garages, or screen doors to watch the storm.',
      ],
    ),
    SafetyGuide(
      id: 'outdoors-caught',
      title: 'Caught Outdoors Without Shelter',
      subtitle: 'Last-resort actions when no building is reachable',
      category: SafetyCategory.outdoors,
      icon: Icons.forest_outlined,
      priorityLabel: 'Urgent',
      summary:
          'No outdoor place is truly safe during a thunderstorm. Always move toward a sturdy enclosed building or hard-top metal vehicle first. Use these steps only if trapped.',
      doList: [
        'Head immediately down from ridges, rooftops, hills, and open fields.',
        'Leave water right away — lakes, pools, beaches, and boats are high-risk targets.',
        'Spread out if you are in a group (at least 15 meters / 50 feet apart).',
        'Seek a low, dry spot surrounded by uniform shorter trees rather than one tall tree.',
        'If hair stands on end or skin tingles, crouch low on the balls of your feet and cover your ears.',
      ],
      dontList: [
        'Never shelter under an isolated tall tree, gazebo, tent, or open-sided pavilion.',
        'Never lie flat on the ground — this increases exposure to ground current.',
        'Avoid touching metal fences, bleachers, umbrellas, golf clubs, or bicycles.',
        'Do not resume outdoor sports until 30 minutes after the final thunder.',
      ],
    ),
    SafetyGuide(
      id: 'vehicle-safety',
      title: 'Driving & Vehicle Shelter',
      subtitle: 'Using a hard-top metal vehicle safely',
      category: SafetyCategory.vehicle,
      icon: Icons.directions_car_outlined,
      priorityLabel: 'High',
      summary:
          'A hard-top metal vehicle with windows rolled up directs lightning around the exterior shell (a Faraday effect) into the ground. Convertibles, golf carts, and motorcycles offer no protection.',
      doList: [
        'Pull completely off the roadway into a safe area away from tall trees and power lines.',
        'Turn on hazard lights, shift into park, and engage the parking brake.',
        'Keep all windows tightly closed and stay inside until the storm passes.',
        'Avoid touching metal door handles, radio dials, or the vehicle frame during lightning.',
        'Wait inside for at least 30 minutes after the last thunder if no building is nearby.',
      ],
      dontList: [
        'Never drive through flooded roadways — turn around, don’t drown.',
        'Do not stop under highway overpasses where traffic and flash flooding create hazards.',
        'Never touch connected charging cables on electric vehicles during a storm.',
        'Do not step out to check damage until lightning has clearly ended and lines are safe.',
      ],
    ),
    SafetyGuide(
      id: 'first-aid',
      title: 'Lightning Strike First Aid',
      subtitle: 'Immediate life-saving steps for a victim',
      category: SafetyCategory.firstAid,
      icon: Icons.medical_services_outlined,
      priorityLabel: 'Critical',
      summary:
          'Lightning victims do NOT carry an electrical charge and are completely safe to touch immediately. Most fatalities occur from sudden cardiac arrest, so fast CPR saves lives.',
      doList: [
        'Call emergency services right away and state it is a lightning strike injury.',
        'Check scene safety first; move the victim only if an ongoing strike threat exists.',
        'Check breathing and pulse immediately — start CPR (chest compressions) if unresponsive.',
        'Use an AED (Automated External Defibrillator) as soon as one is available.',
        'Treat visible burns with clean, dry dressings and keep the person warm until help arrives.',
      ],
      dontList: [
        'Do not hesitate to touch or help a lightning strike victim — they cannot shock you.',
        'Do not apply ice, butter, or ointments directly to electrical burn areas.',
        'Do not move someone with suspected neck or spine injury unless in immediate danger.',
      ],
    ),
    SafetyGuide(
      id: 'power-outage',
      title: 'Blackouts & Downed Lines',
      subtitle: 'Protecting your family when the grid goes down',
      category: SafetyCategory.indoors,
      icon: Icons.power_off_outlined,
      priorityLabel: 'High',
      summary:
          'Thunderstorms frequently cause power surges and downed electrical cables. Treat every fallen wire as live and lethal even if it is not sparking.',
      doList: [
        'Use LED flashlights or headlamps instead of open-flame candles.',
        'Keep refrigerator and freezer doors closed to preserve food longer.',
        'Disconnect sensitive appliances to protect against restoration power surges.',
        'Stay at least 10 meters (35 feet) away from any downed power line or puddle near it.',
        'Operate portable generators strictly outdoors, far from windows and vents.',
      ],
      dontList: [
        'Never drive over downed lines or touch objects in contact with them.',
        'Never run a generator, grill, or camp stove inside a home, basement, or garage.',
        'Never use tap water if local officials issue a boil-water notice after flooding.',
      ],
    ),
    SafetyGuide(
      id: 'myths-facts',
      title: 'Lightning Myths vs. Facts',
      subtitle: 'Separate proven science from dangerous myths',
      category: SafetyCategory.myths,
      icon: Icons.psychology_outlined,
      priorityLabel: 'Learn',
      summary:
          'Misunderstandings about lightning lead to preventable injuries every year. Review the core scientific facts below and share them with family members.',
      doList: [
        'FACT: Lightning can strike the same place twice — tall towers are struck dozens of times a year.',
        'FACT: "Bolts from the blue" can strike 15+ km (10+ miles) away from falling rain.',
        'FACT: Rubber-soled shoes and rubber tires do NOT protect you from lightning.',
        'FACT: Victims do NOT hold an electrical charge and can receive CPR immediately.',
        'FACT: Even small indoor plumbing surges can injure someone washing hands or showering.',
      ],
      dontList: [
        'MYTH: "If there is no rain overhead, I am safe." — False! Lightning strikes well ahead of rain.',
        'MYTH: "Small porches and bus shelters are safe." — False! Only enclosed wired buildings are safe.',
        'MYTH: "Metal jewelry attracts lightning." — False, though metal can worsen contact burns.',
      ],
    ),
  ];

  static const List<ChecklistItem> defaultChecklist = [
    ChecklistItem(
      id: 'kit-flashlight',
      title: 'LED flashlight & spare batteries',
      subtitle: 'Safer than candles during storm blackouts',
      category: ChecklistCategory.emergencyKit,
    ),
    ChecklistItem(
      id: 'kit-powerbank',
      title: 'Charged power bank & phone cables',
      subtitle: 'Keep mobile battery above 80% before storms',
      category: ChecklistCategory.emergencyKit,
    ),
    ChecklistItem(
      id: 'kit-water',
      title: 'Drinking water (3L per person/day)',
      subtitle: 'At least a 24–72 hour offline supply',
      category: ChecklistCategory.emergencyKit,
    ),
    ChecklistItem(
      id: 'kit-firstaid',
      title: 'Compact first-aid kit & essential meds',
      subtitle: 'Bandages, antiseptic wipes, and prescriptions',
      category: ChecklistCategory.emergencyKit,
    ),
    ChecklistItem(
      id: 'kit-radio',
      title: 'Battery or hand-crank weather radio',
      subtitle: 'Receive alerts if cellular networks fail',
      category: ChecklistCategory.emergencyKit,
    ),
    ChecklistItem(
      id: 'kit-whistle',
      title: 'Emergency whistle & thermal blanket',
      subtitle: 'Signaling and warmth if stranded',
      category: ChecklistCategory.emergencyKit,
    ),
    ChecklistItem(
      id: 'prep-unplug',
      title: 'Unplug sensitive electronics & routers',
      subtitle: 'Reduces surge damage from nearby strikes',
      category: ChecklistCategory.homePrep,
    ),
    ChecklistItem(
      id: 'prep-secure',
      title: 'Secure loose outdoor furniture & tools',
      subtitle: 'Prevents wind-blown debris damage',
      category: ChecklistCategory.homePrep,
    ),
    ChecklistItem(
      id: 'prep-windows',
      title: 'Lock windows, doors, and roof vents',
      subtitle: 'Stops rain intrusion and flying glass',
      category: ChecklistCategory.homePrep,
    ),
    ChecklistItem(
      id: 'prep-drains',
      title: 'Clear balconies and roof drain grates',
      subtitle: 'Helps prevent sudden waterlogging',
      category: ChecklistCategory.homePrep,
    ),
    ChecklistItem(
      id: 'during-indoors',
      title: 'Confirm everyone & pets are indoors',
      subtitle: 'Account for all family members immediately',
      category: ChecklistCategory.duringStorm,
    ),
    ChecklistItem(
      id: 'during-plumbing',
      title: 'Avoid running water and corded devices',
      subtitle: 'No showers, dishwashing, or wall chargers',
      category: ChecklistCategory.duringStorm,
    ),
    ChecklistItem(
      id: 'during-3030',
      title: 'Track last thunder with the 30-30 timer',
      subtitle: 'Wait a full 30 minutes before going outside',
      category: ChecklistCategory.duringStorm,
    ),
    ChecklistItem(
      id: 'after-lines',
      title: 'Check for downed lines & broken trees',
      subtitle: 'Stay at least 10 m away from fallen cables',
      category: ChecklistCategory.afterStorm,
    ),
    ChecklistItem(
      id: 'after-flood',
      title: 'Avoid standing floodwater on roads',
      subtitle: 'Hidden debris and energized cables pose hazards',
      category: ChecklistCategory.afterStorm,
    ),
    ChecklistItem(
      id: 'after-restock',
      title: 'Inspect home damage & restock kit',
      subtitle: 'Photograph damage safely before cleanup',
      category: ChecklistCategory.afterStorm,
    ),
  ];

  static const List<EmergencyContact> defaultContacts = [
    EmergencyContact(
      id: 'preset-global-112',
      name: 'National Emergency Helpline',
      phone: '112',
      relation: 'India / EU / Universal GSM',
      isPreset: true,
    ),
    EmergencyContact(
      id: 'preset-us-911',
      name: 'Emergency Services (US / CA)',
      phone: '911',
      relation: 'Police, Fire & Medical',
      isPreset: true,
    ),
    EmergencyContact(
      id: 'preset-ndma',
      name: 'Disaster Management Helpline',
      phone: '1078',
      relation: 'India NDMA Control Room',
      isPreset: true,
    ),
    EmergencyContact(
      id: 'preset-ambulance',
      name: 'Ambulance / Medical Emergency',
      phone: '108',
      relation: 'India Emergency Medical',
      isPreset: true,
    ),
  ];
}
