/// All user-facing copy lives here so a single edit changes the vibe app-wide.
/// Keep it short, punchy, lowercase-loving, and brainrot-adjacent.
class AppStrings {
  AppStrings._();

  static const appName = 'Cursed Arcade';
  static const tagline = 'meme games. made by you. instantly cursed.';

  static const onboardingSlides = <(String, String, String)>[
    ('📸', 'YOUR FACE.\nYOUR GAME.', 'pick any image. it becomes a playable character.'),
    ('🔊', 'YOUR SOUNDS.\nYOUR CHAOS.', 'add air horns, vines, voice notes. anything goes.'),
    ('🎮', 'TAP. PLAY.\nSHARE.', 'screenshot the chaos. send it to the group chat.'),
  ];

  // Default meme text bank (used if user doesn't supply any).
  static const defaultMemeTexts = <String>[
    'SKIBIDI',
    'L + RATIO',
    'GYATT',
    'OHIO',
    'RIZZLER',
    'NO WAY 💀',
    'GOOFY AHH',
    'GRIMACE SHAKE',
    'SIGMA',
    'MOG',
    'BRO IS COOKED',
    'IT\'S OVER',
    'FANUM TAX',
    'BUSSIN',
    'NPC MOMENT',
    'AURA -1000',
  ];

  static const shareCaption =
      'made this with Cursed Arcade — make your own meme game 🎮💀';
}
