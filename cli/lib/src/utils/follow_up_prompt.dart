import 'package:mason_logger/mason_logger.dart';

/// Asks whether to run the follow-up audits after a health audit.
///
/// [codes] are the `somnio run` codes that run them later, one command each
/// (`run` takes a single code). Without a
/// terminal ([interactive] false) nothing is asked: the answer is no and the
/// hint tells the user how to run them, so CI and scheduled runs finish.
bool confirmFollowUp(
  Logger logger, {
  required List<String> codes,
  required bool interactive,
}) {
  final commands = codes.map((code) => 'somnio run $code').join(' && ');
  logger.info('');
  if (!interactive) {
    logger.info(
      'Best Practices Check and Security Audit were not run (no terminal '
      'to ask). Run them with: $commands',
    );
    return false;
  }
  logger.info(
    'Would you like to run Best Practices Check and Security Audit? '
    '($commands)',
  );
  final answer = logger
      .prompt(
        'Run Best Practices and Security Audit? (y/n)',
        defaultValue: 'n',
      )
      .toLowerCase()
      .trim();
  return answer == 'y' || answer == 'yes';
}
