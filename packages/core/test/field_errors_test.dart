import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('FieldErrors', () {
    test('groups the server messages by path', () {
      final errors = FieldErrors.from({
        'customerName': ['required', 'too short'],
        'phone': ['not a phone number'],
      });

      expect(errors.isNotEmpty, isTrue);
      expect(errors.paths, unorderedEquals(['customerName', 'phone']));
      expect(errors.messagesFor('customerName'), ['required', 'too short']);
      expect(errors['phone'], 'not a phone number');
      expect(errors.has('phone'), isTrue);
      expect(errors.has('address'), isFalse);
      expect(errors['address'], isNull);
    });

    test('a path with no message, or a blank one, is dropped', () {
      final errors = FieldErrors.from({
        'customerName': <String>[],
        'phone': ['  '],
        'address': ['unknown city'],
      });

      expect(errors.paths, ['address']);
      expect(errors.isEmpty, isFalse);
      expect(FieldErrors.from({}).isEmpty, isTrue);
      expect(FieldErrors.from({}).isNotEmpty, isFalse);
    });

    test('several messages keep their own lines, never one joined blob', () {
      final errors = FieldErrors.from({
        'quantity': ['must be positive', 'at most 10'],
      });

      expect(errors['quantity'], 'must be positive\nat most 10');
    });

    test('the map cannot be mutated through the value object', () {
      final source = {
        'customerName': ['required'],
      };
      final errors = FieldErrors.from(source);
      source['customerName']!.add('later');

      expect(errors.messagesFor('customerName'), ['required']);
      expect(() => errors.messagesFor('customerName')!.add('x'), throwsUnsupportedError);
    });

    test('it prints its paths, for a readable log', () {
      final errors = FieldErrors.from({
        'customerName': ['required'],
        'phone': ['required'],
      });

      expect(errors.toString(), contains('customerName'));
      expect(errors.toString(), contains('phone'));
    });
  });
}
