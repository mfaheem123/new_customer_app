/// Single source of truth for every route path in the app.
///
/// Use with GetX named navigation:
///   Get.toNamed(RouteNames.login);
///   Get.offAllNamed(RouteNames.dashboard);
abstract class RouteNames {
  // ---------------- Auth ----------------
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String signUpOtp = '/sign-up/otp';
  static const String forgotPassword = '/forgot-password';
  static const String forgotPasswordOtp = '/forgot-password/otp';
  static const String resetPassword = '/forgot-password/reset';
  static const String terms = '/terms';

  // ---------------- Dashboard ----------------
  static const String dashboard = '/dashboard';
  static const String homeDriver = '/dashboard/home-driver';
  static const String addHome = '/dashboard/add-home';
  static const String addWork = '/dashboard/add-work';
  static const String about = '/about';
  static const String pickup = '/pickup';

  // ---------------- Profile ----------------
  static const String profile = '/profile';
  static const String changePhone = '/profile/change-phone';
  static const String changePassword = '/profile/change-password';

  // ---------------- Trips ----------------
  static const String yourTrip = '/trips';
  static const String tripDetail = '/trips/detail';

  // ---------------- Booking / Ride ----------------
  static const String rideInfo = '/ride/info';
  static const String rideSearch = '/ride/search';
  static const String bookingConfirmation = '/ride/booking-confirmation';
  static const String driverDetail = '/ride/driver';
  static const String rideComplete = '/ride/complete';
  static const String thanks = '/ride/thanks';

  // ---------------- Rebooking ----------------
  static const String rebooking = '/rebooking';
  static const String rebookingConfirmation = '/rebooking/confirmation';
  static const String extras = '/rebooking/extras';
  static const String promo = '/rebooking/promo';

  // ---------------- Payment ----------------
  static const String payment = '/payment';
}
