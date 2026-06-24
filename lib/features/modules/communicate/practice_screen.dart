import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/constants/app_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PracticeScreen extends StatefulWidget {
  final Map<String, dynamic> category;
  final String language;

  const PracticeScreen({
    super.key,
    required this.category,
    required this.language,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  Map<String, List<Map<String, dynamic>>> allWords = {
    'Animals': [
      {'word_en': 'Cat', 'word_ur': 'بلی', 'emoji': '🐱', 'image': 'cat.png'},
      {'word_en': 'Dog', 'word_ur': 'کتا', 'emoji': '🐶', 'image': 'dog.png'},
      {
        'word_en': 'Bird',
        'word_ur': 'پرندہ',
        'emoji': '🐦',
        'image': 'bird.png',
      },
      {
        'word_en': 'Fish',
        'word_ur': 'مچھلی',
        'emoji': '🐟',
        'image': 'fish.png',
      },
      {'word_en': 'Cow', 'word_ur': 'گائے', 'emoji': '🐄', 'image': 'cow.png'},
      {'word_en': 'Hen', 'word_ur': 'مرغی', 'emoji': '🐔', 'image': 'hen.png'},
      {
        'word_en': 'Horse',
        'word_ur': 'گھوڑا',
        'emoji': '🐎',
        'image': 'horse.png',
      },
      {
        'word_en': 'Goat',
        'word_ur': 'بکری',
        'emoji': '🐐',
        'image': 'goat.png',
      },
      {
        'word_en': 'Sheep',
        'word_ur': 'بھیڑ',
        'emoji': '🐑',
        'image': 'sheep.png',
      },
      {
        'word_en': 'Rabbit',
        'word_ur': 'خرگوش',
        'emoji': '🐰',
        'image': 'rabbit.png',
      },
      {
        'word_en': 'Elephant',
        'word_ur': 'ہاتھی',
        'emoji': '🐘',
        'image': 'elephant.png',
      },
      {'word_en': 'Lion', 'word_ur': 'شیر', 'emoji': '🦁', 'image': 'lion.png'},
      {
        'word_en': 'Tiger',
        'word_ur': 'ببر شیر',
        'emoji': '🐯',
        'image': 'tiger.png',
      },
      {
        'word_en': 'Monkey',
        'word_ur': 'بندر',
        'emoji': '🐒',
        'image': 'monkey.png',
      },
      {'word_en': 'Duck', 'word_ur': 'بطخ', 'emoji': '🦆', 'image': 'duck.png'},
      {
        'word_en': 'Frog',
        'word_ur': 'مینڈک',
        'emoji': '🐸',
        'image': 'frog.png',
      },
      {
        'word_en': 'Butterfly',
        'word_ur': 'تتلی',
        'emoji': '🦋',
        'image': 'butterfly.png',
      },
      {'word_en': 'Bee', 'word_ur': 'مکھی', 'emoji': '🐝', 'image': 'bee.png'},
      {
        'word_en': 'I see a cat',
        'word_ur': 'مجھے ایک بلی نظر آتی ہے',
        'emoji': '🐱',
        'image': 'cat.png',
      },
      {
        'word_en': 'The dog is running',
        'word_ur': 'کتا دوڑ رہا ہے',
        'emoji': '🐶',
        'image': 'dog.png',
      },
      {
        'word_en': 'Birds can fly',
        'word_ur': 'پرندے اڑ سکتے ہیں',
        'emoji': '🐦',
        'image': 'bird.png',
      },
      {
        'word_en': 'Fish live in water',
        'word_ur': 'مچھلی پانی میں رہتی ہے',
        'emoji': '🐟',
        'image': 'fish.png',
      },
    ],
    'Emotions': [
      {
        'word_en': 'Happy',
        'word_ur': 'خوش',
        'emoji': '😊',
        'image': 'happy.png',
      },
      {'word_en': 'Sad', 'word_ur': 'اداس', 'emoji': '😢', 'image': 'sad.png'},
      {
        'word_en': 'Angry',
        'word_ur': 'غصہ',
        'emoji': '😠',
        'image': 'angry.png',
      },
      {
        'word_en': 'Scared',
        'word_ur': 'ڈرا',
        'emoji': '😨',
        'image': 'scared.png',
      },
      {
        'word_en': 'Tired',
        'word_ur': 'تھکا',
        'emoji': '😴',
        'image': 'tired.png',
      },
      {
        'word_en': 'Excited',
        'word_ur': 'پرجوش',
        'emoji': '🤩',
        'image': 'excited.png',
      },
      {
        'word_en': 'Surprised',
        'word_ur': 'حیران',
        'emoji': '😲',
        'image': 'surprised.png',
      },
      {
        'word_en': 'Sick',
        'word_ur': 'بیمار',
        'emoji': '🤒',
        'image': 'sick.png',
      },
      {
        'word_en': 'Better',
        'word_ur': 'ٹھیک',
        'emoji': '😌',
        'image': 'better.png',
      },
      {
        'word_en': 'Love',
        'word_ur': 'محبت',
        'emoji': '❤️',
        'image': 'love.png',
      },
      {
        'word_en': 'Confused',
        'word_ur': 'الجھن',
        'emoji': '😕',
        'image': 'confused.png',
      },
      {
        'word_en': 'Lonely',
        'word_ur': 'اکیلا',
        'emoji': '😔',
        'image': 'lonely.png',
      },
      {
        'word_en': 'I feel happy today',
        'word_ur': 'آج میں خوش ہوں',
        'emoji': '😊',
        'image': 'happy.png',
      },
      {
        'word_en': 'Why are you sad?',
        'word_ur': 'تم اداس کیوں ہو؟',
        'emoji': '😢',
        'image': 'sad.png',
      },
      {
        'word_en': 'Don\'t be angry',
        'word_ur': 'غصہ مت کرو',
        'emoji': '😠',
        'image': 'angry.png',
      },
      {
        'word_en': 'I am scared of dark',
        'word_ur': 'مجھے اندھیرے سے ڈر لگتا ہے',
        'emoji': '😨',
        'image': 'scared.png',
      },
      {
        'word_en': 'I am sleepy',
        'word_ur': 'مجھے نیند آ رہی ہے',
        'emoji': '😴',
        'image': 'sleepy.png',
      },
      {
        'word_en': 'I am bored',
        'word_ur': 'میں بیزار ہوں',
        'emoji': '😒',
        'image': 'bored.png',
      },
    ],
    'Daily Needs': [
      {
        'word_en': 'Water',
        'word_ur': 'پانی',
        'emoji': '💧',
        'image': 'water.png',
      },
      {
        'word_en': 'Milk',
        'word_ur': 'دودھ',
        'emoji': '🥛',
        'image': 'milk.png',
      },
      {
        'word_en': 'Bread',
        'word_ur': 'روٹی',
        'emoji': '🍞',
        'image': 'bread.png',
      },
      {
        'word_en': 'Rice',
        'word_ur': 'چاول',
        'emoji': '🍚',
        'image': 'rice.png',
      },
      {
        'word_en': 'Apple',
        'word_ur': 'سیب',
        'emoji': '🍎',
        'image': 'apple.png',
      },
      {
        'word_en': 'Banana',
        'word_ur': 'کیلا',
        'emoji': '🍌',
        'image': 'banana.png',
      },
      {
        'word_en': 'Juice',
        'word_ur': 'جوس',
        'emoji': '🧃',
        'image': 'juice.png',
      },
      {'word_en': 'Tea', 'word_ur': 'چائے', 'emoji': '🍵', 'image': 'tea.png'},
      {'word_en': 'Egg', 'word_ur': 'انڈہ', 'emoji': '🥚', 'image': 'egg.png'},
      {
        'word_en': 'Sugar',
        'word_ur': 'چینی',
        'emoji': '🍬',
        'image': 'sugar.png',
      },
      {
        'word_en': 'Soap',
        'word_ur': 'صابن',
        'emoji': '🧼',
        'image': 'soap.png',
      },
      {
        'word_en': 'Brush',
        'word_ur': 'برش',
        'emoji': '🪥',
        'image': 'brush.png',
      },
      {
        'word_en': 'Toothpaste',
        'word_ur': 'ٹوتھ پیسٹ',
        'emoji': '🪥',
        'image': 'toothpaste.png',
      },
      {
        'word_en': 'Towel',
        'word_ur': 'تولیہ',
        'emoji': '🧣',
        'image': 'towel.png',
      },
      {
        'word_en': 'Shampoo',
        'word_ur': 'شیمپو',
        'emoji': '🧴',
        'image': 'shampoo.png',
      },
      {
        'word_en': 'Hand',
        'word_ur': 'ہاتھ',
        'emoji': '🖐️',
        'image': 'hand.png',
      },
      {
        'word_en': 'Face',
        'word_ur': 'چہرہ',
        'emoji': '😀',
        'image': 'face.png',
      },
      {
        'word_en': 'Shirt',
        'word_ur': 'قمیض',
        'emoji': '👕',
        'image': 'shirt.png',
      },
      {
        'word_en': 'Pants',
        'word_ur': 'پتلون',
        'emoji': '👖',
        'image': 'pants.png',
      },
      {
        'word_en': 'Shoes',
        'word_ur': 'جوتے',
        'emoji': '👟',
        'image': 'shoes.png',
      },
      {'word_en': 'Cap', 'word_ur': 'ٹوپی', 'emoji': '🧢', 'image': 'cap.png'},
      {
        'word_en': 'Book',
        'word_ur': 'کتاب',
        'emoji': '📖',
        'image': 'book.png',
      },
      {
        'word_en': 'Pencil',
        'word_ur': 'پنسل',
        'emoji': '✏️',
        'image': 'pencil.png',
      },
      {'word_en': 'Ball', 'word_ur': 'گیند', 'emoji': '⚽', 'image': 'ball.png'},
      {
        'word_en': 'Toy',
        'word_ur': 'کھلونا',
        'emoji': '🧸',
        'image': 'toy.png',
      },
      {'word_en': 'Bag', 'word_ur': 'بیگ', 'emoji': '🎒', 'image': 'bag.png'},
      {'word_en': 'Bed', 'word_ur': 'بستر', 'emoji': '🛏️', 'image': 'bed.png'},
      {
        'word_en': 'Chair',
        'word_ur': 'کرسی',
        'emoji': '🪑',
        'image': 'chair.png',
      },
      {
        'word_en': 'Door',
        'word_ur': 'دروازہ',
        'emoji': '🚪',
        'image': 'door.png',
      },
      {
        'word_en': 'Light',
        'word_ur': 'روشنی',
        'emoji': '💡',
        'image': 'light.png',
      },
      {'word_en': 'Fan', 'word_ur': 'پنکھا', 'emoji': '🌀', 'image': 'fan.png'},
      {
        'word_en': 'Table',
        'word_ur': 'میز',
        'emoji': '🪑',
        'image': 'table.png',
      },
      {
        'word_en': 'Window',
        'word_ur': 'کھڑکی',
        'emoji': '🪟',
        'image': 'window.png',
      },
      {
        'word_en': 'Kitchen',
        'word_ur': 'کچن',
        'emoji': '🍳',
        'image': 'kitchen.png',
      },
      {
        'word_en': 'Washroom',
        'word_ur': 'واش روم',
        'emoji': '🚻',
        'image': 'washroom.png',
      },
      {
        'word_en': 'Room',
        'word_ur': 'کمرہ',
        'emoji': '🛏️',
        'image': 'room.png',
      },
      {
        'word_en': 'Spoon',
        'word_ur': 'چمچ',
        'emoji': '🥄',
        'image': 'spoon.png',
      },
      {
        'word_en': 'Plate',
        'word_ur': 'پلیٹ',
        'emoji': '🍽️',
        'image': 'plate.png',
      },
      {
        'word_en': 'Bowl',
        'word_ur': 'پیالہ',
        'emoji': '🥣',
        'image': 'bowl.png',
      },
      {'word_en': 'Cup', 'word_ur': 'کپ', 'emoji': '☕', 'image': 'cup.png'},
      {
        'word_en': 'Fork',
        'word_ur': 'کانٹا',
        'emoji': '🍴',
        'image': 'fork.png',
      },
      {
        'word_en': 'Knife',
        'word_ur': 'چھری',
        'emoji': '🔪',
        'image': 'knife.png',
      },
      {
        'word_en': 'Glass',
        'word_ur': 'گلاس',
        'emoji': '🥛',
        'image': 'glass.png',
      },
      {'word_en': 'Pan', 'word_ur': 'پین', 'emoji': '🍳', 'image': 'pan.png'},
      {
        'word_en': 'I want water',
        'word_ur': 'مجھے پانی چاہیے',
        'emoji': '💧',
        'image': 'water.png',
      },
      {
        'word_en': 'Give me food',
        'word_ur': 'مجھے کھانا دو',
        'emoji': '🍽️',
        'image': 'food.png',
      },
      {
        'word_en': 'I am hungry',
        'word_ur': 'مجھے بھوک لگی ہے',
        'emoji': '🍽️',
        'image': 'hungry.png',
      },
      {
        'word_en': 'I am thirsty',
        'word_ur': 'مجھے پیاس لگی ہے',
        'emoji': '🥤',
        'image': 'thirsty.png',
      },
      {
        'word_en': 'I want milk',
        'word_ur': 'مجھے دودھ چاہیے',
        'emoji': '🥛',
        'image': 'milk.png',
      },
      {
        'word_en': 'Please open the door',
        'word_ur': 'براہ کرم دروازہ کھولو',
        'emoji': '🚪',
        'image': 'door.png',
      },
      {
        'word_en': 'Turn on the light',
        'word_ur': 'روشنی جلا دو',
        'emoji': '💡',
        'image': 'turnon.png',
      },
      {
        'word_en': 'I want to play',
        'word_ur': 'میں کھیلنا چاہتا ہوں',
        'emoji': '⚽',
        'image': 'plays.png',
      },
      {
        'word_en': 'I am tired',
        'word_ur': 'میں تھک گیا ہوں',
        'emoji': '😴',
        'image': 'tired.png',
      },
      {
        'word_en': 'I feel happy',
        'word_ur': 'میں خوش ہوں',
        'emoji': '😊',
        'image': 'happy.png',
      },
      {
        'word_en': 'I feel sad',
        'word_ur': 'میں اداس ہوں',
        'emoji': '😢',
        'image': 'sad.png',
      },
      {
        'word_en': 'I want to sleep',
        'word_ur': 'میں سونا چاہتا ہوں',
        'emoji': '🛌',
        'image': 'sleepy.png',
      },
      {
        'word_en': 'Please give me my bag',
        'word_ur': 'براہ کرم میرا بیگ دو',
        'emoji': '🎒',
        'image': 'bag.png',
      },
      {
        'word_en': 'I want to go to school',
        'word_ur': 'میں سکول جانا چاہتا ہوں',
        'emoji': '🏫',
        'image': 'schoo.png',
      },
      {
        'word_en': 'Wash your hands',
        'word_ur': 'ہاتھ دھوؤ',
        'emoji': '🧼',
        'image': 'washhand.png',
      },
      {
        'word_en': 'Brush your teeth',
        'word_ur': 'دانت صاف کرو',
        'emoji': '🪥',
        'image': 'brush.png',
      },
      {
        'word_en': 'Take a bath',
        'word_ur': 'نہا لو',
        'emoji': '🛁',
        'image': 'takeb.png',
      },
      {
        'word_en': 'I need to go to toilet',
        'word_ur': 'مجھے بیت الخلا جانا ہے',
        'emoji': '🚻',
        'image': 'toilet.png',
      },
      {
        'word_en': 'Give me medicine',
        'word_ur': 'مجھے دوائی دو',
        'emoji': '💊',
        'image': 'medicine.png',
      },
      {
        'word_en': 'Please stop',
        'word_ur': 'براہ کرم رکو',
        'emoji': '✋',
        'image': 'stop.png',
      },
      {
        'word_en': 'I need more',
        'word_ur': 'مجھے اور چاہیے',
        'emoji': '➕',
        'image': 'more.png',
      },
      {
        'word_en': 'Let\'s clean up',
        'word_ur': 'آؤ صفائی کریں',
        'emoji': '🧹',
        'image': 'clean.png',
      },
      {
        'word_en': 'I need a spoon',
        'word_ur': 'مجھے چمچ چاہیے',
        'emoji': '🥄',
        'image': 'spoon.png',
      },
      {
        'word_en': 'Give me a plate',
        'word_ur': 'مجھے پلیٹ دو',
        'emoji': '🍽️',
        'image': 'plate.png',
      },
      {
        'word_en': 'I want a bowl',
        'word_ur': 'مجھے پیالہ چاہیے',
        'emoji': '🥣',
        'image': 'bowl.png',
      },
      {
        'word_en': 'Where is the kitchen?',
        'word_ur': 'کچن کہاں ہے؟',
        'emoji': '🍳',
        'image': 'kitchen.png',
      },
      {
        'word_en': 'I need to go to washroom',
        'word_ur': 'مجھے واش روم جانا ہے',
        'emoji': '🚻',
        'image': 'washroom.png',
      },
      {
        'word_en': 'My room is clean',
        'word_ur': 'میرا کمرہ صاف ہے',
        'emoji': '🛏️',
        'image': 'room.png',
      },
    ],
    'Colors': [
      {'word_en': 'Red', 'word_ur': 'لال', 'emoji': '🔴', 'image': 'red.png'},
      {
        'word_en': 'Blue',
        'word_ur': 'نیلا',
        'emoji': '🔵',
        'image': 'blue.png',
      },
      {
        'word_en': 'Green',
        'word_ur': 'سبز',
        'emoji': '🟢',
        'image': 'green.png',
      },
      {
        'word_en': 'Yellow',
        'word_ur': 'پیلا',
        'emoji': '🟡',
        'image': 'yellow.png',
      },
      {
        'word_en': 'White',
        'word_ur': 'سفید',
        'emoji': '⬜',
        'image': 'white.png',
      },
      {
        'word_en': 'Black',
        'word_ur': 'کالا',
        'emoji': '⬛',
        'image': 'black.png',
      },
      {
        'word_en': 'Orange',
        'word_ur': 'نارنجی',
        'emoji': '🟠',
        'image': 'orange.png',
      },
      {
        'word_en': 'Pink',
        'word_ur': 'گلابی',
        'emoji': '🩷',
        'image': 'pink.png',
      },
      {
        'word_en': 'Purple',
        'word_ur': 'جامنی',
        'emoji': '🟣',
        'image': 'purple.png',
      },
      {
        'word_en': 'Brown',
        'word_ur': 'بھورا',
        'emoji': '🟤',
        'image': 'brown.png',
      },
      {
        'word_en': 'The sky is blue',
        'word_ur': 'آسمان نیلا ہے',
        'emoji': '🔵',
        'image': 'skyblue.png',
      },
      {
        'word_en': 'Grass is green',
        'word_ur': 'گھاس سبز ہے',
        'emoji': '🟢',
        'image': 'greengrass.png',
      },
      {
        'word_en': 'Sun is yellow',
        'word_ur': 'سورج پیلا ہے',
        'emoji': '🟡',
        'image': 'sun.png',
      },
      {
        'word_en': 'Rose is red',
        'word_ur': 'گلاب لال ہے',
        'emoji': '🔴',
        'image': 'redrose.png',
      },
    ],
    'Body Parts': [
      {
        'word_en': 'Eyes',
        'word_ur': 'آنکھ',
        'emoji': '👁️',
        'image': 'eyes.png',
      },
      {'word_en': 'Nose', 'word_ur': 'ناک', 'emoji': '👃', 'image': 'nose.png'},
      {
        'word_en': 'Hand',
        'word_ur': 'ہاتھ',
        'emoji': '🤚',
        'image': 'hand.png',
      },
      {
        'word_en': 'Mouth',
        'word_ur': 'منہ',
        'emoji': '👄',
        'image': 'mouth.png',
      },
      {'word_en': 'Ear', 'word_ur': 'کان', 'emoji': '👂', 'image': 'ear.png'},
      {
        'word_en': 'Foot',
        'word_ur': 'پاؤں',
        'emoji': '🦶',
        'image': 'foot.png',
      },
      {
        'word_en': 'Face',
        'word_ur': 'چہرہ',
        'emoji': '😀',
        'image': 'face.png',
      },
      {
        'word_en': 'Teeth',
        'word_ur': 'دانت',
        'emoji': '🦷',
        'image': 'teeth.png',
      },
      {'word_en': 'Hair', 'word_ur': 'بال', 'emoji': '💇', 'image': 'hair.png'},
      {
        'word_en': 'Tongue',
        'word_ur': 'زبان',
        'emoji': '👅',
        'image': 'tongue.png',
      },
      {
        'word_en': 'Finger',
        'word_ur': 'انگلی',
        'emoji': '☝️',
        'image': 'finger.png',
      },
      {
        'word_en': 'Knee',
        'word_ur': 'گھٹنا',
        'emoji': '🦵',
        'image': 'knee.png',
      },
      {
        'word_en': 'Close your eyes',
        'word_ur': 'اپنی آنکھیں بند کرو',
        'emoji': '👁️',
        'image': 'eyes.png',
      },
      {
        'word_en': 'Touch your nose',
        'word_ur': 'اپنی ناک چھوئو',
        'emoji': '👃',
        'image': 'nose.png',
      },
      {
        'word_en': 'Wash your hands',
        'word_ur': 'اپنے ہاتھ دھوؤ',
        'emoji': '🤚',
        'image': 'hand.png',
      },
      {
        'word_en': 'Open your mouth',
        'word_ur': 'اپنا منہ کھولو',
        'emoji': '👄',
        'image': 'mouth.png',
      },
    ],
    'Home & Family': [
      {
        'word_en': 'Mother',
        'word_ur': 'ماں',
        'emoji': '👩',
        'image': 'mother.png',
      },
      {
        'word_en': 'Father',
        'word_ur': 'ابو',
        'emoji': '👨',
        'image': 'father.png',
      },
      {
        'word_en': 'Brother',
        'word_ur': 'بھائی',
        'emoji': '👦',
        'image': 'brother.png',
      },
      {
        'word_en': 'Sister',
        'word_ur': 'بہن',
        'emoji': '👧',
        'image': 'sister.png',
      },
      {
        'word_en': 'Grandpa',
        'word_ur': 'دادا',
        'emoji': '👴',
        'image': 'grandfather.png',
      },
      {
        'word_en': 'Grandma',
        'word_ur': 'دادی',
        'emoji': '👵',
        'image': 'grandma.png',
      },
      {'word_en': 'Baby', 'word_ur': 'بچہ', 'emoji': '🍼', 'image': 'baby.png'},
      {
        'word_en': 'Family',
        'word_ur': 'خاندان',
        'emoji': '👪',
        'image': 'familys.png',
      },
      {
        'word_en': 'Home',
        'word_ur': 'گھر',
        'emoji': '🏠',
        'image': 'house.png',
      },
      {
        'word_en': 'I love my mother',
        'word_ur': 'میں اپنی ماں سے پیار کرتا ہوں',
        'emoji': '👩',
        'image': 'lovemother.png',
      },
      {
        'word_en': 'My father is my hero',
        'word_ur': 'میرے ابو میرے ہیرو ہیں',
        'emoji': '👨',
        'image': 'father.png',
      },
      {
        'word_en': 'I play with my brother',
        'word_ur': 'میں اپنے بھائی کے ساتھ کھیلتا ہوں',
        'emoji': '👦',
        'image': 'brother.png',
      },
      {
        'word_en': 'My sister is my best friend',
        'word_ur': 'میری بہن میری بہترین دوست ہے',
        'emoji': '👧',
        'image': 'sister.png',
      },
      {
        'word_en': 'I miss my grandpa',
        'word_ur': 'مجھے اپنے دادا کی یاد آتی ہے',
        'emoji': '👴',
        'image': 'grandfather.png',
      },
      {
        'word_en': 'Grandma makes yummy food',
        'word_ur': 'دادی مزیدار کھانا بناتی ہیں',
        'emoji': '👵',
        'image': 'cooking.png',
      },
      {
        'word_en': 'I want to go home',
        'word_ur': 'مجھے گھر جانا ہے',
        'emoji': '🏠',
        'image': 'house.png',
      },
      {
        'word_en': 'Where is my family?',
        'word_ur': 'میرا خاندان کہاں ہے؟',
        'emoji': '👪',
        'image': 'familys.png',
      },
      {
        'word_en': 'I love my home',
        'word_ur': 'مجھے اپنا گھر پسند ہے',
        'emoji': '🏠',
        'image': 'home.png',
      },
      {
        'word_en': 'My brother helps me',
        'word_ur': 'میرا بھائی میری مدد کرتا ہے',
        'emoji': '👦',
        'image': 'brotherhelp.png',
      },
      {
        'word_en': 'I sit with my sister',
        'word_ur': 'میں اپنی بہن کے ساتھ بیٹھتا ہوں',
        'emoji': '👧',
        'image': 'sitsister.png',
      },
      {
        'word_en': 'Father is working',
        'word_ur': 'ابو کام کر رہے ہیں',
        'emoji': '👨',
        'image': 'fatherwork.png',
      },
      {
        'word_en': 'Mother is cooking',
        'word_ur': 'ماں کھانا بنا رہی ہیں',
        'emoji': '👩',
        'image': 'cooking.png',
      },
      {
        'word_en': 'Baby is sleeping',
        'word_ur': 'بچہ سو رہا ہے',
        'emoji': '🍼',
        'image': 'babysleep.png',
      },
      {
        'word_en': 'Family dinner together',
        'word_ur': 'خاندان کے ساتھ رات کا کھانا',
        'emoji': '👪',
        'image': 'dinner.png',
      },
    ],
    'School': [
      {
        'word_en': 'Teacher',
        'word_ur': 'استاد',
        'emoji': '👩‍🏫',
        'image': 'teacher.png',
      },
      {
        'word_en': 'Student',
        'word_ur': 'طالب علم',
        'emoji': '🧑‍🎓',
        'image': 'student.png',
      },
      {
        'word_en': 'Classroom',
        'word_ur': 'کلاس روم',
        'emoji': '📚',
        'image': 'classroom.png',
      },
      {'word_en': 'Desk', 'word_ur': 'میز', 'emoji': '🪑', 'image': 'desk.png'},
      {
        'word_en': 'Chair',
        'word_ur': 'کرسی',
        'emoji': '🪑',
        'image': 'chair.png',
      },
      {
        'word_en': 'Notebook',
        'word_ur': 'کاپی',
        'emoji': '📓',
        'image': 'notebook.png',
      },
      {
        'word_en': 'Laptop',
        'word_ur': 'لیپ ٹاپ',
        'emoji': '💻',
        'image': 'laptop.png',
      },
      {
        'word_en': 'Mobile',
        'word_ur': 'موبائل',
        'emoji': '📱',
        'image': 'mobile.png',
      },
      {
        'word_en': 'Pencil',
        'word_ur': 'پنسل',
        'emoji': '✏️',
        'image': 'pencil.png',
      },
      {
        'word_en': 'Eraser',
        'word_ur': 'ربڑ',
        'emoji': '🧽',
        'image': 'eraser.png',
      },
      {
        'word_en': 'Ruler',
        'word_ur': 'پیمانہ',
        'emoji': '📏',
        'image': 'ruler.png',
      },
      {
        'word_en': 'School',
        'word_ur': 'اسکول',
        'emoji': '🏫',
        'image': 'school.png',
      },
      {
        'word_en': 'I go to school daily',
        'word_ur': 'میں روز اسکول جاتا ہوں',
        'emoji': '🏫',
        'image': 'goto.png',
      },
      {
        'word_en': 'My teacher is nice',
        'word_ur': 'میری استاد اچھی ہیں',
        'emoji': '👩‍🏫',
        'image': 'teacher.png',
      },
      {
        'word_en': 'I like my classroom',
        'word_ur': 'مجھے اپنی کلاس پسند ہے',
        'emoji': '📚',
        'image': 'class.png',
      },
      {
        'word_en': 'Sit on the chair',
        'word_ur': 'کرسی پر بیٹھو',
        'emoji': '🪑',
        'image': 'sit.png',
      },
      {
        'word_en': 'Keep books on desk',
        'word_ur': 'کتابیں میز پر رکھو',
        'emoji': '📖',
        'image': 'bookon.png',
      },
      {
        'word_en': 'Write in notebook',
        'word_ur': 'کاپی میں لکھو',
        'emoji': '📓',
        'image': 'write.png',
      },
      {
        'word_en': 'May I come in?',
        'word_ur': 'کیا میں اندر آ سکتا ہوں؟',
        'emoji': '🚪',
        'image': 'comein.png',
      },
      {
        'word_en': 'I forgot my pencil',
        'word_ur': 'میری پینسل بھول گیا',
        'emoji': '✏️',
        'image': 'pencil.png',
      },
      {
        'word_en': 'Can I borrow an eraser?',
        'word_ur': 'کیا میں ربڑ لے سکتا ہوں؟',
        'emoji': '🧽',
        'image': 'eraser.png',
      },
      {
        'word_en': 'What is the answer?',
        'word_ur': 'جواب کیا ہے؟',
        'emoji': '❓',
        'image': 'what.png',
      },
      {
        'word_en': 'I don\'t understand',
        'word_ur': 'مجھے سمجھ نہیں آیا',
        'emoji': '🤔',
        'image': 'dont.png',
      },
      {
        'word_en': 'Please repeat',
        'word_ur': 'براہ کرم دہرائیں',
        'emoji': '🔁',
        'image': 'dont.png',
      },
      {
        'word_en': 'I am ready for school',
        'word_ur': 'میں اسکول کے لیے تیار ہوں',
        'emoji': '🎒',
        'image': 'comein.png',
      },
      {
        'word_en': 'School is fun',
        'word_ur': 'اسکول مزے دار ہے',
        'emoji': '🏫',
        'image': 'school.png',
      },
      {
        'word_en': 'I made a new friend',
        'word_ur': 'میرا نیا دوست بنا',
        'emoji': '👫',
        'image': 'newf.png',
      },
    ],
    'Hygiene': [
      {
        'word_en': 'Wash hands',
        'word_ur': 'ہاتھ دھونا',
        'emoji': '🧼',
        'image': 'washhand.png',
      },
      {
        'word_en': 'Brush teeth',
        'word_ur': 'دانت صاف کرنا',
        'emoji': '🪥',
        'image': 'brush.png',
      },
      {
        'word_en': 'Take bath',
        'word_ur': 'نہانا',
        'emoji': '🛁',
        'image': 'takeb.png',
      },
      {
        'word_en': 'Comb hair',
        'word_ur': 'بال کنگھی کرنا',
        'emoji': '💇',
        'image': 'combhair.png',
      },
      {
        'word_en': 'Cut nails',
        'word_ur': 'ناخن کاٹنا',
        'emoji': '✂️',
        'image': 'nailcut.png',
      },
      {
        'word_en': 'Soap',
        'word_ur': 'صابن',
        'emoji': '🧼',
        'image': 'soap.png',
      },
      {
        'word_en': 'Tissue',
        'word_ur': 'ٹشو',
        'emoji': '🧻',
        'image': 'tissue.png',
      },
      {
        'word_en': 'Wash your hands before eating',
        'word_ur': 'کھانے سے پہلے ہاتھ دھوؤ',
        'emoji': '🧼',
        'image': 'washhand.png',
      },
      {
        'word_en': 'Brush your teeth twice a day',
        'word_ur': 'دن میں دو بار دانت صاف کرو',
        'emoji': '🪥',
        'image': 'brush.png',
      },
      {
        'word_en': 'Take a bath every day',
        'word_ur': 'روز نہاؤ',
        'emoji': '🛁',
        'image': 'takeb.png',
      },
      {
        'word_en': 'Comb your hair nicely',
        'word_ur': 'اپنے بال اچھے سے کنگھی کرو',
        'emoji': '💇',
        'image': 'combhair.png',
      },
      {
        'word_en': 'Cut your nails regularly',
        'word_ur': 'باقاعدگی سے ناخن کاٹو',
        'emoji': '✂️',
        'image': 'nailcut.png',
      },
      {
        'word_en': 'Use soap to wash hands',
        'word_ur': 'ہاتھ دھونے کے لیے صابن استعمال کرو',
        'emoji': '🧼',
        'image': 'soap.png',
      },
      {
        'word_en': 'Wipe with tissue',
        'word_ur': 'ٹشو سے صاف کرو',
        'emoji': '🧻',
        'image': 'tissue.png',
      },
      {
        'word_en': 'Cover your mouth when you cough',
        'word_ur': 'کھانستے وقت منہ ڈھانکو',
        'emoji': '😷',
        'image': 'cover.png',
      },
      {
        'word_en': 'Use a handkerchief',
        'word_ur': 'رومال استعمال کرو',
        'emoji': '👔',
        'image': 'handkr.png',
      },
      {
        'word_en': 'I need to wash my face',
        'word_ur': 'مجھے اپنا چہرہ دھونا ہے',
        'emoji': '🚿',
        'image': 'washf.png',
      },
      {
        'word_en': 'My hands are dirty',
        'word_ur': 'میرے ہاتھ گندے ہیں',
        'emoji': '🖐️',
        'image': 'dityh.png',
      },
      {
        'word_en': 'I feel clean',
        'word_ur': 'میں صاف محسوس کرتا ہوں',
        'emoji': '✨',
        'image': 'feelc.png',
      },
    ],
    'Play': [
      {
        'word_en': 'Play',
        'word_ur': 'کھیلنا',
        'emoji': '⚽',
        'image': 'plays.png',
      },
      {'word_en': 'Run', 'word_ur': 'دوڑنا', 'emoji': '🏃', 'image': 'run.png'},
      {
        'word_en': 'Jump',
        'word_ur': 'کودنا',
        'emoji': '🤸',
        'image': 'jump.png',
      },
      {
        'word_en': 'Dance',
        'word_ur': 'ناچنا',
        'emoji': '💃',
        'image': 'dance.png',
      },
      {
        'word_en': 'Sing',
        'word_ur': 'گانا',
        'emoji': '🎤',
        'image': 'sing.png',
      },
      {
        'word_en': 'Draw',
        'word_ur': 'بنانا',
        'emoji': '🎨',
        'image': 'draw.png',
      },
      {
        'word_en': 'Toy',
        'word_ur': 'کھلونا',
        'emoji': '🧸',
        'image': 'toy.png',
      },
      {'word_en': 'Ball', 'word_ur': 'گیند', 'emoji': '⚽', 'image': 'ball.png'},
      {
        'word_en': 'Game',
        'word_ur': 'کھیل',
        'emoji': '🎮',
        'image': 'game.png',
      },
      {
        'word_en': 'Share',
        'word_ur': 'بانٹنا',
        'emoji': '🤝',
        'image': 'share.png',
      },
      {
        'word_en': 'Wait',
        'word_ur': 'انتظار',
        'emoji': '⏳',
        'image': 'wait.png',
      },
      {
        'word_en': 'Friend',
        'word_ur': 'دوست',
        'emoji': '👫',
        'image': 'newf.png',
      },
      {
        'word_en': 'Together',
        'word_ur': 'ساتھ',
        'emoji': '👥',
        'image': 'together.png',
      },
      {
        'word_en': 'Can I play?',
        'word_ur': 'کیا میں کھیل سکتا ہوں؟',
        'emoji': '⚽',
        'image': 'plays.png',
      },
      {
        'word_en': 'Can I play with you?',
        'word_ur': 'کیا میں آپ کے ساتھ کھیل سکتا ہوں؟',
        'emoji': '🎮',
        'image': 'myturn.png',
      },
      {
        'word_en': 'Let\'s play together',
        'word_ur': 'آؤ ساتھ کھیلیں',
        'emoji': '👥',
        'image': 'together.png',
      },
      {
        'word_en': 'It\'s my turn',
        'word_ur': 'میری باری ہے',
        'emoji': '🔄',
        'image': 'myturn.png',
      },
      {
        'word_en': 'It\'s your turn',
        'word_ur': 'تمہاری باری ہے',
        'emoji': '🔄',
        'image': 'yourturn.png',
      },
      {
        'word_en': 'Let\'s share the toys',
        'word_ur': 'آؤ کھلونے بانٹیں',
        'emoji': '🧸',
        'image': 'share.png',
      },
      {
        'word_en': 'Can I have the ball?',
        'word_ur': 'کیا مجھے گیند مل سکتی ہے؟',
        'emoji': '⚽',
        'image': 'ball.png',
      },
      {
        'word_en': 'Here you go',
        'word_ur': 'یہ لو',
        'emoji': '👐',
        'image': 'share.png',
      },
      {
        'word_en': 'Thank you for playing',
        'word_ur': 'کھیلنے کا شکریہ',
        'emoji': '🙏',
        'image': 'thanksfor.png',
      },
      {
        'word_en': 'That was fun!',
        'word_ur': 'یہ مزہ آیا!',
        'emoji': '😊',
        'image': 'fun.png',
      },
      {
        'word_en': 'Let\'s play again',
        'word_ur': 'پھر سے کھیلیں',
        'emoji': '🔁',
        'image': 'playagain.png',
      },
      {
        'word_en': 'I like this game',
        'word_ur': 'مجھے یہ کھیل پسند ہے',
        'emoji': '🎮',
        'image': 'likegame.png',
      },
      {
        'word_en': 'Please wait for me',
        'word_ur': 'براہ کرم میرا انتظار کرو',
        'emoji': '⏳',
        'image': 'wait.png',
      },
      {
        'word_en': 'I\'m finished',
        'word_ur': 'میں نے ختم کر لیا',
        'emoji': '✅',
        'image': 'finish.png',
      },
      {
        'word_en': 'You win!',
        'word_ur': 'تم جیت گئے!',
        'emoji': '🏆',
        'image': 'youwin.png',
      },
      {
        'word_en': 'Good job!',
        'word_ur': 'بہت اچھے!',
        'emoji': '👏',
        'image': 'goodjob.png',
      },
      {
        'word_en': 'I need a break',
        'word_ur': 'مجھے آرام چاہیے',
        'emoji': '😌',
        'image': 'break.png',
      },
    ],
    'Requests': [
      {
        'word_en': 'Please',
        'word_ur': 'براہ کرم',
        'emoji': '🙏',
        'image': 'plz.png',
      },
      {
        'word_en': 'Thank you',
        'word_ur': 'شکریہ',
        'emoji': '🙏',
        'image': 'ty.png',
      },
      {
        'word_en': 'Sorry',
        'word_ur': 'معاف کریں',
        'emoji': '😔',
        'image': 'sorry.png',
      },
      {
        'word_en': 'Excuse me',
        'word_ur': 'معاف کیجیے',
        'emoji': '🙋',
        'image': 'excuse.png',
      },
      {
        'word_en': 'Help',
        'word_ur': 'مدد',
        'emoji': '🆘',
        'image': 'nhelp.png',
      },
      {
        'word_en': 'Can I?',
        'word_ur': 'کیا میں؟',
        'emoji': '❓',
        'image': 'can_i.png',
      },
      {
        'word_en': 'Please help me',
        'word_ur': 'براہ کرم میری مدد کرو',
        'emoji': '🙏',
        'image': 'nhelp.png',
      },
      {
        'word_en': 'Can I come in?',
        'word_ur': 'کیا میں اندر آ سکتا ہوں؟',
        'emoji': '🚪',
        'image': 'come.png',
      },
      {
        'word_en': 'Can I go out?',
        'word_ur': 'کیا میں باہر جا سکتا ہوں؟',
        'emoji': '🌳',
        'image': 'go out.png',
      },
      {
        'word_en': 'Sorry, my mistake',
        'word_ur': 'معاف کرو، میری غلطی تھی',
        'emoji': '😔',
        'image': 'sorry.png',
      },
      {
        'word_en': 'Thank you very much',
        'word_ur': 'بہت بہت شکریہ',
        'emoji': '🙏',
        'image': 'thank_you.png',
      },
      {
        'word_en': 'Please say again',
        'word_ur': 'براہ کرم دوبارہ کہیں',
        'emoji': '🔁',
        'image': 'sayagain.png',
      },
      {
        'word_en': 'Can you show me?',
        'word_ur': 'کیا آپ مجھے دکھا سکتے ہیں؟',
        'emoji': '👆',
        'image': 'showme.png',
      },
      {
        'word_en': 'I need help',
        'word_ur': 'مجھے مدد چاہیے',
        'emoji': '🆘',
        'image': 'nhelp.png',
      },
      {
        'word_en': 'Please wait',
        'word_ur': 'براہ کرم انتظار کرو',
        'emoji': '⏳',
        'image': 'pleasew.png',
      },
      {
        'word_en': 'Excuse me, please',
        'word_ur': 'معاف کیجیے',
        'emoji': '🙋',
        'image': 'excuse.png',
      },
    ],
  };

  int currentIndex = 0;
  int earnedStars = 0;
  String _status = '';
  int _score = 0;
  bool _correct = false;
  bool _showResult = false;
  bool _recording = false;
  bool _loading = false;

  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();
  String? _recordingPath;

  bool get isEnglish => widget.language == 'en' || widget.language == 'english';

  List<Map<String, dynamic>> get words {
    String name = widget.category['title_en'] ?? 'Animals';
    return allWords[name] ?? allWords['Animals']!;
  }

  Map<String, dynamic> get currentWord => words[currentIndex];

  String get displayWord => isEnglish
      ? currentWord['word_en'] as String
      : currentWord['word_ur'] as String;

  Future<void> _playSound(bool correct) async {
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(
        AssetSource(correct ? 'audio/correct.mp3' : 'audio/wrong.mp3'),
      );
    } catch (e) {
      debugPrint('Sound error: $e');
    }
  }

  Future<void> playWord() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _showResult = false;
      _status = isEnglish ? 'Speaking...' : 'سن رہا ہے...';
    });
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/speak'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': displayWord, 'language': widget.language}),
      );
      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/word_audio.mp3');
        await file.writeAsBytes(response.bodyBytes);
        await _player.stop();
        await _player.play(DeviceFileSource(file.path));
        if (mounted) {
          setState(() {
            _status = isEnglish ? 'Now speak!' : 'اب بولو!';
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _status = isEnglish ? 'Error' : 'خطا');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> startRecording() async {
    final dir = await getTemporaryDirectory();
    _recordingPath = '${dir.path}/child_rec.wav';
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (mounted) {
        setState(() {
          _status = isEnglish ? 'Mic permission!' : 'مائیک اجازت نہیں!';
        });
      }
      return;
    }
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.wav),
      path: _recordingPath!,
    );
    if (mounted) {
      setState(() {
        _recording = true;
        _showResult = false;
        _status = isEnglish ? 'Listening...' : 'سن رہا ہے...';
      });
    }
  }

  Future<void> stopAndCheck() async {
    await _recorder.stop();
    if (mounted) {
      setState(() {
        _recording = false;
        _loading = true;
        _status = isEnglish ? 'Checking...' : 'جانچ ہو رہی ہے...';
      });
    }
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/check'),
      );
      request.files.add(
        await http.MultipartFile.fromPath('audio', _recordingPath!),
      );
      request.fields['expected'] = displayWord;
      request.fields['language'] = widget.language;
      request.fields['module_name'] = widget.category['title_en'] ?? 'General';
      request.fields['child_name'] = 'Child';

      final response = await request.send();
      final body = await response.stream.bytesToString();
      final data = jsonDecode(body);

      final bool correct = data['correct'] ?? false;
      final int score = data['score'] ?? 0;

      await _playSound(correct);

      if (mounted) {
        setState(() {
          _score = score;
          _correct = correct;
          _showResult = true;
          _loading = false;
          if (correct) earnedStars++;
        });
      }

      if (correct) {
        try {
          final uid = FirebaseAuth.instance.currentUser?.uid;
          if (uid != null) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('categoryProgress')
                .doc('comm')
                .set({
                  'skills': {
                    widget.category['title_en'] ?? 'General': {
                      'done': earnedStars,
                      'total': words.length,
                      'lastUpdated': FieldValue.serverTimestamp(),
                    },
                  },
                }, SetOptions(merge: true));
            print('✅ Progress saved to Firestore');
          } else {
            print('⚠️ User not logged in');
          }
        } catch (e) {
          debugPrint('Firestore save error: $e');
        }

        await Future.delayed(const Duration(seconds: 2));
        if (mounted) nextWord();
      } else {
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) playWord();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Error: $e';
          _loading = false;
        });
      }
    }
  }

  void nextWord() {
    if (currentIndex < words.length - 1) {
      setState(() {
        currentIndex++;
        _showResult = false;
        _status = '';
        _score = 0;
        _correct = false;
      });
    }
  }

  void previousWord() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        _showResult = false;
        _status = '';
        _score = 0;
        _correct = false;
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _sfxPlayer.dispose();
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ========== CATEGORY WISE BACKGROUND IMAGES ==========
    final Map<String, String> categoryBgImages = {
      'Animals': 'animals_bg.png',
      'Emotions': 'emotions_bg.png',
      'Daily Needs': 'daily_needs_bg.png',
      'Colors': 'colors_bg.png',
      'Body Parts': 'body_parts_bg.png',
      'Home & Family': 'home_family_bg.png',
      'School': 'school_bg.png',
      'Hygiene': 'hygiene_bg.png',
      'Play': 'play_bg.png',
      'Requests': 'requests_bg.png',
    };

    // Get current category name
    final String categoryName =
        widget.category['title_en'] as String? ?? 'Animals';

    // Get background image for this category (or default fallback)
    final String bgImage = categoryBgImages[categoryName] ?? 'practice_bg.png';

    final Color bgColor =
        widget.category['color'] as Color? ??
        const Color.fromARGB(255, 192, 83, 211);

    final size = MediaQuery.of(context).size;
    final double cardSize = size.width * 0.18;
    final double btnSize = size.width * 0.08;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/categories/$bgImage'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 11,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Padding(
                              padding: const EdgeInsets.only(left: 2),
                              child: Icon(
                                i < earnedStars
                                    ? Icons.star
                                    : Icons.star_border,
                                color: i < earnedStars
                                    ? Colors.amber
                                    : Colors.white.withOpacity(0.4),
                                size: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Container(
                      width: cardSize,
                      height: cardSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child:
                            (currentWord['image'] != null &&
                                currentWord['image'].toString().isNotEmpty)
                            ? Image.asset(
                                'assets/images/categories/${currentWord['image']}',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Text(
                                      currentWord['emoji'] as String,
                                      style: TextStyle(
                                        fontSize: cardSize * 0.4,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : Center(
                                child: Text(
                                  currentWord['emoji'] as String,
                                  style: TextStyle(fontSize: cardSize * 0.4),
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _navBtn(
                          Icons.chevron_left,
                          currentIndex > 0 ? previousWord : null,
                          currentIndex > 0,
                        ),
                        Flexible(
                          child: Text(
                            displayWord,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cherryBombOne(
                              fontSize: isEnglish ? 13.sp : 11.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        _navBtn(
                          Icons.chevron_right,
                          currentIndex < words.length - 1 ? nextWord : null,
                          currentIndex < words.length - 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    _status,
                    style: GoogleFonts.lexend(
                      fontSize: 8.sp,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (_showResult)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 16.w),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _correct ? '🌟' : '😅',
                            style: const TextStyle(fontSize: 8),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _correct
                                ? (isEnglish ? 'Good!' : 'شاباش!')
                                : (isEnglish ? 'Try!' : 'پھر کرو!'),
                            style: GoogleFonts.cherryBombOne(
                              fontSize: 7.sp,
                              fontWeight: FontWeight.w700,
                              color: _correct ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: btnSize,
                        height: btnSize,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(btnSize * 0.25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          onTap: _loading ? null : playWord,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.volume_up_rounded,
                                size: btnSize * 0.42,
                                color: bgColor,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isEnglish ? 'Listen' : 'سنو',
                                style: GoogleFonts.lexend(
                                  fontSize: btnSize * 0.13,
                                  fontWeight: FontWeight.w600,
                                  color: bgColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: size.width * 0.06),
                      Container(
                        width: btnSize,
                        height: btnSize,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(btnSize * 0.25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          onTap: _loading
                              ? null
                              : (_recording ? stopAndCheck : startRecording),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _recording
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                                size: btnSize * 0.42,
                                color: _recording ? Colors.redAccent : bgColor,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _recording
                                    ? (isEnglish ? 'Stop' : 'روکو')
                                    : (isEnglish ? 'Speak' : 'بولو'),
                                style: GoogleFonts.lexend(
                                  fontSize: btnSize * 0.13,
                                  fontWeight: FontWeight.w600,
                                  color: _recording
                                      ? Colors.redAccent
                                      : bgColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback? onTap, bool active) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(active ? 0.2 : 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.white.withOpacity(active ? 1.0 : 0.4),
          size: 16,
        ),
      ),
    );
  }
}
