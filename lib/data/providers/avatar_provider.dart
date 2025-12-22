import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

class AnimalAvatarService {
  static final Random _random = Random();

  static final List<String> _animals = [
    'dog', 'cat', 'panda', 'red_panda', 'fox',
    'koala', 'bird', 'raccoon', 'kangaroo'
  ];

  static Future<String> getRandomAnimalImage() async {
    final animal = _animals[_random.nextInt(_animals.length)];

    try {
      final response = await http.get(
        Uri.parse('https://some-random-api.com/animal/$animal'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['image'] as String;
      }
    } catch (e) {
      print('Error fetching $animal image: $e');
    }
    return _getFallbackImage();
  }

  static String _getFallbackImage() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = _random.nextInt(10000);
    return 'https://picsum.photos/seed/$timestamp$random/200/200';
  }

  static Future<List<String>> preloadMultipleImages(int count) async {
    final List<Future<String>> futures = [];

    for (int i = 0; i < count; i++) {
      futures.add(getRandomAnimalImage());
    }

    try {
      return await Future.wait(futures);
    } catch (e) {
      print('Error preloading images: $e');
      return List.generate(
        count,
            (index) => _getFallbackImage(),
      );
    }
  }
}