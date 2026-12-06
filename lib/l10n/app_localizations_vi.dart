// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'TaskFlow';

  @override
  String get appTagline => 'Không gian làm việc cá nhân thông minh';

  @override
  String get save => 'Lưu';

  @override
  String get cancel => 'Hủy';

  @override
  String get delete => 'Xóa';

  @override
  String get edit => 'Sửa';

  @override
  String get add => 'Thêm';

  @override
  String get close => 'Đóng';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get all => 'Tất cả';

  @override
  String get today => 'Hôm nay';

  @override
  String get tomorrow => 'Ngày mai';

  @override
  String get upcoming => 'Sắp tới';

  @override
  String get overdue => 'Quá hạn';

  @override
  String get completed => 'Đã hoàn thành';

  @override
  String get none => 'Không';

  @override
  String get minutes => 'phút';

  @override
  String get hours => 'giờ';

  @override
  String get tasks => 'công việc';

  @override
  String get projects => 'dự án';

  @override
  String get noData => 'Chưa có dữ liệu';

  @override
  String get seeAll => 'Xem tất cả';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get optional => 'Không bắt buộc';

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String minuteValue(int count) {
    return '$count phút';
  }

  @override
  String hourMinuteValue(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String taskCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count công việc',
      zero: 'Không có công việc',
    );
    return '$_temp0';
  }

  @override
  String noteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ghi chú',
      zero: 'Chưa có ghi chú',
    );
    return '$_temp0';
  }

  @override
  String unreadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chưa đọc',
      zero: 'Không có thông báo mới',
    );
    return '$_temp0';
  }

  @override
  String get signInFailedTitle => 'Đăng nhập thất bại';

  @override
  String get signInCancelledTitle => 'Đã huỷ đăng nhập';

  @override
  String get signInCancelledBody => 'Bạn có thể thử lại bất cứ lúc nào.';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get cloudBadge => 'Đã kết nối Firebase';

  @override
  String get demoBadge => 'Chế độ demo';

  @override
  String get firebaseSetupTitle => 'Chưa cấu hình Firebase';

  @override
  String get cloudNotice =>
      'Đã kết nối Firebase. Công việc của bạn đồng bộ giữa web và điện thoại theo thời gian thực.';

  @override
  String get firebaseSetupBody =>
      'Chạy `flutterfire configure` trong thư mục dự án rồi khởi động lại app. Trong lúc đó TaskFlow chạy bằng bộ nhớ cục bộ.';

  @override
  String get noteSticker => 'Sticker';

  @override
  String get noteStickerHint => 'Chạm để dán sticker lên ghi chú';

  @override
  String get notePhoto => 'Ảnh';

  @override
  String get notePhotoHint => 'Thêm một tấm ảnh cho dễ thương';

  @override
  String get pickPhoto => 'Chọn ảnh';

  @override
  String get changePhoto => 'Đổi ảnh';

  @override
  String get removePhoto => 'Xoá ảnh';

  @override
  String get photoTooLarge =>
      'Ảnh hơi nặng (tối đa 600 KB). Chọn ảnh nhỏ hơn nhé.';

  @override
  String get pickPhotoFailed => 'Không chọn được ảnh. Thử lại nhé.';

  @override
  String get cloudSync => 'Đồng bộ đám mây';

  @override
  String get loginTitle => 'Hoàn thành việc, một cách nhẹ nhàng';

  @override
  String get loginSubtitle =>
      'Lên kế hoạch cho ngày mới, tập trung với Pomodoro và theo dõi năng suất của bạn trên mọi thiết bị.';

  @override
  String get continueWithGoogle => 'Tiếp tục với Google';

  @override
  String get continueAsGuest => 'Trải nghiệm bản demo';

  @override
  String get demoNotice =>
      'Chế độ demo: dữ liệu chỉ lưu trên thiết bị này. Kết nối Firebase sau để đồng bộ thật.';

  @override
  String get loginFeatureSync => 'Đồng bộ web và điện thoại';

  @override
  String get loginFeatureOffline => 'Dùng được khi offline';

  @override
  String get loginFeatureAnalytics => 'Thống kê năng suất';

  @override
  String get navDashboard => 'Tổng quan';

  @override
  String get navTasks => 'Công việc';

  @override
  String get navProjects => 'Dự án';

  @override
  String get navKanban => 'Bảng Kanban';

  @override
  String get navCalendar => 'Lịch';

  @override
  String get navPomodoro => 'Pomodoro';

  @override
  String get navAnalytics => 'Thống kê';

  @override
  String get navNotes => 'Ghi chú';

  @override
  String get navNotifications => 'Thông báo';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get navSearch => 'Tìm kiếm';

  @override
  String get more => 'Thêm';

  @override
  String greetingMorning(String name) {
    return 'Chào buổi sáng, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Chào buổi chiều, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Chào buổi tối, $name';
  }

  @override
  String dashboardSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hôm nay bạn có $count công việc',
      zero: 'Hôm nay bạn không có việc nào',
    );
    return '$_temp0';
  }

  @override
  String get statTodayTasks => 'Việc hôm nay';

  @override
  String get statCompleted => 'Đã xong';

  @override
  String get statInProgress => 'Đang làm';

  @override
  String get statOverdue => 'Quá hạn';

  @override
  String get statCompletionRate => 'Tỷ lệ hôm nay';

  @override
  String get statFocusTime => 'Thời gian tập trung';

  @override
  String get statActiveProjects => 'Dự án đang làm';

  @override
  String get statDueSoon => 'Sắp đến hạn';

  @override
  String get weeklyPerformance => 'Hiệu suất 7 ngày';

  @override
  String get priorityTasks => 'Việc cần ưu tiên';

  @override
  String get activeProjects => 'Dự án đang thực hiện';

  @override
  String get nothingDue => 'Hôm nay không có gì gấp. Thư giãn nhé.';

  @override
  String get todayProgress => 'Tiến độ hôm nay';

  @override
  String get myTasks => 'Công việc của tôi';

  @override
  String get newTask => 'Thêm công việc';

  @override
  String get editTask => 'Sửa công việc';

  @override
  String get taskTitle => 'Tên công việc';

  @override
  String get taskDescription => 'Mô tả';

  @override
  String get project => 'Dự án';

  @override
  String get startDate => 'Ngày bắt đầu';

  @override
  String get dueDate => 'Hạn hoàn thành';

  @override
  String get priority => 'Độ ưu tiên';

  @override
  String get status => 'Trạng thái';

  @override
  String get progress => 'Tiến độ';

  @override
  String get labels => 'Nhãn';

  @override
  String get reminder => 'Nhắc nhở';

  @override
  String get attachment => 'Tệp đính kèm';

  @override
  String get recurrence => 'Lặp lại';

  @override
  String get subtasks => 'Công việc con';

  @override
  String get addSubtask => 'Thêm việc con';

  @override
  String get subtaskHint => 'Tên việc con';

  @override
  String get deleteTaskConfirm => 'Xóa công việc này? Không thể hoàn tác.';

  @override
  String get taskSaved => 'Đã lưu công việc';

  @override
  String get taskDeleted => 'Đã xóa công việc';

  @override
  String get filterToday => 'Hôm nay';

  @override
  String get filterTomorrow => 'Ngày mai';

  @override
  String get filterUpcoming => 'Sắp tới';

  @override
  String get filterOverdue => 'Quá hạn';

  @override
  String get filterCompleted => 'Đã xong';

  @override
  String get searchTasks => 'Tìm công việc';

  @override
  String get noTasks => 'Chưa có công việc';

  @override
  String get noTasksHint => 'Tạo công việc đầu tiên để bắt đầu.';

  @override
  String get titleRequired => 'Vui lòng nhập tên công việc';

  @override
  String get noReminder => 'Không nhắc';

  @override
  String reminderLead(int count) {
    return 'Trước $count phút';
  }

  @override
  String get priorityLow => 'Thấp';

  @override
  String get priorityMedium => 'Trung bình';

  @override
  String get priorityHigh => 'Cao';

  @override
  String get statusTodo => 'Cần làm';

  @override
  String get statusInProgress => 'Đang làm';

  @override
  String get statusReview => 'Kiểm tra';

  @override
  String get statusDone => 'Hoàn thành';

  @override
  String get recurrenceNone => 'Không lặp';

  @override
  String get recurrenceDaily => 'Hằng ngày';

  @override
  String get recurrenceWeekly => 'Hằng tuần';

  @override
  String get recurrenceMonthly => 'Hằng tháng';

  @override
  String get projectsTitle => 'Dự án';

  @override
  String get newProject => 'Thêm dự án';

  @override
  String get projectName => 'Tên dự án';

  @override
  String get projectDescription => 'Mô tả ngắn';

  @override
  String get projectColor => 'Màu sắc';

  @override
  String get projectDeadline => 'Hạn dự án';

  @override
  String get projectProgress => 'Tiến độ';

  @override
  String projectTaskCount(int done, int total) {
    return '$done/$total công việc';
  }

  @override
  String get noProjects => 'Chưa có dự án';

  @override
  String get noProjectsHint => 'Gom các công việc liên quan vào một dự án.';

  @override
  String get projectTasks => 'Công việc trong dự án';

  @override
  String get deleteProjectConfirm =>
      'Xóa dự án này? Các công việc bên trong vẫn được giữ lại.';

  @override
  String get projectCreated => 'Đã tạo dự án';

  @override
  String get kanbanTitle => 'Bảng Kanban';

  @override
  String get kanbanHint => 'Kéo thẻ sang cột khác để cập nhật trạng thái.';

  @override
  String get columnTodo => 'Cần làm';

  @override
  String get columnInProgress => 'Đang làm';

  @override
  String get columnReview => 'Kiểm tra';

  @override
  String get columnDone => 'Hoàn thành';

  @override
  String get calendarTitle => 'Lịch';

  @override
  String get calendarDay => 'Ngày';

  @override
  String get calendarWeek => 'Tuần';

  @override
  String get calendarMonth => 'Tháng';

  @override
  String get noTasksThisDay => 'Ngày này chưa có công việc';

  @override
  String get addTaskForDay => 'Thêm công việc cho ngày này';

  @override
  String get pomodoroTitle => 'Pomodoro';

  @override
  String get focusMode => 'Tập trung';

  @override
  String get shortBreak => 'Nghỉ ngắn';

  @override
  String get longBreak => 'Nghỉ dài';

  @override
  String get start => 'Bắt đầu';

  @override
  String get pause => 'Tạm dừng';

  @override
  String get resume => 'Tiếp tục';

  @override
  String get reset => 'Đặt lại';

  @override
  String get skip => 'Bỏ qua';

  @override
  String get selectTask => 'Đang làm việc';

  @override
  String get noTaskSelected => 'Chưa chọn công việc';

  @override
  String get sessionComplete => 'Hết phiên tập trung!';

  @override
  String get focusHistory => 'Phiên gần đây';

  @override
  String get todayFocus => 'Hôm nay đã tập trung';

  @override
  String sessionsCount(int count) {
    return '$count phiên';
  }

  @override
  String get pomodoroHint =>
      'Chọn một công việc, bật đồng hồ và đặt điện thoại xuống.';

  @override
  String get analyticsTitle => 'Thống kê';

  @override
  String get completionRate => 'Tỷ lệ hoàn thành';

  @override
  String get completedPerDay => 'Việc hoàn thành theo ngày';

  @override
  String get focusTimeChart => 'Thời gian tập trung';

  @override
  String get projectPerformance => 'Hiệu suất theo dự án';

  @override
  String get overdueRate => 'Tỷ lệ quá hạn';

  @override
  String get heatmap => 'Bản đồ năng suất';

  @override
  String get streak => 'Chuỗi ngày';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày',
      zero: 'Chưa có chuỗi',
    );
    return '$_temp0';
  }

  @override
  String get totalFocus => 'Tổng tập trung';

  @override
  String get thisWeek => 'Tuần này';

  @override
  String get last7Days => '7 ngày gần đây';

  @override
  String get notesTitle => 'Ghi chú';

  @override
  String get newNote => 'Thêm ghi chú';

  @override
  String get noteTitle => 'Tiêu đề';

  @override
  String get noteContent => 'Viết gì đó...';

  @override
  String get pin => 'Ghim';

  @override
  String get unpin => 'Bỏ ghim';

  @override
  String get noNotes => 'Chưa có ghi chú';

  @override
  String get noNotesHint => 'Ghi lại ý tưởng trước khi nó biến mất.';

  @override
  String get deleteNoteConfirm => 'Xóa ghi chú này?';

  @override
  String get pinned => 'Đã ghim';

  @override
  String get others => 'Khác';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get markAllRead => 'Đánh dấu đã đọc';

  @override
  String get noNotifications => 'Bạn đã xem hết thông báo';

  @override
  String get noNotificationsHint => 'Nhắc hạn và Pomodoro sẽ xuất hiện ở đây.';

  @override
  String get notifDeadlineTitle => 'Sắp đến hạn';

  @override
  String get notifOverdueTitle => 'Công việc quá hạn';

  @override
  String get notifPomodoroTitle => 'Hết phiên tập trung';

  @override
  String notifPomodoroBody(int minutes) {
    return 'Nghỉ một chút nhé. Bạn vừa tập trung $minutes phút.';
  }

  @override
  String notifDeadlineBody(String title, int minutes) {
    return '\"$title\" sẽ đến hạn trong $minutes phút.';
  }

  @override
  String notifOverdueBody(String title) {
    return '\"$title\" đã quá hạn.';
  }

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get profile => 'Hồ sơ';

  @override
  String get accountName => 'Tên hiển thị';

  @override
  String get accountEmail => 'Email';

  @override
  String get appearance => 'Giao diện';

  @override
  String get themeMode => 'Chủ đề';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageVi => 'Tiếng Việt';

  @override
  String get languageEn => 'English';

  @override
  String get notificationsSection => 'Thông báo';

  @override
  String get enableNotifications => 'Bật nhắc nhở';

  @override
  String get pomodoroSettings => 'Thời lượng Pomodoro';

  @override
  String get focusDuration => 'Tập trung';

  @override
  String get shortBreakDuration => 'Nghỉ ngắn';

  @override
  String get longBreakDuration => 'Nghỉ dài';

  @override
  String get about => 'Giới thiệu';

  @override
  String get version => 'Phiên bản';

  @override
  String get dataSection => 'Dữ liệu';

  @override
  String get resetData => 'Đặt lại dữ liệu demo';

  @override
  String get resetDataConfirm => 'Đặt lại toàn bộ dữ liệu về nội dung demo?';

  @override
  String get signOutConfirm => 'Đăng xuất khỏi TaskFlow?';

  @override
  String get settingsSaved => 'Đã lưu cài đặt';

  @override
  String get biometric => 'Khóa bằng vân tay';

  @override
  String get eisenhower => 'Ma trận Eisenhower';

  @override
  String get searchHint => 'Tìm công việc, dự án, ghi chú';

  @override
  String get searchEmpty => 'Không tìm thấy kết quả';

  @override
  String get sectionTasks => 'Công việc';

  @override
  String get sectionProjects => 'Dự án';

  @override
  String get sectionNotes => 'Ghi chú';

  @override
  String get quickAdd => 'Thêm nhanh';
}
