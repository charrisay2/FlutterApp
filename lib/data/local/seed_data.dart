import '../../core/utils/date_x.dart';
import '../../domain/models/app_notification.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/note.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task.dart';

/// Deterministic demo dataset used the first time the app starts (and by the
/// "Reset demo data" action). All dates are relative to [now] so the demo
/// always looks alive.
class SeedData {
  const SeedData._();

  static const String toeicId = 'p-toeic';
  static const String flutterId = 'p-flutter';
  static const String internshipId = 'p-internship';
  static const String linuxId = 'p-linux';
  static const String personalId = 'p-personal';

  static List<Project> projects(DateTime now) {
    final today = dateOnly(now);
    return [
      Project(
        id: toeicId,
        name: 'Ôn thi TOEIC',
        description: 'Mục tiêu 750+ vào tháng 3',
        colorValue: 0xFF6C5CE7,
        iconKey: 'school',
        startDate: today.subtract(const Duration(days: 40)),
        deadline: today.add(const Duration(days: 60)),
        createdAt: today.subtract(const Duration(days: 40)),
      ),
      Project(
        id: flutterId,
        name: 'Đồ án Flutter',
        description: 'TaskFlow – đồ án môn Lập trình di động',
        colorValue: 0xFF00B894,
        iconKey: 'phone_iphone',
        startDate: today.subtract(const Duration(days: 25)),
        deadline: today.add(const Duration(days: 18)),
        createdAt: today.subtract(const Duration(days: 25)),
      ),
      Project(
        id: internshipId,
        name: 'Tìm kiếm thực tập',
        description: 'Flutter Developer Intern',
        colorValue: 0xFFE17055,
        iconKey: 'work',
        startDate: today.subtract(const Duration(days: 20)),
        deadline: today.add(const Duration(days: 30)),
        createdAt: today.subtract(const Duration(days: 20)),
      ),
      Project(
        id: linuxId,
        name: 'Học Linux',
        description: 'Command line, shell script, systemd',
        colorValue: 0xFF0984E3,
        iconKey: 'terminal',
        startDate: today.subtract(const Duration(days: 15)),
        deadline: today.add(const Duration(days: 45)),
        createdAt: today.subtract(const Duration(days: 15)),
      ),
      Project(
        id: personalId,
        name: 'Kế hoạch cá nhân',
        description: 'Thói quen, sức khỏe, tài chính',
        colorValue: 0xFFFDCB6E,
        iconKey: 'self_improvement',
        startDate: today.subtract(const Duration(days: 30)),
        deadline: today.add(const Duration(days: 90)),
        createdAt: today.subtract(const Duration(days: 30)),
      ),
    ];
  }

