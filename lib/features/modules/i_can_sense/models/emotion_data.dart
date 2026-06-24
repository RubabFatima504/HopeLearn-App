const String _imgBase  = 'assets/images/modules/i_can_sense/faces';
const String _learnEn  = 'modules/i_can_sense/learn_emotions/eng';
const String _learnUr  = 'modules/i_can_sense/learn_emotions/urdu';
const String _matchEn  = 'modules/i_can_sense/match_emotions/eng';
const String _matchUr  = 'modules/i_can_sense/match_emotions/urdu';

class EmotionData {
  const EmotionData({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.imagePath,
    required this.learnAudioEn,
    required this.learnAudioUr,
    required this.matchAudioEn,
    required this.matchAudioUr,
  });

  final String id;
  final String nameEn;
  final String nameUr;
  final String imagePath;
  final String learnAudioEn;
  final String learnAudioUr;
  final String matchAudioEn;
  final String matchAudioUr;

  static const List<EmotionData> all = [
    EmotionData(
      id: 'happy',
      nameEn: 'Happy',
      nameUr: 'خوش',
      imagePath: '$_imgBase/happy.png',
      learnAudioEn: '$_learnEn/en_happy.mp3',
      learnAudioUr: '$_learnUr/ur_happy.mp3',
      matchAudioEn: '$_matchEn/en_happy.mp3',
      matchAudioUr: '$_matchUr/ur_happy.mp3',
    ),
    EmotionData(
      id: 'laugh',
      nameEn: 'Laughing',
      nameUr: 'ہنسنا',
      imagePath: '$_imgBase/laugh.png',
      learnAudioEn: '$_learnEn/en_laugh.mp3',
      learnAudioUr: '$_learnUr/ur_laugh.mp3',
      matchAudioEn: '$_matchEn/en_laugh.mp3',
      matchAudioUr: '$_matchUr/ur_laugh.mp3',
    ),
    EmotionData(
      id: 'angry',
      nameEn: 'Angry',
      nameUr: 'غصہ',
      imagePath: '$_imgBase/angry.png',
      learnAudioEn: '$_learnEn/en_angry.mp3',
      learnAudioUr: '$_learnUr/ur_angry.mp3',
      matchAudioEn: '$_matchEn/en_angry.mp3',
      matchAudioUr: '$_matchUr/ur_angry.mp3',
    ),
    EmotionData(
      id: 'crying',
      nameEn: 'Crying',
      nameUr: 'رونا',
      imagePath: '$_imgBase/crying.png',
      learnAudioEn: '$_learnEn/en_crying.mp3',
      learnAudioUr: '$_learnUr/ur_crying.mp3',
      matchAudioEn: '$_matchEn/en_crying.mp3',
      matchAudioUr: '$_matchUr/ur_crying.mp3',
    ),
    EmotionData(
      id: 'shocked',
      nameEn: 'Shocked',
      nameUr: 'حیران',
      imagePath: '$_imgBase/shocked.png',
      learnAudioEn: '$_learnEn/en_shocked.mp3',
      learnAudioUr: '$_learnUr/ur_shocked.mp3',
      matchAudioEn: '$_matchEn/en_shocked.mp3',
      matchAudioUr: '$_matchUr/ur_shocked.mp3',
    ),
    EmotionData(
      id: 'confused',
      nameEn: 'Confused',
      nameUr: 'الجھا ہوا',
      imagePath: '$_imgBase/confused.png',
      learnAudioEn: '$_learnEn/en_confused.mp3',
      learnAudioUr: '$_learnUr/ur_confused.mp3',
      matchAudioEn: '$_matchEn/en_confused.mp3',
      matchAudioUr: '$_matchUr/ur_confused.mp3',
    ),
    EmotionData(
      id: 'disgusted',
      nameEn: 'Disgusted',
      nameUr: 'ناگوار',
      imagePath: '$_imgBase/disgusted.png',
      learnAudioEn: '$_learnEn/en_disgusted.mp3',
      learnAudioUr: '$_learnUr/ur_disgusted.mp3',
      matchAudioEn: '$_matchEn/en_disgusted.mp3',
      matchAudioUr: '$_matchUr/ur_disgusted.mp3',
    ),
    EmotionData(
      id: 'sleepy',
      nameEn: 'Sleepy',
      nameUr: 'نیند',
      imagePath: '$_imgBase/sleepy.png',
      learnAudioEn: '$_learnEn/en_sleepy.mp3',
      learnAudioUr: '$_learnUr/ur_sleepy.mp3',
      matchAudioEn: '$_matchEn/en_sleepy.mp3',
      matchAudioUr: '$_matchUr/ur_sleepy.mp3',
    ),
    EmotionData(
      id: 'silly',
      nameEn: 'Silly',
      nameUr: 'مذاقیہ',
      imagePath: '$_imgBase/silly.png',
      learnAudioEn: '$_learnEn/en_silly.mp3',
      learnAudioUr: '$_learnUr/ur_silly.mp3',
      matchAudioEn: '$_matchEn/en_silly.mp3',
      matchAudioUr: '$_matchUr/ur_silly.mp3',
    ),
    EmotionData(
      id: 'suspicious',
      nameEn: 'Suspicious',
      nameUr: 'شکی',
      imagePath: '$_imgBase/suspicious.png',
      learnAudioEn: '$_learnEn/en_suspicious.mp3',
      learnAudioUr: '$_learnUr/ur_suspicious.mp3',
      matchAudioEn: '$_matchEn/en_suspicious.mp3',
      matchAudioUr: '$_matchUr/ur_suspicious.mp3',
    ),
  ];
}
