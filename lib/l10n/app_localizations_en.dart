// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Work-Force';

  @override
  String greetingHi(String name) {
    return 'Hi, $name';
  }

  @override
  String get navTimeClock => 'Time Clock';

  @override
  String get navHistory => 'History';

  @override
  String get navLeave => 'Leave';

  @override
  String get navCompanyAssets => 'Company assets';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get navMeetings => 'Meetings';

  @override
  String get navPerformance => 'Performance';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navChat => 'Chat';

  @override
  String get drawerSectionWork => 'Work';

  @override
  String get drawerSectionWorkplace => 'Workplace';

  @override
  String get drawerSectionAccount => 'Account';

  @override
  String get openMenu => 'Menu';

  @override
  String get employeeWorkspace => 'Employee workspace';

  @override
  String get loginTitle => 'Work-Force';

  @override
  String get loginSubtitle =>
      'Employee sign in · use your work email or employee code.';

  @override
  String get emailOrCode => 'Email or employee code';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get historyTitle => 'History';

  @override
  String get tabTimesheet => 'Timesheet';

  @override
  String get tabWorksheet => 'Worksheet';

  @override
  String get noTimesheetDay => 'No timesheet for this day.';

  @override
  String get noWorksheetDay => 'No worksheet for this day.';

  @override
  String get noWorksheetNeedAttendance =>
      'No attendance for this day. Check in first, then you can add a worksheet.';

  @override
  String get worksheetAfterCheckout =>
      'Check in first, then you can add a worksheet for this day.';

  @override
  String get daysNeedingWorksheet => 'Days needing a worksheet';

  @override
  String get tapDayToAddWorksheet =>
      'Tap a day below to open it and add a worksheet.';

  @override
  String get existingWorksheets => 'Your worksheets';

  @override
  String get tapDayToEditWorksheet =>
      'Tap a day below to open and edit that worksheet.';

  @override
  String get checkIn => 'Check in';

  @override
  String get checkOut => 'Check out';

  @override
  String get closeShift => 'Close shift';

  @override
  String get checkingLocation => 'Checking location...';

  @override
  String get authorizedLocation => 'Authorized location';

  @override
  String get outsideAuthorized => 'Outside authorized area';

  @override
  String get locatingLocation => 'Getting your location...';

  @override
  String get locationUnavailable => 'Location unavailable';

  @override
  String get locationTapToAllow => 'Tap to allow location';

  @override
  String get locationPermissionHint =>
      'Location is required for check-in. Tap here and allow when your browser or device asks.';

  @override
  String get locationPermissionWebHint =>
      'If no prompt appears, allow location for this site in browser settings (lock icon → Site settings → Location), then tap here again.';

  @override
  String get locationPermissionBlockedHint =>
      'Location is blocked. Tap to open settings and allow access.';

  @override
  String get locationServicesOffHint =>
      'Location services are off. Tap to open settings and turn them on.';

  @override
  String get companyPcLocation => 'Company PC';

  @override
  String get locationNotRequired => 'Location is not required on this device';

  @override
  String get readyToCheckIn => 'Ready to check in';

  @override
  String get readyToCheckOut => 'Ready to check out';

  @override
  String get shiftInProgress => 'Shift in progress';

  @override
  String get shiftComplete => 'Shift complete';

  @override
  String get notCheckedIn => 'Not checked in';

  @override
  String get checkedIn => 'Checked in';

  @override
  String get checkedInLate => 'Checked in · Late';

  @override
  String get openShiftPending => 'Open shift pending checkout';

  @override
  String get attendanceCompleted => 'Attendance completed';

  @override
  String get checkedOutCanReturn => 'Checked out · You can check in again';

  @override
  String get readyToCheckInAgain => 'Ready to check in again';

  @override
  String timeClockWorked(String duration) {
    return 'Worked $duration';
  }

  @override
  String timeClockScheduled(String duration) {
    return 'Recommended $duration';
  }

  @override
  String get done => 'Done';

  @override
  String openShiftFrom(String date) {
    return 'Open shift from $date. Check out below to start today.';
  }

  @override
  String checkedInAt(String time) {
    return 'Checked in at $time';
  }

  @override
  String checkedInOnAt(String date, String time) {
    return 'Checked in $date at $time';
  }

  @override
  String get moveInsideZone => 'Move inside the authorized zone to check in';

  @override
  String get checkInNeedsInternet => 'Check-in needs an internet connection.';

  @override
  String get checkoutNeedsInternet => 'Checkout needs an internet connection.';

  @override
  String get checkoutCancelled => 'Checkout cancelled.';

  @override
  String get checkInCancelled =>
      'Check-in cancelled. Add a late reason to continue.';

  @override
  String outsideRadius(int meters) {
    return 'You are outside the allowed office radius ($meters m away). Move closer and try again.';
  }

  @override
  String metersAway(int meters) {
    return '$meters m from office';
  }

  @override
  String metersAwayShort(int meters) {
    return '$meters m away';
  }

  @override
  String get checkInSuccessMorning =>
      'Good morning! Check-in successful. Have a productive day.';

  @override
  String get checkInSuccessAfternoon =>
      'Good afternoon! Check-in successful. Keep up the good work.';

  @override
  String get checkInSuccessEvening =>
      'Good evening! Check-in successful. Thanks for starting your shift.';

  @override
  String checkInLate(String duration, String dayPart) {
    return 'Checked in $duration late. Thanks for sharing your reason — have a good $dayPart.';
  }

  @override
  String checkoutSuccess(String worked) {
    return 'Checked out successfully — you worked $worked. You can check in again if you return.';
  }

  @override
  String previousShiftClosed(String worked) {
    return 'Previous shift closed ($worked recorded). You can check in for today now.';
  }

  @override
  String get dayPartMorning => 'morning';

  @override
  String get dayPartAfternoon => 'afternoon';

  @override
  String get dayPartEvening => 'evening';

  @override
  String get finishWorkday => 'Check out';

  @override
  String get closeOpenShift => 'Close open shift';

  @override
  String get checkoutDescribeToday =>
      'Describe what you worked on today before checking out.';

  @override
  String get checkoutDescribeTodayOptional =>
      'Optionally describe what you worked on today. You can skip and check out without a worksheet.';

  @override
  String checkoutCloseShiftHint(String date) {
    return 'This closes your shift from $date. You can check in for today afterward.';
  }

  @override
  String get workSummary => 'Work summary';

  @override
  String get workSummaryOptional => 'Work summary (optional)';

  @override
  String get workSummaryHint =>
      'e.g. Completed client onboarding and team standup...';

  @override
  String get workSummaryShiftHint =>
      'Summarize tasks completed during that shift...';

  @override
  String get worksheetOptionalHint =>
      'Leave blank to check out without a worksheet. You can add it later from History.';

  @override
  String get skipAndCheckOut => 'Skip & check out';

  @override
  String get skipAndCloseShift => 'Skip & close';

  @override
  String get readyToSubmit => 'Ready to submit';

  @override
  String minChars(int min, int current) {
    return 'Minimum $min characters · $current/$min';
  }

  @override
  String get addWorksheet => 'Add worksheet';

  @override
  String get editWorksheet => 'Edit worksheet';

  @override
  String get saveWorksheet => 'Save';

  @override
  String get worksheetSaved => 'Worksheet saved.';

  @override
  String get reviewed => 'Reviewed';

  @override
  String get cancel => 'Cancel';

  @override
  String lateCheckInTitle(String duration) {
    return 'You are $duration late';
  }

  @override
  String get lateCheckInSubtitle =>
      'You can still check in any time today. Select a reason to continue.';

  @override
  String get continueCheckIn => 'Continue check-in';

  @override
  String get tellUsWhy => 'Tell us why';

  @override
  String get leaveTitle => 'Leave';

  @override
  String get profileTitle => 'Profile';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get update => 'Update';

  @override
  String get signOut => 'Sign out';

  @override
  String get passwordChanged => 'Password changed successfully.';

  @override
  String get passwordRules =>
      'Passwords must match and be at least 6 characters.';

  @override
  String get accountId => 'Account ID';

  @override
  String get employeeCode => 'Employee code';

  @override
  String get employeeCodeCopied => 'Employee code copied.';

  @override
  String get role => 'Role';

  @override
  String get access => 'Access';

  @override
  String permissionsCount(int count) {
    return '$count permissions';
  }

  @override
  String get emergencyContact => 'Emergency contact';

  @override
  String get emergencyContactName => 'Contact name';

  @override
  String get emergencyContactPhone => 'Contact phone';

  @override
  String get emergencyContactRelation => 'Relationship';

  @override
  String get emergencyContactRelationOther => 'Specify relationship';

  @override
  String get emergencyContactRelationOtherHint => 'e.g. Cousin, Neighbor';

  @override
  String get emergencyContactEmpty => 'No emergency contact added yet.';

  @override
  String get addEmergencyContact => 'Add emergency contact';

  @override
  String get editEmergencyContact => 'Edit emergency contact';

  @override
  String get emergencyContactSaved => 'Emergency contact saved.';

  @override
  String get emergencyContactDeleted => 'Emergency contact removed.';

  @override
  String get emergencyContactRequired =>
      'Enter a contact name and phone number.';

  @override
  String get emergencyRelationRequired => 'Select a relationship.';

  @override
  String get emergencyRelationOtherRequired =>
      'Please specify the relationship.';

  @override
  String get deleteEmergencyContact => 'Remove contact';

  @override
  String deleteEmergencyContactConfirm(String name) {
    return 'Remove $name from emergency contacts?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get emergencyContactLimit => 'You can add up to 5 emergency contacts.';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationFather => 'Father';

  @override
  String get relationBrother => 'Brother';

  @override
  String get relationSister => 'Sister';

  @override
  String get relationSpouse => 'Spouse';

  @override
  String get relationChild => 'Child';

  @override
  String get relationFriend => 'Friend';

  @override
  String get relationRelative => 'Relative';

  @override
  String get relationOther => 'Other';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageEnglishShort => 'Eng';

  @override
  String get languageAmharicShort => 'ኣማ';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get preferences => 'Preferences';

  @override
  String get onTime => 'On time';

  @override
  String get late => 'Late';

  @override
  String get missingCheckout => 'Missing checkout';

  @override
  String get submitted => 'Submitted';

  @override
  String get checkInLabel => 'Check-in';

  @override
  String get checkOutLabel => 'Check-out';

  @override
  String get worked => 'Worked';

  @override
  String get lateMinutes => 'Late';

  @override
  String get earlyCheckout => 'Early checkout';

  @override
  String get overtime => 'Overtime';

  @override
  String get worksheetSubmitted => 'Worksheet submitted.';

  @override
  String workedDuration(String duration) {
    return 'Worked $duration';
  }

  @override
  String get retry => 'Retry';

  @override
  String get offlineMessage => 'You are offline. Some actions may not work.';

  @override
  String get approved => 'Approved';

  @override
  String get pending => 'Pending';

  @override
  String get rejected => 'Rejected';

  @override
  String get submitLeaveRequest => 'Submit request';

  @override
  String get splashLoading => 'Loading...';

  @override
  String get splashSubtitle =>
      'Clock in, track your hours, review your timesheet';

  @override
  String get offlineBannerDetail =>
      'Offline — history remains visible, but attendance actions need a connection.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get connectionUnavailable => 'Connection unavailable';

  @override
  String get connectionRetryHint =>
      'Check your connection and try again. Your saved server data is not changed.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get leaveHistory => 'Leave history';

  @override
  String get noLeaveRequests => 'No leave requests yet.';

  @override
  String get requestLeave => 'Request leave';

  @override
  String get requestAttendanceCorrection => 'Request attendance correction';

  @override
  String get leaveVsCorrectionHint =>
      'Use leave when you were absent. Use attendance correction when you worked but check-in or check-out is missing or wrong. Corrections do not use your leave balance.';

  @override
  String get attendanceCorrectionHistory => 'Attendance corrections';

  @override
  String get noAttendanceCorrections => 'No correction requests yet.';

  @override
  String get attendanceCorrectionSubmitted => 'Correction request submitted.';

  @override
  String get attendanceCorrectionTitle => 'Attendance correction';

  @override
  String get attendanceCorrectionHint =>
      'Ask your admin to mark selected days as worked. Choose full day, half morning, or half afternoon for each date. Only use this if you were at work—not for leave.';

  @override
  String get attendanceCorrectionNoteLabel => 'Note (optional)';

  @override
  String get attendanceCorrectionNoteHint =>
      'e.g. Forgot to check in at the office';

  @override
  String get attendanceCorrectionDatesLabel => 'Dates';

  @override
  String get attendanceCorrectionAddDate => 'Add date';

  @override
  String get attendanceCorrectionPickDate =>
      'Add at least one past working day.';

  @override
  String get attendanceCorrectionSubmit => 'Submit correction';

  @override
  String get attendanceCorrectionDateBlocked =>
      'That date already has a pending or approved correction, or you were on leave.';

  @override
  String get attendanceCorrectionStatusPending => 'Pending';

  @override
  String get attendanceCorrectionStatusApproved => 'Approved';

  @override
  String get attendanceCorrectionStatusRejected => 'Rejected';

  @override
  String get leaveRequestSubmitted => 'Leave request submitted.';

  @override
  String get annualLeaveTitle => 'Annual leave';

  @override
  String get annualLeaveDaysAvailable => 'days available';

  @override
  String annualLeaveThisYear(String days) {
    return 'This year $days';
  }

  @override
  String annualLeaveCarried(String days) {
    return 'Carried $days';
  }

  @override
  String annualLeaveUsed(String days) {
    return 'Used $days';
  }

  @override
  String annualLeavePendingDays(String days) {
    return 'Pending $days';
  }

  @override
  String annualLeaveServiceYears(String years) {
    return '$years years of service';
  }

  @override
  String annualLeaveNextGrant(String days, String date) {
    return 'Next grant $days days on $date';
  }

  @override
  String annualLeaveProRata(String days, String months) {
    return 'Pro-rata: $days of 16 days ($months months of service)';
  }

  @override
  String annualLeaveExpires(String days, String date) {
    return '$days days expire on $date';
  }

  @override
  String get annualLeaveBreakdown => 'Leave years';

  @override
  String annualLeaveAvailableHint(String days) {
    return '$days annual leave days remaining. Oldest carried days are used first.';
  }

  @override
  String get leaveTypeLabel => 'Leave type';

  @override
  String get leaveStartDate => 'Start date';

  @override
  String get leaveEndDate => 'End date';

  @override
  String get leaveReason => 'Reason';

  @override
  String get leaveReasonHint => 'Briefly explain your leave request';

  @override
  String get leavePastDatesHint =>
      'Past dates are allowed for missing attendance days. Choose full or half day for each date. Non-working days are skipped automatically.';

  @override
  String get leaveDaySessionsTitle => 'Each day';

  @override
  String get leaveDaySessionsHint =>
      'Full day is selected by default. Change any day to half day morning or afternoon.';

  @override
  String get leaveSessionFull => 'Full day';

  @override
  String get leaveSessionMorning => 'Half · Morning';

  @override
  String get leaveSessionAfternoon => 'Half · Afternoon';

  @override
  String leaveEstimatedDays(String days) {
    return 'Estimated total: $days day(s)';
  }

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String adminNote(String note) {
    return 'Admin: $note';
  }

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get accountCreatedByAdmin =>
      'Your account is created by your administrator.';

  @override
  String get refresh => 'Refresh';

  @override
  String get enterEmailOrCode => 'Enter your email or employee code';

  @override
  String get passwordMin8 => 'Password must be at least 6 characters';

  @override
  String get thatDay => 'that day';

  @override
  String get reasonTraffic => 'Traffic';

  @override
  String get reasonTransportation => 'Transportation';

  @override
  String get reasonHealth => 'Health';

  @override
  String get reasonFamilyEmergency => 'Family emergency';

  @override
  String get reasonWeather => 'Weather';

  @override
  String get reasonOther => 'Other';

  @override
  String timeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String daysCount(String start, String end, String days) {
    return '$start – $end • $days day(s)';
  }

  @override
  String lateMinutesValue(String duration) {
    return '$duration';
  }

  @override
  String earlyCheckoutMinutes(String duration) {
    return '$duration';
  }

  @override
  String overtimeMinutes(String duration) {
    return '$duration';
  }

  @override
  String get dash => '—';

  @override
  String get readAll => 'Read all';

  @override
  String get noNotificationsYet => 'No notifications yet.';

  @override
  String get notificationTapToOpen => 'Tap to open';

  @override
  String get notificationNoLinkedScreen =>
      'No linked screen for this alert. Try Leave or History from the menu.';

  @override
  String get photoCaptureTitleCheckIn => 'Verify check-in';

  @override
  String get photoCaptureTitleCheckOut => 'Verify checkout';

  @override
  String get photoCaptureHint => 'Position your face inside the circle';

  @override
  String get photoCaptureButton => 'Capture photo';

  @override
  String get photoRetake => 'Retake';

  @override
  String get photoUse => 'Use photo';

  @override
  String get photoUploading => 'Uploading photo...';

  @override
  String get photoCaptureFailed => 'Could not capture photo. Try again.';

  @override
  String get photoCameraPermissionRequired =>
      'Camera access is required to take your verification photo. Allow camera permission and try again.';

  @override
  String get photoCameraPermissionWeb =>
      'Camera access is required. Allow the camera for this site in your browser settings, then try again.';

  @override
  String get photoOpenSettings => 'Open settings';

  @override
  String get evaluationsTitle => 'Evaluations';

  @override
  String get noEvaluationsYet => 'No reviews yet.';

  @override
  String evaluationDue(String date) {
    return 'Due $date';
  }

  @override
  String evaluationSelfAverage(String value) {
    return 'Self total: $value';
  }

  @override
  String evaluationDueCard(String name) {
    return 'Complete your $name review';
  }

  @override
  String get birthdayBannerTitle => 'Happy Birthday!';

  @override
  String birthdayBannerMessage(String org) {
    return 'Wishing you a wonderful day from $org';
  }

  @override
  String get evaluationStatusOpen => 'Action needed';

  @override
  String get evaluationStatusWaiting => 'With reviewer';

  @override
  String get evaluationStatusScored => 'Scored';

  @override
  String get evaluationStatusFinal => 'Final';

  @override
  String get evaluationStatusClosed => 'Closed';

  @override
  String get evaluationCycleClosedBanner =>
      'This evaluation cycle is closed. Your results are shown below.';

  @override
  String evaluationEvaluatorTotal(String value) {
    return 'Evaluator total: $value';
  }

  @override
  String get evaluationStepInfo => 'Employee information';

  @override
  String get evaluationStepMetrics => 'Metrics';

  @override
  String get evaluationStepRoles => 'Roles & responsibilities';

  @override
  String get evaluationStepSkills => 'Skills improved';

  @override
  String get evaluationStepGoals => 'Development goals';

  @override
  String get evaluationStepReview => 'Review & submit';

  @override
  String get evaluationEmployee => 'Name';

  @override
  String get evaluationPosition => 'Position';

  @override
  String get evaluationSupervisor => 'Direct supervisor';

  @override
  String get evaluationPeriod => 'Period';

  @override
  String get evaluationNumber => 'Number';

  @override
  String evaluationPrevious(String value) {
    return 'Previous: $value';
  }

  @override
  String get evaluationPickDate => 'Pick target date';

  @override
  String get evaluationCriteria => 'Evaluation criteria';

  @override
  String get evaluationReviewHint =>
      'Check your scores, then submit. You cannot change self-scores after submitting.';

  @override
  String get evaluationFocus => 'Focus competency';

  @override
  String get evaluationActionPlan => 'Action plan';

  @override
  String evaluationEvaluatorScore(String value) {
    return 'Evaluator: $value';
  }

  @override
  String get evaluationSubmit => 'Submit self-evaluation';

  @override
  String get evaluationSubmitConfirm =>
      'Submit your scores to your reviewer? You will not be able to edit them afterwards.';

  @override
  String get evaluationSubmitted => 'Self-evaluation submitted.';

  @override
  String get evaluationIncomplete =>
      'Rate every area from 1 to 5. Attendance is scored automatically.';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get meetingsTitle => 'Meetings';

  @override
  String get bookMeeting => 'Book room';

  @override
  String get noMeetingsYet => 'No bookings yet.';

  @override
  String get meetingBooked => 'Room booked.';

  @override
  String get meetingCancelled => 'Booking cancelled.';

  @override
  String get meetingRoom => 'Room';

  @override
  String get meetingTitle => 'Title';

  @override
  String get meetingNotes => 'Notes (optional)';

  @override
  String get meetingStart => 'Start';

  @override
  String get meetingEnd => 'End';

  @override
  String get meetingBusy => 'Already booked';

  @override
  String get pickRoom => 'Select a room';

  @override
  String get confirmCancelMeeting => 'Cancel this booking?';

  @override
  String get newChat => 'New chat';

  @override
  String get newGroupChat => 'New group';

  @override
  String get createGroup => 'Create';

  @override
  String get groupName => 'Group name';

  @override
  String get groupNameHint => 'e.g. Ops team';

  @override
  String get groupNameRequired => 'Enter a group name.';

  @override
  String get groupMembersRequired => 'Invite at least one colleague.';

  @override
  String groupSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get chatTabPersonal => 'Personal';

  @override
  String get chatTabGroup => 'Group';

  @override
  String get chatTabAdmin => 'Admin';

  @override
  String get noChatsYet => 'No conversations yet.';

  @override
  String get noChatsHint => 'Start a private chat with a colleague.';

  @override
  String get noGroupChatsYet => 'No group chats yet.';

  @override
  String get noGroupChatsHint => 'Create a group and invite colleagues.';

  @override
  String get noAdminChatsYet => 'No admin chats yet.';

  @override
  String get noAdminChatsHint =>
      'When an administrator messages you, it will show here.';

  @override
  String get searchColleagues => 'Search colleagues';

  @override
  String get noColleaguesFound => 'No colleagues found.';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get sayHello => 'Say hello to start the conversation.';

  @override
  String get messageHint => 'Message';

  @override
  String get contextPickerTitle => 'How are you signing in?';

  @override
  String get contextPickerSubtitle =>
      'Your account can sign in as more than one role. Choose Employee to use this app.';

  @override
  String get contextSuggested => 'Suggested';

  @override
  String get switchContext => 'Switch role';

  @override
  String get switchToEmployee => 'Use employee';

  @override
  String nonEmployeeContextBanner(String role) {
    return 'Signed in as $role. Employee features like check-in need the Employee role.';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. Please update the app to continue.';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String get updateAvailableBody =>
      'A newer version is ready. You can update now or later from the menu.';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Later';

  @override
  String get updateOpenFailed => 'Could not open the download page.';

  @override
  String currentVersion(String version) {
    return 'Current version: $version';
  }

  @override
  String latestVersion(String version) {
    return 'Latest version: $version';
  }

  @override
  String appVersionLabel(String version) {
    return 'Work-Force v$version';
  }

  @override
  String get navReports => 'My reports';

  @override
  String get reportsEmpty =>
      'No reports yet. Reports your admin sends you will appear here.';

  @override
  String get reportNew => 'New';

  @override
  String get reportPrint => 'Print';

  @override
  String get reportDownload => 'Download';

  @override
  String get reportPdfFailed => 'Could not prepare the PDF.';

  @override
  String reportFrom(String name) {
    return 'From $name';
  }

  @override
  String get editLeaveRequest => 'Edit leave request';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get requestAgain => 'Request again';

  @override
  String get leaveRequestUpdated => 'Leave request updated.';

  @override
  String get leaveRequestCancelled => 'Leave request cancelled.';

  @override
  String get cancelLeaveConfirmTitle => 'Cancel this leave request?';

  @override
  String get cancelLeaveConfirmBody =>
      'It will be withdrawn and no longer shown to your manager. You can request it again later.';

  @override
  String get keepRequest => 'Keep request';

  @override
  String get navTaskOperations => 'Task Operations';

  @override
  String tasksGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String tasksGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String tasksGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get tasksWelcomeSubtitle =>
      'List this week\'s tasks and sub-tasks for the team meeting.';

  @override
  String tasksWeekNumber(int number) {
    return 'Week $number';
  }

  @override
  String get tasksThisWeek => 'This week';

  @override
  String get tasksPickWeek => 'Choose a week';

  @override
  String get tasksAddTask => 'Add task';

  @override
  String get tasksEditTask => 'Edit task';

  @override
  String get tasksEmptyTitle => 'No tasks for this week';

  @override
  String get tasksEmptyBody =>
      'Add the projects you\'re working on this week and break them into sub-tasks.';

  @override
  String get tasksStatusAll => 'All';

  @override
  String get tasksStatusPlanned => 'Planned';

  @override
  String get tasksStatusInProgress => 'In progress';

  @override
  String get tasksStatusDone => 'Done';

  @override
  String get tasksStatusBlocked => 'Blocked';

  @override
  String get tasksPriorityLow => 'Low';

  @override
  String get tasksPriorityMedium => 'Medium';

  @override
  String get tasksPriorityHigh => 'High';

  @override
  String tasksPriorityLabel(String priority) {
    return 'Priority: $priority';
  }

  @override
  String get tasksFieldWeek => 'Week';

  @override
  String get tasksFieldTitle => 'Task / project';

  @override
  String get tasksFieldDescription => 'Details';

  @override
  String get tasksFieldCategory => 'Project / category';

  @override
  String get tasksFieldAssignees => 'Lead / team';

  @override
  String get tasksAssigneesHint => 'e.g. Lead: Samuel · Fikadu, Dawit';

  @override
  String get tasksFieldStatus => 'Status';

  @override
  String get tasksFieldPriority => 'Priority';

  @override
  String get tasksFieldPlannedHours => 'Planned hours';

  @override
  String get tasksFieldActualHours => 'Actual hours';

  @override
  String get tasksFieldRemarks => 'Remarks';

  @override
  String get tasksSubtasks => 'Sub-tasks';

  @override
  String get tasksAddSubtask => 'Add sub-task';

  @override
  String get tasksSubtaskHint => 'Type a sub-task and press Enter';

  @override
  String get tasksEditSubtask => 'Edit sub-task';

  @override
  String tasksSubtasksDone(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get tasksHoursInvalid => 'Use a number from 0 to 168';

  @override
  String get tasksTitleRequired => 'Enter a task title';

  @override
  String get tasksSaved => 'Task saved';

  @override
  String tasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks added',
      one: '1 task added',
    );
    return '$_temp0';
  }

  @override
  String get tasksDeleted => 'Task deleted';

  @override
  String get tasksUndo => 'Undo';

  @override
  String get tasksRestore => 'Restore';

  @override
  String get tasksRestored => 'Task restored';

  @override
  String get tasksDeleteConfirmTitle => 'Delete this task?';

  @override
  String get tasksDeleteConfirmBody =>
      'It will be removed from your sheet together with its sub-tasks. The deletion is kept in your activity log and can be undone.';

  @override
  String get tasksDeleteSubtaskConfirmTitle => 'Delete this sub-task?';

  @override
  String get tasksDuplicateNextWeek => 'Copy to next week';

  @override
  String get tasksCopiedNextWeek => 'Copied to next week';

  @override
  String get tasksCarryOver => 'Carry over unfinished tasks from last week';

  @override
  String get tasksCarryOverNone => 'Last week has no unfinished tasks.';

  @override
  String tasksCarryOverConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Copy $count unfinished tasks (with their open sub-tasks) from last week into this week?',
      one:
          'Copy 1 unfinished task (with its open sub-tasks) from last week into this week?',
    );
    return '$_temp0';
  }

  @override
  String get tasksCarryOverAction => 'Copy';

  @override
  String get tasksShowDeleted => 'Show deleted tasks';

  @override
  String get tasksActivityLog => 'Activity log';

  @override
  String get tasksLogSubtitle => 'Every change to this week\'s tasks.';

  @override
  String get tasksLogEmpty => 'No changes for this week yet.';

  @override
  String get tasksLogCreated => 'Added';

  @override
  String get tasksLogUpdated => 'Edited';

  @override
  String get tasksLogDeleted => 'Deleted';

  @override
  String get tasksLogRestored => 'Restored';

  @override
  String tasksLogSubtaskOf(String parent) {
    return 'Sub-task of $parent';
  }

  @override
  String get tasksLate => 'Late';

  @override
  String get tasksLateHint => 'Added after the week ended';

  @override
  String get tasksSummaryTasks => 'Tasks';

  @override
  String get tasksSummaryHours => 'Hours';

  @override
  String get tasksSearchHint => 'Search tasks';

  @override
  String get tasksMore => 'More options';

  @override
  String get tasksDeletedLabel => 'Deleted';

  @override
  String get tasksMyTasks => 'My tasks';

  @override
  String get tasksMyTeam => 'My team';

  @override
  String get tasksMeeting => 'Meeting';

  @override
  String get tasksMeetingReview => 'Meeting review';

  @override
  String get tasksMeetingOutcome => 'Outcome';

  @override
  String get tasksMeetingDone => 'Done';

  @override
  String get tasksMeetingPartial => 'Partial';

  @override
  String get tasksMeetingNotDone => 'Not done';

  @override
  String get tasksMeetingNotReviewed => 'Not reviewed';

  @override
  String get tasksReviewWeek => 'Review week';

  @override
  String get tasksEditReview => 'Edit review';

  @override
  String get tasksClearReview => 'Clear review';

  @override
  String get tasksGeneralNote => 'General note';

  @override
  String get tasksGeneralNoteHint =>
      'Feedback and next steps. The employee sees this.';

  @override
  String get tasksPrivateNote => 'Private note';

  @override
  String get tasksPrivateNoteHint => 'Only you and admins can see this.';

  @override
  String get tasksReviewSaved => 'Meeting review saved';

  @override
  String get tasksReviewCleared => 'Meeting review cleared';

  @override
  String get tasksReviewPickOutcome => 'Choose Done, Partial or Not done';

  @override
  String tasksReviewedBy(String name) {
    return 'Reviewed by $name';
  }

  @override
  String tasksSupervisorLine(String name) {
    return 'Supervisor: $name';
  }

  @override
  String tasksTeamReviewed(int reviewed, int total) {
    return '$reviewed of $total reviewed';
  }

  @override
  String get tasksTeamEmpty => 'No direct reports';

  @override
  String get tasksTeamNoTasks => 'No tasks this week';

  @override
  String get tasksTeamSheetEmpty => 'No tasks for this week yet.';

  @override
  String get tasksComposerHint => 'Add a task…';

  @override
  String get tasksComposerNextHint => 'Next task';

  @override
  String get tasksComposerSubtaskHint => 'Sub-task';

  @override
  String get tasksComposerKeys =>
      'Keyboard: Enter new line · Tab one level in · Shift+Tab back · Ctrl+Enter save';

  @override
  String get tasksComposerIndent => 'Sub-task';

  @override
  String get tasksComposerOutdent => 'Back';

  @override
  String get tasksComposerNewLine => 'New line';

  @override
  String get tasksComposerRemoveLine => 'Remove';

  @override
  String get tasksShowSubtasks => 'Show sub-tasks';

  @override
  String get tasksHideSubtasks => 'Hide sub-tasks';

  @override
  String tasksComposerSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count tasks',
      one: 'Save 1 task',
    );
    return '$_temp0';
  }

  @override
  String get tasksComposerEmptyBody =>
      'Type your first task in the list above. New line adds the next one, Sub-task moves it one level in (up to three levels).';

  @override
  String get tabToday => 'Today';

  @override
  String get tabWeek => 'Week';

  @override
  String get tabTimeOff => 'Time off';

  @override
  String get tabInbox => 'Inbox';

  @override
  String get tabMe => 'Me';

  @override
  String get more => 'More';
}
