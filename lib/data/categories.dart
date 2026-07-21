import 'words_ar.dart';
import 'words_en.dart';

/// Supported gameplay languages. Arabic content is added in a later phase;
/// the structure (nameAr / wordsAr) is in place so wiring it is data-only.
enum WordLang { en, ar }

/// A themed word pack. In Journey mode the secret word is drawn from the
/// category (the theme acts as a soft clue), while the player may still guess
/// any valid word.
class WordCategory {
  const WordCategory({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.emoji,
    required this.wordsEn,
    this.wordsAr = const [],
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String emoji;
  final List<String> wordsEn;
  final List<String> wordsAr;

  String name(WordLang lang) => lang == WordLang.ar ? nameAr : nameEn;
  List<String> words(WordLang lang) => lang == WordLang.ar ? wordsAr : wordsEn;
}

const List<WordCategory> kCategories = [
  WordCategory(
    id: 'sports',
    nameEn: 'Sports',
    nameAr: 'رياضة',
    emoji: '⚽',
    wordsEn: [
      'ski', 'run', 'gym', 'jog', 'row', 'golf', 'judo', 'swim', 'race',
      'team', 'goal', 'ball', 'bike', 'surf', 'dive', 'kick', 'jump', 'yoga',
      'rugby', 'darts', 'medal', 'score', 'coach', 'arena', 'match', 'pitch',
      'field', 'track', 'boxer', 'relay', 'vault', 'tennis', 'soccer',
      'hockey', 'karate', 'squash', 'rowing', 'diving', 'skiing', 'runner',
      'boxing', 'league', 'player', 'racket', 'helmet', 'jersey', 'trophy',
      'winner', 'season',
    ],
  ),
  WordCategory(
    id: 'food',
    nameEn: 'Food',
    nameAr: 'أكل',
    emoji: '🍔',
    wordsEn: [
      'pie', 'egg', 'jam', 'ham', 'nut', 'cake', 'rice', 'meat', 'fish',
      'soup', 'taco', 'corn', 'bean', 'lamb', 'beef', 'pork', 'herb', 'mint',
      'kiwi', 'plum', 'pear', 'lime', 'bread', 'pizza', 'pasta', 'sushi',
      'salad', 'steak', 'candy', 'honey', 'lemon', 'mango', 'peach', 'onion',
      'olive', 'grape', 'melon', 'toast', 'donut', 'curry', 'bacon', 'syrup',
      'cheese', 'tomato', 'potato', 'carrot', 'banana', 'orange', 'butter',
      'cookie', 'pepper', 'muffin', 'waffle', 'noodle', 'cereal', 'garlic',
      'ginger', 'pickle', 'walnut', 'yogurt', 'burger',
    ],
  ),
  WordCategory(
    id: 'drinks',
    nameEn: 'Drinks',
    nameAr: 'مشروبات',
    emoji: '🥤',
    wordsEn: [
      'tea', 'cola', 'soda', 'milk', 'wine', 'beer', 'juice', 'water', 'latte',
      'cider', 'mocha', 'cocoa', 'tonic', 'shake', 'punch', 'syrup', 'coffee',
      'nectar', 'brandy', 'whisky', 'mojito', 'frappe', 'squash', 'liquor',
    ],
  ),
  WordCategory(
    id: 'animals',
    nameEn: 'Animals',
    nameAr: 'حيوانات',
    emoji: '🦁',
    wordsEn: [
      'cat', 'dog', 'cow', 'pig', 'ant', 'bee', 'fox', 'owl', 'bat', 'rat',
      'hen', 'ape', 'elk', 'lion', 'bear', 'wolf', 'frog', 'goat', 'deer',
      'duck', 'crab', 'swan', 'dove', 'hawk', 'mole', 'seal', 'toad', 'lamb',
      'mule', 'pony', 'wasp', 'moth', 'tiger', 'horse', 'zebra', 'sheep',
      'snake', 'mouse', 'eagle', 'shark', 'whale', 'koala', 'panda', 'camel',
      'sloth', 'otter', 'moose', 'hyena', 'robin', 'raven', 'gecko', 'llama',
      'monkey', 'rabbit', 'donkey', 'turtle', 'parrot', 'salmon', 'beaver',
      'badger', 'weasel', 'ferret', 'falcon', 'iguana', 'jaguar', 'walrus',
      'turkey', 'spider', 'lizard', 'kitten', 'hornet',
    ],
  ),
  WordCategory(
    id: 'nature',
    nameEn: 'Nature',
    nameAr: 'طبيعة',
    emoji: '🌳',
    wordsEn: [
      'sky', 'sea', 'sun', 'tree', 'leaf', 'rock', 'sand', 'lake', 'hill',
      'rain', 'snow', 'wind', 'star', 'moon', 'cave', 'reef', 'dune', 'peak',
      'palm', 'fern', 'moss', 'bush', 'soil', 'wave', 'river', 'ocean',
      'beach', 'cloud', 'storm', 'plant', 'grass', 'stone', 'coast', 'swamp',
      'marsh', 'frost', 'ridge', 'delta', 'creek', 'brook', 'petal', 'trunk',
      'forest', 'valley', 'desert', 'jungle', 'canyon', 'meadow', 'island',
      'summit', 'breeze', 'flower', 'autumn', 'spring', 'winter', 'nature',
      'lagoon', 'pebble', 'branch',
    ],
  ),
  WordCategory(
    id: 'things',
    nameEn: 'Things',
    nameAr: 'أشياء',
    emoji: '🏠',
    wordsEn: [
      'cup', 'pen', 'bed', 'key', 'box', 'fan', 'jar', 'pot', 'mug', 'mat',
      'rug', 'bin', 'pan', 'lamp', 'sofa', 'desk', 'door', 'fork', 'bowl',
      'dish', 'soap', 'comb', 'book', 'ring', 'belt', 'sock', 'shoe', 'coat',
      'vase', 'rope', 'nail', 'hook', 'tape', 'chair', 'table', 'knife',
      'spoon', 'plate', 'towel', 'clock', 'brush', 'broom', 'frame', 'watch',
      'glass', 'phone', 'shelf', 'light', 'radio', 'drill', 'screw', 'pillow',
      'mirror', 'basket', 'candle', 'carpet', 'bucket', 'hanger', 'wallet',
      'kettle', 'teapot', 'drawer', 'ladder', 'needle', 'button', 'zipper',
      'pencil', 'eraser', 'remote', 'ribbon',
    ],
  ),
  WordCategory(
    id: 'places',
    nameEn: 'Places',
    nameAr: 'أماكن',
    emoji: '🗺️',
    wordsEn: [
      'zoo', 'inn', 'bar', 'park', 'cafe', 'city', 'town', 'shop', 'mall',
      'dock', 'port', 'farm', 'pool', 'bank', 'gate', 'road', 'lane', 'camp',
      'fort', 'pier', 'yard', 'beach', 'hotel', 'store', 'plaza', 'motel',
      'court', 'arena', 'tower', 'villa', 'diner', 'lobby', 'ranch', 'cabin',
      'manor', 'abbey', 'alley', 'depot', 'kiosk', 'oasis', 'museum', 'school',
      'market', 'castle', 'bridge', 'temple', 'palace', 'garden', 'office',
      'chapel', 'bakery', 'cinema', 'prison', 'harbor', 'resort', 'subway',
      'bistro', 'saloon', 'studio',
    ],
  ),
  WordCategory(
    id: 'body',
    nameEn: 'Body',
    nameAr: 'جسم الإنسان',
    emoji: '💪',
    wordsEn: [
      'arm', 'leg', 'ear', 'eye', 'jaw', 'lip', 'rib', 'toe', 'gum', 'hip',
      'hand', 'foot', 'head', 'neck', 'knee', 'nose', 'hair', 'chin', 'palm',
      'heel', 'vein', 'bone', 'skin', 'nail', 'brow', 'lung', 'lobe', 'sole',
      'elbow', 'wrist', 'ankle', 'thumb', 'chest', 'spine', 'liver', 'brain',
      'tooth', 'cheek', 'scalp', 'organ', 'joint', 'nerve', 'pulse', 'molar',
      'tibia', 'femur', 'finger', 'throat', 'muscle', 'tongue', 'kidney',
      'tendon', 'marrow', 'cornea', 'biceps', 'eyelid', 'palate', 'tonsil',
      'spleen', 'thorax',
    ],
  ),
  WordCategory(
    id: 'tech',
    nameEn: 'Tech',
    nameAr: 'تكنولوجيا',
    emoji: '💻',
    wordsEn: [
      'app', 'web', 'ram', 'usb', 'bot', 'chip', 'data', 'code', 'file',
      'link', 'wifi', 'byte', 'disk', 'port', 'host', 'node', 'scan', 'blog',
      'spam', 'ping', 'boot', 'menu', 'icon', 'mouse', 'modem', 'robot',
      'cable', 'virus', 'pixel', 'drive', 'email', 'login', 'video', 'audio',
      'cloud', 'cyber', 'debug', 'array', 'queue', 'cache', 'macro', 'laser',
      'laptop', 'screen', 'server', 'router', 'gadget', 'tablet', 'sensor',
      'folder', 'output', 'memory', 'binary', 'cursor', 'kernel', 'plugin',
      'switch', 'stream', 'upload', 'backup',
    ],
  ),
];

/// Synthetic id for the "Mixed" pack that pulls from every category.
const String kMixedCategoryId = 'mixed';

/// Look up a category by id (null for the Mixed pack).
WordCategory? categoryById(String id) {
  for (final c in kCategories) {
    if (c.id == id) return c;
  }
  return null;
}

/// Every category word (deduped) — the random pool for the single Play mode.
final List<String> kAllPlayWords = () {
  final s = <String>{};
  for (final c in kCategories) {
    s.addAll(c.wordsEn);
  }
  return s.toList();
}();

/// First category that contains [word], used for the in-game field label.
WordCategory? categoryOfWord(String word, [WordLang lang = WordLang.en]) {
  if (lang == WordLang.ar) {
    final id = arabicCategoryId(word);
    return id == null ? null : categoryById(id);
  }
  final w = word.toLowerCase();
  for (final c in kCategories) {
    if (c.wordsEn.contains(w)) return c;
  }
  return null;
}

/// The random word pool for Play in the given language.
List<String> playPool(WordLang lang) =>
    lang == WordLang.ar ? kAllPlayWordsAr : kAllPlayWords;

/// The ordered list of words for a category's Journey (easy → hard: shorter
/// words first, then alphabetical). For [kMixedCategoryId], merges all
/// categories. Result is deterministic so saved level always maps to the same
/// word.
List<String> journeyWords(String categoryId, WordLang lang) {
  final List<String> source;
  if (categoryId == kMixedCategoryId) {
    final all = <String>{};
    for (final c in kCategories) {
      all.addAll(c.words(lang));
    }
    source = all.toList();
  } else {
    source = [...(categoryById(categoryId)?.words(lang) ?? const [])];
  }
  source.sort((a, b) =>
      a.length != b.length ? a.length - b.length : a.compareTo(b));
  return source;
}

/// Adds every category word into the per-length valid-guess sets so themed
/// answers are always typeable. Idempotent; call once at startup.
void registerCategoryWords() {
  void add(String w) {
    final len = w.length;
    if (len < kMinWordLength || len > kMaxWordLength) return;
    (kValidByLength[len] ??= <String>{}).add(w);
  }

  for (final c in kCategories) {
    c.wordsEn.forEach(add);
    c.wordsAr.forEach(add);
  }
}
