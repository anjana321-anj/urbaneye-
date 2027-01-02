import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/sla_config.dart';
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

  group('US-72 SLA deadlines', () {
    ReportModel make(String status, Duration due) => ReportModel.fromMap({
          'id': 'r',
          'category': Categories.road,
          'subCategory': 'Pothole',
          'status': status,
        })
          ..dueAt = DateTime.now().add(due);

    test('sub-category limit wins over the category', () {
      final sla = SlaConfig.defaults();
      expect(sla.hoursFor(Categories.water, 'Open manhole'), 24);
      expect(sla.hoursFor(Categories.water, 'Pipe leak'), 72);
    });
    test('only an open report past its deadline is overdue', () {
      expect(make('assigned', const Duration(hours: -1)).isOverdue, isTrue);
      expect(make('assigned', const Duration(hours: 1)).isOverdue, isFalse);
      expect(make('resolved', const Duration(days: -3)).isOverdue, isFalse);
    });
  });
}
