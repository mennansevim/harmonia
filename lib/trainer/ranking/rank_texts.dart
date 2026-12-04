import '../../domain/lang.dart';
import '../../domain/ranking/ranked_attempt.dart';

/// "5/6 · 38 sn"
String attemptLine(int correct, int total, int answerMs) {
  final t = splitAnswerTime(answerMs);
  final time = t.minutes > 0
      ? tr(
          '${t.minutes} dk ${t.seconds.toString().padLeft(2, '0')} sn',
          '${t.minutes} min ${t.seconds.toString().padLeft(2, '0')} s',
        )
      : tr('${t.seconds} sn', '${t.seconds} s');
  return '$correct/$total · $time';
}

String attemptText(RankedAttempt a) =>
    attemptLine(a.correct, a.total, a.answerMs);

/// "Deneyenler arasında 4. · 27 kişi"
String standingLine(int rank, int count, {bool friends = false}) => friends
    ? tr(
        'Arkadaşların arasında $rank. · $count kişi',
        'Among your friends: #$rank of $count',
      )
    : tr(
        'Deneyenler arasında $rank. · $count kişi',
        'Among those who tried: #$rank of $count',
      );
