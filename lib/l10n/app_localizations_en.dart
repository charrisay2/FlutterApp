// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TaskFlow';

  @override
  String get appTagline => 'Smart Personal Workspace';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get confirm => 'Confirm';

  @override
  String get search => 'Search';

  @override
  String get all => 'All';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get overdue => 'Overdue';

  @override
  String get completed => 'Completed';

  @override
  String get none => 'None';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get tasks => 'tasks';

  @override
  String get projects => 'projects';

  @override
  String get noData => 'No data yet';

  @override
  String get seeAll => 'See all';

  @override
  String get logout => 'Sign out';

  @override
  String get optional => 'Optional';

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String minuteValue(int count) {
    return '$count min';
  }

  @override
  String hourMinuteValue(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String taskCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
      zero: 'No tasks',
    );
    return '$_temp0';
  }

  @override
  String noteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String unreadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
      zero: 'Nothing unread',
    );
    return '$_temp0';
  }

  @override
  String get signInFailedTitle => 'Sign-in failed';

  @override
  String get signInCancelledTitle => 'Sign-in cancelled';

  @override
  String get signInCancelledBody => 'You can try again at any time.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cloudBadge => 'Firebase connected';

  @override
  String get demoBadge => 'Demo mode';

  @override
  String get firebaseSetupTitle => 'Firebase is not configured';

  @override
  String get cloudNotice =>
      'Firebase is connected. Your tasks sync between web and phone in realtime.';

  @override
  String get firebaseSetupBody =>
      'Run `flutterfire configure` in the project folder, then restart the app. Until then TaskFlow runs on local storage.';

  @override
  String get noteSticker => 'Sticker';

  @override
  String get noteStickerHint => 'Tap one to stick it on the note';

  @override
  String get notePhoto => 'Photo';

  @override
  String get notePhotoHint => 'Add a picture to make it cuter';

  @override
  String get pickPhoto => 'Choose photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoTooLarge =>
      'That photo is too large (max 600 KB). Try a smaller one.';

  @override
  String get pickPhotoFailed => 'Could not pick the photo. Please try again.';

  @override
  String get cloudSync => 'Cloud sync';

  @override
  String get loginTitle => 'Get things done, calmly';

  @override
  String get loginSubtitle =>
      'Plan your day, focus with Pomodoro, and watch your productivity grow on every device.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueAsGuest => 'Explore the demo';

  @override
  String get demoNotice =>
      'Demo mode: your data is stored on this device only. Connect Firebase later for real cloud sync.';

  @override
  String get loginFeatureSync => 'Sync between web and mobile';

  @override
  String get loginFeatureOffline => 'Works offline';

  @override
  String get loginFeatureAnalytics => 'Productivity analytics';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navTasks => 'My Tasks';

  @override
  String get navProjects => 'Projects';

  @override
  String get navKanban => 'Kanban Board';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navPomodoro => 'Pomodoro';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navNotes => 'Notes';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navSettings => 'Settings';

  @override
  String get navSearch => 'Search';

  @override
  String get more => 'More';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String dashboardSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks today',
      one: '1 task today',
      zero: 'nothing scheduled',
    );
    return 'You have $_temp0';
  }

  @override
  String get statTodayTasks => 'Today\'s tasks';

  @override
  String get statCompleted => 'Completed';

  @override
  String get statInProgress => 'In progress';

  @override
  String get statOverdue => 'Overdue';

  @override
  String get statCompletionRate => 'Today\'s completion';

  @override
  String get statFocusTime => 'Focus time';

  @override
  String get statActiveProjects => 'Active projects';

  @override
  String get statDueSoon => 'Due soon';

  @override
  String get weeklyPerformance => '7-day performance';

  @override
  String get priorityTasks => 'Priority tasks';

  @override
  String get activeProjects => 'Active projects';

  @override
  String get nothingDue => 'Nothing due today. Enjoy the calm.';

  @override
  String get todayProgress => 'Today\'s progress';

  @override
  String get myTasks => 'My Tasks';

  @override
  String get newTask => 'New task';

  @override
  String get editTask => 'Edit task';

  @override
  String get taskTitle => 'Task name';

  @override
  String get taskDescription => 'Description';

  @override
  String get project => 'Project';

  @override
  String get startDate => 'Start date';

  @override
  String get dueDate => 'Due date';

  @override
  String get priority => 'Priority';

  @override
  String get status => 'Status';

  @override
  String get progress => 'Progress';

  @override
  String get labels => 'Labels';

  @override
  String get reminder => 'Reminder';

  @override
  String get attachment => 'Attachment';

  @override
  String get recurrence => 'Repeats';

  @override
  String get subtasks => 'Subtasks';

  @override
  String get addSubtask => 'Add subtask';

  @override
  String get subtaskHint => 'Subtask name';

  @override
  String get deleteTaskConfirm => 'Delete this task? This cannot be undone.';

  @override
  String get taskSaved => 'Task saved';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get filterToday => 'Today';

  @override
  String get filterTomorrow => 'Tomorrow';

  @override
  String get filterUpcoming => 'Upcoming';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get searchTasks => 'Search tasks';

  @override
  String get noTasks => 'No tasks here';

  @override
  String get noTasksHint => 'Create a task to get started.';

  @override
  String get titleRequired => 'Please enter a task name';

  @override
  String get noReminder => 'No reminder';

  @override
  String reminderLead(int count) {
    return '$count min before';
  }

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get statusTodo => 'To do';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusReview => 'Review';

  @override
  String get statusDone => 'Done';

  @override
  String get recurrenceNone => 'Never';

  @override
  String get recurrenceDaily => 'Daily';

  @override
  String get recurrenceWeekly => 'Weekly';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get newProject => 'New project';

  @override
  String get projectName => 'Project name';

  @override
  String get projectDescription => 'Short description';

  @override
  String get projectColor => 'Color';

  @override
  String get projectDeadline => 'Deadline';

  @override
  String get projectProgress => 'Progress';

  @override
  String projectTaskCount(int done, int total) {
    return '$done/$total tasks';
  }

  @override
  String get noProjects => 'No projects yet';

  @override
  String get noProjectsHint => 'Group related tasks into a project.';

  @override
  String get projectTasks => 'Tasks in this project';

  @override
  String get deleteProjectConfirm =>
      'Delete this project? Its tasks will stay, but without a project.';

  @override
  String get projectCreated => 'Project created';

  @override
  String get kanbanTitle => 'Kanban Board';

  @override
  String get kanbanHint =>
      'Drag a card to another column to update its status.';

  @override
  String get columnTodo => 'To Do';

  @override
  String get columnInProgress => 'In Progress';

  @override
  String get columnReview => 'Review';

  @override
  String get columnDone => 'Done';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarDay => 'Day';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarMonth => 'Month';

  @override
  String get noTasksThisDay => 'No tasks on this day';

  @override
  String get addTaskForDay => 'Add a task for this day';

  @override
  String get pomodoroTitle => 'Pomodoro';

  @override
  String get focusMode => 'Focus';

  @override
  String get shortBreak => 'Short break';

  @override
  String get longBreak => 'Long break';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get reset => 'Reset';

  @override
  String get skip => 'Skip';

  @override
  String get selectTask => 'Working on';

  @override
  String get noTaskSelected => 'No task selected';

  @override
  String get sessionComplete => 'Session complete!';

  @override
  String get focusHistory => 'Recent sessions';

  @override
  String get todayFocus => 'Focused today';

  @override
  String sessionsCount(int count) {
    return '$count sessions';
  }

  @override
  String get pomodoroHint =>
      'Pick a task, start the timer, and keep your phone down.';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get completionRate => 'Completion rate';

  @override
  String get completedPerDay => 'Completed per day';

  @override
  String get focusTimeChart => 'Focus time';

  @override
  String get projectPerformance => 'Performance by project';

  @override
  String get overdueRate => 'Overdue rate';

  @override
  String get heatmap => 'Productivity heatmap';

  @override
  String get streak => 'Streak';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String get totalFocus => 'Total focus';

  @override
  String get thisWeek => 'This week';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get notesTitle => 'Notes';

  @override
  String get newNote => 'New note';

  @override
  String get noteTitle => 'Title';

  @override
  String get noteContent => 'Write something...';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get noNotes => 'No notes yet';

  @override
  String get noNotesHint => 'Capture an idea before it disappears.';

  @override
  String get deleteNoteConfirm => 'Delete this note?';

  @override
  String get pinned => 'Pinned';

  @override
  String get others => 'Others';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get noNotifications => 'You are all caught up';

  @override
  String get noNotificationsHint =>
      'Deadline and Pomodoro alerts will show up here.';

  @override
  String get notifDeadlineTitle => 'Deadline approaching';

  @override
  String get notifOverdueTitle => 'Task overdue';

  @override
  String get notifPomodoroTitle => 'Focus session finished';

  @override
  String notifPomodoroBody(int minutes) {
    return 'Time for a break. You just focused for $minutes minutes.';
  }

  @override
  String notifDeadlineBody(String title, int minutes) {
    return '\"$title\" is due in $minutes minutes.';
  }

  @override
  String notifOverdueBody(String title) {
    return '\"$title\" is past its due date.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profile => 'Profile';

  @override
  String get accountName => 'Display name';

  @override
  String get accountEmail => 'Email';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get enableNotifications => 'Enable reminders';

  @override
  String get pomodoroSettings => 'Pomodoro durations';

  @override
  String get focusDuration => 'Focus';

  @override
  String get shortBreakDuration => 'Short break';

  @override
  String get longBreakDuration => 'Long break';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get dataSection => 'Data';

  @override
  String get resetData => 'Reset demo data';

  @override
  String get resetDataConfirm =>
      'Reset all local data back to the demo content?';

  @override
  String get signOutConfirm => 'Sign out of TaskFlow?';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get biometric => 'Biometric lock';

  @override
  String get eisenhower => 'Eisenhower Matrix';

  @override
  String get searchHint => 'Search tasks, projects, notes';

  @override
  String get searchEmpty => 'Nothing matched your search';

  @override
  String get sectionTasks => 'Tasks';

  @override
  String get sectionProjects => 'Projects';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get quickAdd => 'Quick add';
}
