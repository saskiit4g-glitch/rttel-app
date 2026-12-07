class DhikrItem {
  final String title;
  final String text;
  final String repeat;

  const DhikrItem({
    required this.title,
    required this.text,
    required this.repeat,
  });
}

const List<DhikrItem> kMorningAdhkar = [
  DhikrItem(
    title: 'سيد الاستغفار',
    text: 'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي فإنه لا يغفر الذنوب إلا أنت.',
    repeat: 'مرة واحدة',
  ),
  DhikrItem(
    title: 'أصبحنا وأصبح الملك لله',
    text: 'أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.',
    repeat: 'مرة واحدة',
  ),
  DhikrItem(
    title: 'بسم الله الذي لا يضر مع اسمه شيء',
    text: 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.',
    repeat: '3 مرات',
  ),
];

const List<DhikrItem> kEveningAdhkar = [
  DhikrItem(
    title: 'سيد الاستغفار',
    text: 'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي فإنه لا يغفر الذنوب إلا أنت.',
    repeat: 'مرة واحدة',
  ),
  DhikrItem(
    title: 'أمسينا وأمسى الملك لله',
    text: 'أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.',
    repeat: 'مرة واحدة',
  ),
  DhikrItem(
    title: 'أعوذ بكلمات الله التامات',
    text: 'أعوذ بكلمات الله التامات من شر ما خلق.',
    repeat: '3 مرات',
  ),
];

const List<DhikrItem> kSleepAdhkar = [
  DhikrItem(
    title: 'دعاء النوم',
    text: 'باسمك اللهم أموت وأحيا.',
    repeat: 'مرة واحدة',
  ),
  DhikrItem(
    title: 'تسبيح النوم',
    text: 'سبحان الله (33)، الحمد لله (33)، الله أكبر (34).',
    repeat: 'مرة واحدة',
  ),
];

const List<String> kRandomAdhkar = [
  'سبحان الله وبحمده، سبحان الله العظيم',
  'اللهم صل وسلم على نبينا محمد',
  'أستغفر الله العظيم وأتوب إليه',
  'اللهم أنت ربي لا إله إلا أنت خلقتني وأنا عبدك',
  'لا حول ولا قوة إلا بالله العلي العظيم',
];

const List<Map<String, String>> kQaidaLetters = [
  {'letter': 'أ', 'name': 'ألف'},
  {'letter': 'ب', 'name': 'باء'},
  {'letter': 'ت', 'name': 'تاء'},
  {'letter': 'ث', 'name': 'ثاء'},
  {'letter': 'ج', 'name': 'جيم'},
  {'letter': 'ح', 'name': 'حاء'},
  {'letter': 'خ', 'name': 'خاء'},
  {'letter': 'د', 'name': 'دال'},
  {'letter': 'ذ', 'name': 'ذال'},
  {'letter': 'ر', 'name': 'راء'},
  {'letter': 'ز', 'name': 'زاي'},
  {'letter': 'س', 'name': 'سين'},
  {'letter': 'ش', 'name': 'شين'},
  {'letter': 'ص', 'name': 'صاد'},
  {'letter': 'ض', 'name': 'ضاد'},
  {'letter': 'ط', 'name': 'طاء'},
  {'letter': 'ظ', 'name': 'ظاء'},
  {'letter': 'ع', 'name': 'عين'},
  {'letter': 'غ', 'name': 'غين'},
  {'letter': 'ف', 'name': 'فاء'},
  {'letter': 'ق', 'name': 'قاف'},
  {'letter': 'ك', 'name': 'كاف'},
  {'letter': 'ل', 'name': 'لام'},
  {'letter': 'م', 'name': 'ميم'},
  {'letter': 'ن', 'name': 'نون'},
  {'letter': 'هـ', 'name': 'هاء'},
  {'letter': 'و', 'name': 'واو'},
  {'letter': 'ي', 'name': 'ياء'},
];
