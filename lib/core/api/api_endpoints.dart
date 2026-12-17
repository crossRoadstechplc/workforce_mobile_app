class ApiEndpoints {
  ApiEndpoints._();

  static const login = '/auth/login';
  static const selectContext = '/auth/select-context';
  static const switchContext = '/auth/switch-context';
  static const contexts = '/auth/contexts';
  static const refresh = '/auth/refresh';
  static const changePassword = '/auth/change-password';
  static const logout = '/auth/logout';
  static const me = '/auth/me';
  static const emergencyContacts = '/employees/me/emergency-contacts';

  static const currentAttendance = '/attendance/current';
  static const attendanceContext = '/attendance/context';
  static const checkInPreview = '/attendance/check-in/preview';
  static const checkIn = '/attendance/check-in';
  static const checkOut = '/attendance/check-out';
  static const attendancePhotos = '/attendance/photos';

  static const attendanceCorrectnessRequests = '/attendance/correctness-requests';

  static const timesheets = '/timesheets';
  static const timesheetCalendar = '/timesheets/calendar';
  static const worksheets = '/worksheets';
  static const worksheetCalendar = '/worksheets/calendar';

  static const leaveRequests = '/leave-requests';
  static const leaveTypes = '/leave-requests/types';
  static const leaveSummary = '/leave-requests/summary';
  static const leaveBalance = '/leave-requests/balance';

  static const companyAssets = '/company-assets/me';

  static const myHolidays = '/holidays/me';

  static const evaluations = '/evaluations';

  static const employeeReports = '/employee-reports';

  static const meetingRooms = '/meetings/rooms';
  static const meetingBookings = '/meetings/bookings';

  static const notifications = '/notifications';
  static const notificationReadAll = '/notifications/read-all';
  static const notificationDevices = '/notifications/devices';

  static const chatColleagues = '/chat/colleagues';
  static const chatConversations = '/chat/conversations';
  static const chatGroups = '/chat/groups';

  static const weeklyTasks = '/weekly-tasks';
  static const weeklyTasksBulk = '/weekly-tasks/bulk';
  static const weeklyTaskCategories = '/weekly-tasks/categories';
  static const weeklyTaskLogs = '/weekly-tasks/logs';
  static const weeklyTaskTeam = '/weekly-tasks/team';

  static const appVersion = '/app/version';
}