  static List<Task> tasks(DateTime now) {
    final today = dateOnly(now);
    DateTime day(int offset) => today.add(Duration(days: offset));
    DateTime at(int offset, int hour, [int minute = 0]) => DateTime(
      day(offset).year,
      day(offset).month,
      day(offset).day,
      hour,
      minute,
    );

    return [
      // ---------- Today ----------
      Task(
        id: 't-01',
        title: 'Ôn tập TOEIC Part 5',
        description: 'Làm 30 câu ngữ pháp, ghi lại các câu sai.',
        projectId: toeicId,
        startDate: today,
        dueDate: at(0, 21),
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        progress: 50,
        labels: const ['Học tập'],
        reminderMinutes: 30,
        attachmentName: 'TaiLieu.pdf',
        recurrence: RecurrenceType.daily,
        subtasks: const [
          SubTask(id: 's-01', title: 'Làm 10 câu đầu', done: true),
          SubTask(id: 's-02', title: 'Làm 10 câu giữa', done: true),
          SubTask(id: 's-03', title: 'Làm 10 câu cuối'),
        ],
        createdAt: today.subtract(const Duration(days: 5)),
      ),
      Task(
        id: 't-02',
        title: 'Hoàn thành báo cáo đồ án',
        description: 'Viết chương 3: kiến trúc hệ thống và sơ đồ dữ liệu.',
        projectId: flutterId,
        startDate: today.subtract(const Duration(days: 1)),
        dueDate: at(0, 23, 59),
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        progress: 20,
        labels: const ['Đồ án'],
        reminderMinutes: 60,
        subtasks: const [
          SubTask(id: 's-04', title: 'Sơ đồ kiến trúc', done: true),
          SubTask(id: 's-05', title: 'Mô tả tầng dữ liệu'),
          SubTask(id: 's-06', title: 'Chụp màn hình demo'),
          SubTask(id: 's-07', title: 'Đọc lại chính tả'),
        ],
        createdAt: today.subtract(const Duration(days: 6)),
      ),
      Task(
        id: 't-03',
        title: 'Kiểm tra email',
        startDate: today,
        dueDate: at(0, 9),
        priority: TaskPriority.low,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Cá nhân'],
        createdAt: today.subtract(const Duration(days: 2)),
        completedAt: at(0, 8, 40),
      ),
      Task(
        id: 't-04',
        title: 'Học tiếng Anh 30 phút',
        projectId: toeicId,
        startDate: today,
        dueDate: at(0, 20),
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Học tập'],
        recurrence: RecurrenceType.daily,
        createdAt: today.subtract(const Duration(days: 10)),
        completedAt: at(0, 19, 20),
      ),
      Task(
        id: 't-05',
        title: 'Cập nhật CV ứng tuyển',
        projectId: internshipId,
        startDate: today.subtract(const Duration(days: 3)),
        dueDate: at(0, 17),
        priority: TaskPriority.high,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Việc làm'],
        attachmentName: 'CV_Flutter.pdf',
        createdAt: today.subtract(const Duration(days: 8)),
        completedAt: at(0, 15, 10),
      ),
      Task(
        id: 't-06',
        title: 'Đọc chương 3 Linux Command Line',
        projectId: linuxId,
        startDate: today,
        dueDate: at(0, 22),
        priority: TaskPriority.medium,
        status: TaskStatus.inProgress,
        progress: 40,
        labels: const ['Học tập'],
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      Task(
        id: 't-07',
        title: 'Họp nhóm dự án Flutter',
        projectId: flutterId,
        startDate: today,
        dueDate: at(0, 14),
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        progress: 100,
        createdAt: today.subtract(const Duration(days: 7)),
        completedAt: at(0, 15, 30),
      ),
      Task(
        id: 't-08',
        title: 'Dọn dẹp workspace',
        projectId: personalId,
        startDate: today,
        dueDate: at(0, 18),
        priority: TaskPriority.low,
        status: TaskStatus.done,
        progress: 100,
        createdAt: today.subtract(const Duration(days: 3)),
        completedAt: at(0, 17, 45),
      ),

      // ---------- Overdue ----------
      Task(
        id: 't-09',
        title: 'Nộp báo cáo thực tập tuần 4',
        description: 'Gửi cho anh Hùng qua email trước 17h.',
        projectId: internshipId,
        startDate: day(-3),
        dueDate: at(-1, 17),
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        progress: 60,
        labels: const ['Việc làm'],
        reminderMinutes: 120,
        createdAt: day(-5),
      ),

      // ---------- Upcoming ----------
      Task(
        id: 't-10',
        title: 'Thiết kế database Firestore',
        projectId: flutterId,
        startDate: day(1),
        dueDate: at(1, 20),
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        progress: 0,
        labels: const ['Đồ án'],
        subtasks: const [
          SubTask(id: 's-08', title: 'Liệt kê collection'),
          SubTask(id: 's-09', title: 'Viết security rules'),
        ],
        createdAt: day(-2),
      ),
      Task(
        id: 't-11',
        title: 'Viết README dự án',
        projectId: flutterId,
        startDate: day(2),
        dueDate: at(2, 21),
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        labels: const ['Đồ án'],
        createdAt: day(-1),
      ),
      Task(
        id: 't-12',
        title: 'Quay video demo 3 phút',
        projectId: flutterId,
        startDate: day(3),
        dueDate: at(3, 21),
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        labels: const ['Đồ án'],
        createdAt: day(-1),
      ),
      Task(
        id: 't-13',
        title: 'Luyện nghe TOEIC Part 2',
        projectId: toeicId,
        startDate: day(1),
        dueDate: at(1, 21),
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        labels: const ['Học tập'],
        recurrence: RecurrenceType.daily,
        createdAt: day(-3),
      ),
      Task(
        id: 't-14',
        title: 'Tìm 5 công ty tuyển thực tập',
        projectId: internshipId,
        startDate: day(2),
        dueDate: at(4, 18),
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        labels: const ['Việc làm'],
        createdAt: day(-2),
      ),
      Task(
        id: 't-15',
        title: 'Cài Ubuntu trên máy ảo',
        projectId: linuxId,
        startDate: day(3),
        dueDate: at(5, 22),
        priority: TaskPriority.low,
        status: TaskStatus.todo,
        labels: const ['Học tập'],
        createdAt: day(-4),
      ),
      Task(
        id: 't-16',
        title: 'Lên kế hoạch tuần sau',
        projectId: personalId,
        startDate: day(5),
        dueDate: at(6, 20),
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        labels: const ['Cá nhân'],
        recurrence: RecurrenceType.weekly,
        createdAt: day(-6),
      ),

      // ---------- History (drives the charts) ----------
      Task(
        id: 't-17',
        title: 'Ôn 50 từ vựng',
        projectId: toeicId,
        startDate: day(-2),
        dueDate: at(-1, 21),
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Học tập'],
        createdAt: day(-8),
        completedAt: at(-1, 20, 15),
      ),
      Task(
        id: 't-18',
        title: 'Sửa lỗi giao diện Dashboard',
        projectId: flutterId,
        startDate: day(-3),
        dueDate: at(-2, 18),
        priority: TaskPriority.high,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Đồ án'],
        createdAt: day(-9),
        completedAt: at(-2, 17, 40),
      ),
      Task(
        id: 't-19',
        title: 'Viết unit test cho repository',
        projectId: flutterId,
        startDate: day(-4),
        dueDate: at(-3, 20),
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Đồ án'],
        createdAt: day(-10),
        completedAt: at(-3, 19, 5),
      ),
      Task(
        id: 't-20',
        title: 'Đọc tài liệu Riverpod',
        startDate: day(-5),
        dueDate: at(-4, 21),
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Học tập'],
        createdAt: day(-11),
        completedAt: at(-4, 20, 30),
      ),
      Task(
        id: 't-21',
        title: 'Cập nhật LinkedIn',
        projectId: internshipId,
        startDate: day(-6),
        dueDate: at(-5, 18),
        priority: TaskPriority.low,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Việc làm'],
        createdAt: day(-12),
        completedAt: at(-5, 16, 20),
      ),
      Task(
        id: 't-22',
        title: 'Chạy thử app trên máy thật',
        projectId: flutterId,
        startDate: day(-7),
        dueDate: at(-6, 19),
        priority: TaskPriority.high,
        status: TaskStatus.done,
        progress: 100,
        labels: const ['Đồ án'],
        createdAt: day(-13),
        completedAt: at(-6, 18, 50),
      ),
      Task(
        id: 't-23',
        title: 'Kiểm thử chức năng đăng nhập',
        projectId: flutterId,
        startDate: day(-2),
        dueDate: at(1, 11),
        priority: TaskPriority.medium,
        status: TaskStatus.review,
        progress: 80,
        labels: const ['Đồ án'],
        createdAt: day(-6),
      ),
    ];
  }

  static List<Note> notes(DateTime now) {
    final today = dateOnly(now);
    return [
      Note(
        id: 'n-01',
        title: 'Ý tưởng tính năng nổi bật',
        content:
            '- Ma trận Eisenhower để phân loại việc\n'
            '- Heatmap năng suất kiểu GitHub\n'
            '- Streak để giữ thói quen',
        pinned: true,
        colorValue: 0xFFFFEAA7,
        projectId: flutterId,
        stickerId: 'star',
        createdAt: today.subtract(const Duration(days: 3)),
        updatedAt: today.subtract(const Duration(hours: 5)),
      ),
      Note(
        id: 'n-02',
        title: 'Câu hỏi phỏng vấn Flutter',
        content:
            '1. StatefulWidget vs StatelessWidget?\n'
            '2. Riverpod khác Provider ở điểm nào?\n'
            '3. Làm sao để test một ViewModel?',
        pinned: true,
        colorValue: 0xFFB2F2BB,
        projectId: internshipId,
        stickerId: 'cat',
        createdAt: today.subtract(const Duration(days: 6)),
        updatedAt: today.subtract(const Duration(days: 1)),
      ),
      Note(
        id: 'n-03',
        title: 'Lịch ôn TOEIC tuần này',
        content: 'Thứ 2 – Part 5\nThứ 4 – Part 6\nThứ 6 – Listening\nChủ nhật – Mini test',
        colorValue: 0xFFA5D8FF,
        projectId: toeicId,
        stickerId: 'sunflower',
        createdAt: today.subtract(const Duration(days: 2)),
        updatedAt: today.subtract(const Duration(days: 2)),
      ),
      Note(
        id: 'n-04',
        title: 'Mua đồ',
        content: 'Sữa, yến mạch, pin AA, giấy note',
        colorValue: 0xFFFFD6A5,
        stickerId: 'strawberry',
        createdAt: today.subtract(const Duration(days: 1)),
        updatedAt: today.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<FocusSession> sessions(DateTime now) {
    final today = dateOnly(now);
    final result = <FocusSession>[];
    var index = 0;

    void add(int dayOffset, int hour, int minute, int duration) {
      index++;
      result.add(
        FocusSession(
          id: 'f-$index',
          taskId: 't-01',
          taskTitle: 'Ôn tập TOEIC Part 5',
          startedAt: DateTime(
            today.year,
            today.month,
            today.day,
            hour,
            minute,
          ).add(Duration(days: dayOffset)),
          durationMinutes: duration,
        ),
      );
    }

    // Today: 6 x 25 = 150 minutes (2h30).
    add(0, 8, 0, 25);
    add(0, 8, 40, 25);
    add(0, 9, 30, 25);
    add(0, 14, 0, 25);
    add(0, 15, 0, 25);
    add(0, 16, 30, 25);

    // Previous days.
    add(-1, 9, 0, 25);
    add(-1, 10, 0, 25);
    add(-1, 20, 0, 25);
    add(-2, 9, 30, 25);
    add(-2, 14, 0, 25);
    add(-3, 8, 30, 25);
    add(-3, 9, 30, 25);
    add(-3, 15, 0, 25);
    add(-4, 10, 0, 25);
    add(-5, 9, 0, 25);
    add(-5, 20, 30, 25);
    add(-6, 11, 0, 25);

    return result;
  }

  static List<AppNotification> notifications(DateTime now) {
    final today = dateOnly(now);
    return [
      AppNotification(
        id: 'nt-01',
        type: AppNotificationType.deadline,
        title: 'Sắp đến hạn',
        body: '"Hoàn thành báo cáo đồ án" sẽ đến hạn trong 60 phút.',
        createdAt: DateTime(today.year, today.month, today.day, 20, 30),
        taskId: 't-02',
      ),
      AppNotification(
        id: 'nt-02',
        type: AppNotificationType.overdue,
        title: 'Công việc quá hạn',
        body: '"Nộp báo cáo thực tập tuần 4" đã quá hạn.',
        createdAt: DateTime(today.year, today.month, today.day, 8, 5),
        taskId: 't-09',
      ),
      AppNotification(
        id: 'nt-03',
        type: AppNotificationType.pomodoro,
        title: 'Hết phiên tập trung',
        body: 'Nghỉ một chút nhé. Bạn vừa tập trung 25 phút.',
        createdAt: DateTime(today.year, today.month, today.day, 9, 25),
        read: true,
        taskId: 't-01',
      ),
    ];
  }
}
