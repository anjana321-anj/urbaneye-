import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/model/report_model.dart';

void main() {
  group('Upvote Logic Tests', () {
    test('hasUserUpvoted correctly checks if UID exists in list', () {
      final rep = ReportModel(
        id: 'r_100',
        userId: 'u_creator',
        title: 'Garbage dump near school',
        description: 'Large pile blocking walkway',
        category: 'Garbage Pile',
        ward: 4,
        status: 'Pending',
        latitude: 27.71,
        longitude: 85.32,
        upvoteCount: 2,
        upvotedUserIds: ['u_1', 'u_2'],
      );

      expect(rep.hasUserUpvoted('u_1'), isTrue);
      expect(rep.hasUserUpvoted('u_2'), isTrue);
      expect(rep.hasUserUpvoted('u_3'), isFalse);
    });
  });
}
