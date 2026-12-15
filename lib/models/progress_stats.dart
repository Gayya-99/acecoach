import '../utils/date_util.dart';
import 'practice_session.dart';
import 'skill.dart';

/// Numbers for the dashboard, worked out from the practice log.
/// Plain Dart with no Firebase, so it is easy to test.
class ProgressStats {
  ProgressStats(List<PracticeSession> sessions, {DateTime? today})
      : today = DateUtil.dateOnly(today ?? DateTime.now()) {
    final weekStart = DateUtil.weekStart(this.today);
    final last30Start = this.today.subtract(const Duration(days: 29));

    final days = <DateTime>{};
    for (final s in sessions) {
      days.add(s.sessionDate);
      final d = s.sessionDate;
      if (!d.isBefore(weekStart) && !d.isAfter(this.today)) {
        weekMinutes += s.durationMins;
        weekSessions += 1;
        dayMinutes[d.weekday - 1] += s.durationMins;
      }
      if (!d.isBefore(last30Start) && !d.isAfter(this.today)) {
        skillMinutes30[s.skill] = (skillMinutes30[s.skill] ?? 0) + s.durationMins;
      }
      totalMinutes += s.durationMins;
    }
    totalSessions = sessions.length;
    streakDays = _streak(days, this.today);
  }

  final DateTime today;
  int weekMinutes = 0;
  int weekSessions = 0;
  int totalMinutes = 0;
  int totalSessions = 0;
  int streakDays = 0;

  /// Minutes practised on each day of this week (Mon … Sun).
  final List<int> dayMinutes = List.filled(7, 0);

  /// Minutes per skill over the last 30 days.
  final Map<Skill, int> skillMinutes30 = {};

  int minutesFor(Skill s) => skillMinutes30[s] ?? 0;

  /// The skill practised least in the last 30 days (suggested next focus).
  Skill get weakestSkill {
    var best = Skill.values.first;
    for (final s in Skill.values) {
      if (minutesFor(s) < minutesFor(best)) best = s;
    }
    return best;
  }

  /// Days in a row with at least one session, ending today or yesterday
  /// (so the streak is not lost before today's practice).
  static int _streak(Set<DateTime> days, DateTime today) {
    var day = days.contains(today) ? today : today.subtract(const Duration(days: 1));
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
