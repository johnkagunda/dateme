class BotService {
  final List<Map<String, dynamic>> questions = [
    {
      'key': 'gender',
      'question': 'What is your gender?',
      'options': ['Male', 'Female'],
    },
    {
      'key': 'age',
      'question': 'What is your age group?',
      'options': ['18-24', '25-30', '31-40', '40+'],
    },
    {
      'key': 'interest',
      'question': 'What are your interests?',
      'options': ['Music', 'Tech', 'Sports', 'Cooking', 'Travel'],
    },
    {
      'key': 'lookingFor',
      'question': 'What gender are you looking for?',
      'options': ['Male', 'Female'],
    },
    {
      'key': 'preferredAge',
      'question': 'Preferred age group of your match?',
      'options': ['18-24', '25-30', '31-40', '40+'],
    },
  ];
}
