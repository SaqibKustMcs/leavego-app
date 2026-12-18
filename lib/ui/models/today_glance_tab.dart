/// Tasks vs Meetings for Today's at a glance (home dropdown + detail tabs).
enum TodayGlanceTab {
  tasks,
  activeTasks,
  meetings;

  String get label {
    switch (this) {
      case TodayGlanceTab.tasks:
        return 'Today';
      case TodayGlanceTab.activeTasks:
        return 'Active';
      case TodayGlanceTab.meetings:
        return 'Meetings';
    }
  }

  static TodayGlanceTab? fromLabel(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'tasks':
      case 'today':
        return TodayGlanceTab.tasks;
      case 'active':
      case 'active tasks':
        return TodayGlanceTab.activeTasks;
      case 'meetings':
        return TodayGlanceTab.meetings;
      default:
        return null;
    }
  }
}
