import 'package:flutter/material.dart';
import '../features/auth/presentation/pages/splash_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/terms_page.dart';
import '../features/home/presentation/pages/dashboard_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/profile/presentation/pages/personal_info_page.dart';
import '../features/profile/presentation/pages/saved_addresses_page.dart';
import '../features/profile/presentation/pages/bookings_history_page.dart';
import '../features/chat/presentation/pages/chat_page.dart';
import '../features/home/presentation/pages/notifications_page.dart';
import '../features/booking/presentation/pages/map_booking_details_page.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../map_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case '/forgot-password':
        return MaterialPageRoute(builder: (_) => const ForgotPasswordPage());
      case '/terms':
        return MaterialPageRoute(builder: (_) => const TermsPage());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const DashboardPage());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case '/personal-info':
        return MaterialPageRoute(builder: (_) => const PersonalInfoPage());
      case '/saved-addresses':
        return MaterialPageRoute(builder: (_) => const SavedAddressesPage());
      case '/bookings-history':
        return MaterialPageRoute(builder: (_) => const BookingsHistoryPage());
      case '/chat':
        return MaterialPageRoute(builder: (_) => const ChatPage());
      case '/notifications':
        return MaterialPageRoute(builder: (_) => const NotificationsPage());
      case '/map':
        return MaterialPageRoute(builder: (_) => const MapScreen());
      case '/map-booking-details':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => MapBookingDetailsPage(
            pickupAddress: args['pickupAddress'] as String,
            pickupLatLng: args['pickupLatLng'] as LatLng,
            dropoffAddress: args['dropoffAddress'] as String,
            dropoffLatLng: args['dropoffLatLng'] as LatLng,
            distanceKm: args['distanceKm'] as double,
            durationMinutes: args['durationMinutes'] as int,
            bookingScheduleType: args['bookingScheduleType'] as String?,
            scheduledDateText: args['scheduledDateText'] as String?,
            scheduledHourText: args['scheduledHourText'] as String?,
            scheduledMinuteText: args['scheduledMinuteText'] as String?,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}