import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'TaskFlow'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Smart Personal Workspace'**
  String get appTagline;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hours;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'tasks'**
  String get tasks;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'projects'**
  String get projects;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noData;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(String value);

  /// No description provided for @minuteValue.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minuteValue(int count);

  /// No description provided for @hourMinuteValue.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hourMinuteValue(int hours, int minutes);

  /// No description provided for @taskCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks} =1{1 task} other{{count} tasks}}'**
  String taskCountLabel(int count);

  /// No description provided for @noteCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No notes} =1{1 note} other{{count} notes}}'**
  String noteCountLabel(int count);

  /// No description provided for @unreadLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing unread} =1{1 unread} other{{count} unread}}'**
  String unreadLabel(int count);

  /// No description provided for @signInFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed'**
  String get signInFailedTitle;

  /// No description provided for @signInCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled'**
  String get signInCancelledTitle;

  /// No description provided for @signInCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'You can try again at any time.'**
  String get signInCancelledBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cloudBadge.
  ///
  /// In en, this message translates to:
  /// **'Firebase connected'**
  String get cloudBadge;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoBadge;

  /// No description provided for @firebaseSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured'**
  String get firebaseSetupTitle;

  /// No description provided for @cloudNotice.
  ///
  /// In en, this message translates to:
  /// **'Firebase is connected. Your tasks sync between web and phone in realtime.'**
  String get cloudNotice;

  /// No description provided for @firebaseSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Run `flutterfire configure` in the project folder, then restart the app. Until then TaskFlow runs on local storage.'**
  String get firebaseSetupBody;

  /// No description provided for @noteSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get noteSticker;

  /// No description provided for @noteStickerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap one to stick it on the note'**
  String get noteStickerHint;

  /// No description provided for @notePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get notePhoto;

  /// No description provided for @notePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Add a picture to make it cuter'**
  String get notePhotoHint;

  /// No description provided for @pickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get pickPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That photo is too large (max 600 KB). Try a smaller one.'**
  String get photoTooLarge;

  /// No description provided for @pickPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick the photo. Please try again.'**
  String get pickPhotoFailed;

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get cloudSync;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Get things done, calmly'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your day, focus with Pomodoro, and watch your productivity grow on every device.'**
  String get loginSubtitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Explore the demo'**
  String get continueAsGuest;

  /// No description provided for @demoNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: your data is stored on this device only. Connect Firebase later for real cloud sync.'**
  String get demoNotice;

  /// No description provided for @loginFeatureSync.
  ///
  /// In en, this message translates to:
  /// **'Sync between web and mobile'**
  String get loginFeatureSync;

  /// No description provided for @loginFeatureOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get loginFeatureOffline;

  /// No description provided for @loginFeatureAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Productivity analytics'**
  String get loginFeatureAnalytics;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get navTasks;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @navKanban.
  ///
  /// In en, this message translates to:
  /// **'Kanban Board'**
  String get navKanban;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navPomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get navPomodoro;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have {count, plural, =0{nothing scheduled} =1{1 task today} other{{count} tasks today}}'**
  String dashboardSubtitle(int count);

  /// No description provided for @statTodayTasks.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get statTodayTasks;

  /// No description provided for @statCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statCompleted;

  /// No description provided for @statInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statInProgress;

  /// No description provided for @statOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statOverdue;

  /// No description provided for @statCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Today\'s completion'**
  String get statCompletionRate;

  /// No description provided for @statFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get statFocusTime;

  /// No description provided for @statActiveProjects.
  ///
  /// In en, this message translates to:
  /// **'Active projects'**
  String get statActiveProjects;

  /// No description provided for @statDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get statDueSoon;

  /// No description provided for @weeklyPerformance.
  ///
  /// In en, this message translates to:
  /// **'7-day performance'**
  String get weeklyPerformance;

  /// No description provided for @priorityTasks.
  ///
  /// In en, this message translates to:
  /// **'Priority tasks'**
  String get priorityTasks;

  /// No description provided for @activeProjects.
  ///
  /// In en, this message translates to:
  /// **'Active projects'**
  String get activeProjects;

  /// No description provided for @nothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today. Enjoy the calm.'**
  String get nothingDue;

  /// No description provided for @todayProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get todayProgress;

  /// No description provided for @myTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasks;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task name'**
  String get taskTitle;

  /// No description provided for @taskDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taskDescription;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @labels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labels;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @attachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachment;

  /// No description provided for @recurrence.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get recurrence;

  /// No description provided for @subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasks;

  /// No description provided for @addSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add subtask'**
  String get addSubtask;

  /// No description provided for @subtaskHint.
  ///
  /// In en, this message translates to:
  /// **'Subtask name'**
  String get subtaskHint;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this task? This cannot be undone.'**
  String get deleteTaskConfirm;

  /// No description provided for @taskSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved'**
  String get taskSaved;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get filterTomorrow;

  /// No description provided for @filterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// No description provided for @filterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get filterOverdue;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks'**
  String get searchTasks;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks here'**
  String get noTasks;

  /// No description provided for @noTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Create a task to get started.'**
  String get noTasksHint;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task name'**
  String get titleRequired;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminder;

  /// No description provided for @reminderLead.
  ///
  /// In en, this message translates to:
  /// **'{count} min before'**
  String reminderLead(int count);

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @statusTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get statusTodo;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get statusReview;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @recurrenceNone.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get recurrenceNone;

  /// No description provided for @recurrenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurrenceDaily;

  /// No description provided for @recurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurrenceWeekly;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @newProject.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get newProject;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @projectDescription.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get projectDescription;

  /// No description provided for @projectColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get projectColor;

  /// No description provided for @projectDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get projectDeadline;

  /// No description provided for @projectProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get projectProgress;

  /// No description provided for @projectTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} tasks'**
  String projectTaskCount(int done, int total);

  /// No description provided for @noProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get noProjects;

  /// No description provided for @noProjectsHint.
  ///
  /// In en, this message translates to:
  /// **'Group related tasks into a project.'**
  String get noProjectsHint;

  /// No description provided for @projectTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks in this project'**
  String get projectTasks;

  /// No description provided for @deleteProjectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this project? Its tasks will stay, but without a project.'**
  String get deleteProjectConfirm;

  /// No description provided for @projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created'**
  String get projectCreated;

  /// No description provided for @kanbanTitle.
  ///
  /// In en, this message translates to:
  /// **'Kanban Board'**
  String get kanbanTitle;

  /// No description provided for @kanbanHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a card to another column to update its status.'**
  String get kanbanHint;

  /// No description provided for @columnTodo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get columnTodo;

  /// No description provided for @columnInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get columnInProgress;

  /// No description provided for @columnReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get columnReview;

  /// No description provided for @columnDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get columnDone;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarDay;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @noTasksThisDay.
  ///
  /// In en, this message translates to:
  /// **'No tasks on this day'**
  String get noTasksThisDay;

  /// No description provided for @addTaskForDay.
  ///
  /// In en, this message translates to:
  /// **'Add a task for this day'**
  String get addTaskForDay;

  /// No description provided for @pomodoroTitle.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoroTitle;

  /// No description provided for @focusMode.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusMode;

  /// No description provided for @shortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get shortBreak;

  /// No description provided for @longBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get longBreak;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @selectTask.
  ///
  /// In en, this message translates to:
  /// **'Working on'**
  String get selectTask;

  /// No description provided for @noTaskSelected.
  ///
  /// In en, this message translates to:
  /// **'No task selected'**
  String get noTaskSelected;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete!'**
  String get sessionComplete;

  /// No description provided for @focusHistory.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get focusHistory;

  /// No description provided for @todayFocus.
  ///
  /// In en, this message translates to:
  /// **'Focused today'**
  String get todayFocus;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String sessionsCount(int count);

  /// No description provided for @pomodoroHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a task, start the timer, and keep your phone down.'**
  String get pomodoroHint;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completionRate;

  /// No description provided for @completedPerDay.
  ///
  /// In en, this message translates to:
  /// **'Completed per day'**
  String get completedPerDay;

  /// No description provided for @focusTimeChart.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get focusTimeChart;

  /// No description provided for @projectPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance by project'**
  String get projectPerformance;

  /// No description provided for @overdueRate.
  ///
  /// In en, this message translates to:
  /// **'Overdue rate'**
  String get overdueRate;

  /// No description provided for @heatmap.
  ///
  /// In en, this message translates to:
  /// **'Productivity heatmap'**
  String get heatmap;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak} =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @totalFocus.
  ///
  /// In en, this message translates to:
  /// **'Total focus'**
  String get totalFocus;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get newNote;

  /// No description provided for @noteTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteTitle;

  /// No description provided for @noteContent.
  ///
  /// In en, this message translates to:
  /// **'Write something...'**
  String get noteContent;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotes;

  /// No description provided for @noNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Capture an idea before it disappears.'**
  String get noNotesHint;

  /// No description provided for @deleteNoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get deleteNoteConfirm;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get noNotifications;

  /// No description provided for @noNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Deadline and Pomodoro alerts will show up here.'**
  String get noNotificationsHint;

  /// No description provided for @notifDeadlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Deadline approaching'**
  String get notifDeadlineTitle;

  /// No description provided for @notifOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Task overdue'**
  String get notifOverdueTitle;

  /// No description provided for @notifPomodoroTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus session finished'**
  String get notifPomodoroTitle;

  /// No description provided for @notifPomodoroBody.
  ///
  /// In en, this message translates to:
  /// **'Time for a break. You just focused for {minutes} minutes.'**
  String notifPomodoroBody(int minutes);

  /// No description provided for @notifDeadlineBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is due in {minutes} minutes.'**
  String notifDeadlineBody(String title, int minutes);

  /// No description provided for @notifOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is past its due date.'**
  String notifOverdueBody(String title);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get accountName;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageVi.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVi;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders'**
  String get enableNotifications;

  /// No description provided for @pomodoroSettings.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro durations'**
  String get pomodoroSettings;

  /// No description provided for @focusDuration.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusDuration;

  /// No description provided for @shortBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get shortBreakDuration;

  /// No description provided for @longBreakDuration.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get longBreakDuration;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data'**
  String get resetData;

  /// No description provided for @resetDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset all local data back to the demo content?'**
  String get resetDataConfirm;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of TaskFlow?'**
  String get signOutConfirm;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @biometric.
  ///
  /// In en, this message translates to:
  /// **'Biometric lock'**
  String get biometric;

  /// No description provided for @eisenhower.
  ///
  /// In en, this message translates to:
  /// **'Eisenhower Matrix'**
  String get eisenhower;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks, projects, notes'**
  String get searchHint;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched your search'**
  String get searchEmpty;

  /// No description provided for @sectionTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get sectionTasks;

  /// No description provided for @sectionProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get sectionProjects;

  /// No description provided for @sectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
