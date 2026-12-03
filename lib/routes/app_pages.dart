import 'package:customer/routes/route_names.dart';
import 'package:customer/view/auth/forget_password.dart';
import 'package:customer/view/auth/forget_password_otp.dart';
import 'package:customer/view/auth/login.dart';
import 'package:customer/view/auth/reset_password.dart';
import 'package:customer/view/auth/sign_up.dart';
import 'package:customer/view/auth/signup_otpo_password.dart';
import 'package:customer/view/auth/spalsh.dart';
import 'package:customer/view/auth/trems.dart';
import 'package:customer/view/deshboard/about/aboutscreen.dart';
import 'package:customer/view/deshboard/add_home/add_home.dart';
import 'package:customer/view/deshboard/add_work/add_work.dart';
import 'package:customer/view/deshboard/dashboard.dart';
import 'package:customer/view/deshboard/home/homedriver.dart';
import 'package:customer/view/deshboard/pickup/pickup.dart';
import 'package:customer/view/payments/paymentscreen.dart';
import 'package:customer/view/profile/changepassword.dart';
import 'package:customer/view/profile/changephone_number.dart';
import 'package:customer/view/profile/profilescreen.dart';
import 'package:customer/view/reebook/extras.dart';
import 'package:customer/view/reebook/promoscreen.dart';
import 'package:customer/view/reebook/reebooking_confirmation_screen.dart';
import 'package:customer/view/reebook/reebookingscreen.dart';
import 'package:customer/view/rides/booking_confirmation_screen.dart';
import 'package:customer/view/rides/driver_detailscreen.dart';
import 'package:customer/view/rides/feedback_screen.dart';
import 'package:customer/view/rides/ride_info_screen.dart';
import 'package:customer/view/rides/ridecomplete.dart';
import 'package:customer/view/rides/ridesearchscreen.dart';
import 'package:customer/view/yourtrip/tripdetail.dart';
import 'package:customer/view/yourtrip/yourtrip.dart';
import 'package:get/get.dart';

/// Route table used by `GetMaterialApp(getPages: AppPages.pages)`.
class AppPages {
  AppPages._();

  static const String initial = RouteNames.splash;

  /// Shown when an unknown route is requested (e.g. a stale notification link).
  static final GetPage unknownRoute = GetPage(
    name: '/not-found',
    page: () => Splash_Screen(),
  );

  static final List<GetPage> pages = [
    // ---------------- Auth ----------------
    GetPage(name: RouteNames.splash, page: () => Splash_Screen()),
    GetPage(name: RouteNames.login, page: () => SigIn_Screen()),
    GetPage(name: RouteNames.signUp, page: () => SigUp_Screen()),
    GetPage(name: RouteNames.signUpOtp, page: () => SignupOtpoPassword()),
    GetPage(name: RouteNames.forgotPassword, page: () => forgotPassword()),
    GetPage(name: RouteNames.forgotPasswordOtp, page: () => ForgetPasswordOtp()),
    GetPage(name: RouteNames.resetPassword, page: () => ResetPasswordScreen()),
    GetPage(name: RouteNames.terms, page: () => TermsAndConditionsScreen()),

    // ---------------- Dashboard ----------------
    GetPage(name: RouteNames.dashboard, page: () => DeshBoard_Screen()),
    GetPage(name: RouteNames.homeDriver, page: () => HomeDriver()),
    GetPage(name: RouteNames.addHome, page: () => AddHomeScreen()),
    GetPage(name: RouteNames.addWork, page: () => AddWork_Screen()),
    GetPage(name: RouteNames.about, page: () => Aboutscreen()),
    GetPage(name: RouteNames.pickup, page: () => PickupScreen()),

    // ---------------- Profile ----------------
    GetPage(name: RouteNames.profile, page: () => ProfileScreen()),
    GetPage(name: RouteNames.changePhone, page: () => ChangPhoneNumber()),
    GetPage(name: RouteNames.changePassword, page: () => Changepassword()),

    // ---------------- Trips ----------------
    GetPage(name: RouteNames.yourTrip, page: () => Yourtrip()),
    GetPage(name: RouteNames.tripDetail, page: () => TripDetail()),

    // ---------------- Booking / Ride ----------------
    GetPage(name: RouteNames.rideInfo, page: () => RideInfoScreen()),
    GetPage(name: RouteNames.rideSearch, page: () => RideSearchScreen()),
    GetPage(
      name: RouteNames.bookingConfirmation,
      page: () => BookingConfirmationScreen(),
    ),
    GetPage(name: RouteNames.driverDetail, page: () => Driverdetailscreen()),
    GetPage(name: RouteNames.rideComplete, page: () => RideCompleteScreen()),
    GetPage(name: RouteNames.thanks, page: () => ThanksScreen()),

    // ---------------- Rebooking ----------------
    GetPage(name: RouteNames.rebooking, page: () => ReebookingScreen()),
    GetPage(
      name: RouteNames.rebookingConfirmation,
      page: () => ReeBookingConfirmationScreen(),
    ),
    GetPage(name: RouteNames.extras, page: () => ExtrasScreen()),
    GetPage(name: RouteNames.promo, page: () => PromoScreen()),

    // ---------------- Payment ----------------
    GetPage(name: RouteNames.payment, page: () => PaymentScreen()),
  ];
}
