import 'question.dart';

const List<Question> dummyQuestions = [
  Question(
    text: 'What is the capital of Australia?',
    options: ['Sydney', 'Canberra', 'Melbourne', 'Perth'],
    correctIndex: 1,
    category: 'Geography',
    difficulty: 'easy',
  ),
  Question(
    text: 'Which gas do plants absorb from the air for photosynthesis?',
    options: ['Oxygen', 'Nitrogen', 'Carbon dioxide', 'Hydrogen'],
    correctIndex: 2,
    category: 'Science & Nature',
    difficulty: 'easy',
  ),
  Question(
    text: 'In which year did World War II end?',
    options: ['1943', '1944', '1946', '1945'],
    correctIndex: 3,
    category: 'History',
    difficulty: 'medium',
  ),
  Question(
    text: 'What does "CPU" stand for?',
    options: [
      'Central Processing Unit',
      'Computer Personal Unit',
      'Central Program Utility',
      'Core Processing Unit',
    ],
    correctIndex: 0,
    category: 'Science: Computers',
    difficulty: 'easy',
  ),
  Question(
    text: 'How many players does a football (soccer) team have on the field?',
    options: ['9', '10', '11', '12'],
    correctIndex: 2,
    category: 'Sports',
    difficulty: 'easy',
  ),
  Question(
    text: 'Who directed the movie "Jurassic Park" (1993)?',
    options: ['James Cameron', 'Steven Spielberg', 'George Lucas', 'Ridley Scott'],
    correctIndex: 1,
    category: 'Entertainment: Film',
    difficulty: 'medium',
  ),
  Question(
    text: 'Which band released the album "Abbey Road"?',
    options: ['The Rolling Stones', 'Queen', 'The Beatles', 'Pink Floyd'],
    correctIndex: 2,
    category: 'Entertainment: Music',
    difficulty: 'medium',
  ),
  Question(
    text: 'How many days are there in a leap year?',
    options: ['365', '364', '367', '366'],
    correctIndex: 3,
    category: 'General Knowledge',
    difficulty: 'easy',
  ),
  Question(
    text: 'What is the chemical symbol for tungsten?',
    options: ['W', 'Tu', 'Tg', 'Wo'],
    correctIndex: 0,
    category: 'Science & Nature',
    difficulty: 'hard',
  ),
  Question(
    text: 'Which is the longest river in Africa?',
    options: ['Nile', 'Congo', 'Niger', 'Zambezi'],
    correctIndex: 0,
    category: 'Geography',
    difficulty: 'medium',
  ),
];
