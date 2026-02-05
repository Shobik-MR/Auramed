class AIGuidanceService {
  static Map<String, List<String>> emergencyInstructions = {
    'breathing': [
      '1. Check if person is conscious and responsive',
      '2. Tilt head back slightly, lift chin',
      '3. Check for breathing for 10 seconds',
      '4. If not breathing, start CPR immediately',
      '5. Call emergency services if not done already',
      '6. Continue rescue breathing: 1 breath every 5-6 seconds',
      '7. Monitor pulse and breathing continuously',
    ],
    'cardiac': [
      '1. Check responsiveness - tap shoulders, shout "Are you OK?"',
      '2. Call emergency services immediately',
      '3. Check pulse at neck (carotid artery)',
      '4. If no pulse, begin chest compressions',
      '5. Push hard and fast in center of chest',
      '6. Compress at least 2 inches deep',
      '7. Allow complete chest recoil between compressions',
      '8. Give 30 compressions, then 2 rescue breaths',
    ],
    'fracture': [
      '1. Do not move the injured person unless necessary',
      '2. Stop any bleeding with direct pressure',
      '3. Immobilize the injured area',
      '4. Apply ice wrapped in cloth to reduce swelling',
      '5. Support the injured limb with splints if available',
      '6. Monitor for signs of shock',
      '7. Keep person warm and comfortable',
    ],
    'unconscious': [
      '1. Check responsiveness - tap and shout',
      '2. Call emergency services immediately',
      '3. Check airway - tilt head, lift chin',
      '4. Check breathing and pulse',
      '5. If breathing normally, place in recovery position',
      '6. If not breathing, start CPR',
      '7. Monitor vital signs continuously',
      '8. Do not give food or water',
    ],
    'bleeding': [
      '1. Apply direct pressure to wound with clean cloth',
      '2. Elevate injured area above heart level if possible',
      '3. Do not remove embedded objects',
      '4. If bleeding soaks through, add more layers',
      '5. Apply pressure to pressure points if needed',
      '6. Watch for signs of shock',
      '7. Keep person warm and lying down',
    ],
    'burns': [
      '1. Remove person from heat source safely',
      '2. Cool burn with cool (not cold) water for 10-20 minutes',
      '3. Remove jewelry/clothing before swelling starts',
      '4. Do not break blisters',
      '5. Cover with sterile, non-adhesive bandage',
      '6. Do not apply ice, butter, or ointments',
      '7. Monitor for signs of shock',
    ],
  };

  static List<String> getInstructions(String emergencyType) {
    return emergencyInstructions[emergencyType.toLowerCase()] ?? [
      '1. Stay calm and assess the situation',
      '2. Call emergency services immediately',
      '3. Do not move the person unless necessary',
      '4. Monitor breathing and consciousness',
      '5. Provide comfort and reassurance',
      '6. Wait for professional medical help',
    ];
  }

  static String getEmergencyTip(String emergencyType) {
    switch (emergencyType.toLowerCase()) {
      case 'breathing':
        return 'Remember: Look, Listen, Feel for breathing. If absent, start rescue breathing immediately.';
      case 'cardiac':
        return 'CPR Rhythm: Push hard, push fast, allow complete recoil. 100-120 compressions per minute.';
      case 'fracture':
        return 'Immobilize above and below the fracture site. Do not try to realign bones.';
      case 'unconscious':
        return 'Recovery position: On their side, head tilted back, top leg bent for stability.';
      case 'bleeding':
        return 'Direct pressure is key. If bleeding doesn\'t stop, apply pressure to arterial pressure points.';
      case 'burns':
        return 'Cool water only. Never use ice, butter, or home remedies on burns.';
      default:
        return 'Stay calm, call for help, and follow basic first aid principles.';
    }
  }
}