import 'package:mason_logger/mason_logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:somnio/src/utils/follow_up_prompt.dart';
import 'package:test/test.dart';

class _MockLogger extends Mock implements Logger {}

void main() {
  late _MockLogger logger;

  setUp(() {
    logger = _MockLogger();
  });

  group('confirmFollowUp', () {
    for (final (reply, expected) in [
      ('y', true),
      (' Yes ', true),
      ('n', false),
      ('', false),
    ]) {
      test('answers $expected for the reply "$reply" in a terminal', () {
        when(
          () => logger.prompt(any(), defaultValue: any(named: 'defaultValue')),
        ).thenReturn(reply);

        final answer = confirmFollowUp(
          logger,
          codes: ['fp', 'sa'],
          interactive: true,
        );

        expect(answer, expected);
      });
    }

    test('does not prompt without a terminal and prints the run hint', () {
      final answer = confirmFollowUp(
        logger,
        codes: ['fp', 'sa'],
        interactive: false,
      );

      expect(answer, isFalse);
      verifyNever(
        () => logger.prompt(any(), defaultValue: any(named: 'defaultValue')),
      );
      verify(
        () =>
            logger.info(any(that: contains('somnio run fp && somnio run sa'))),
      ).called(1);
    });
  });
}
