import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/services/profanity_filter.dart';

void main() {
  group('US-04 abusive words are filtered', () {
    test('English and Nepali words become stars', () {
      expect(ProfanityFilter.clean('this is shit work'), 'this is **** work');
      expect(ProfanityFilter.hasAbuse('Muji, fix the road'), isTrue);
      expect(ProfanityFilter.clean('हरामी काम'), '***** काम');
    });
    test('normal words are not touched', () {
      expect(ProfanityFilter.hasAbuse('Shitake mushrooms near Dickens road'), isFalse);
      expect(ProfanityFilter.clean('Big pothole near school'), 'Big pothole near school');
    });
  });
}
