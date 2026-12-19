//AI

class AuthService {
  static String passengerName = 'Guest Passenger';

  static String phoneNumber = '';

  static bool isStudent = false;

  static bool isLoggedIn = false;

  static void login(String phone) {
    phoneNumber = phone;
    isLoggedIn = true;
  }

  static void continueAsGuest() {
    passengerName = 'Guest Passenger';
    phoneNumber = '';
    isLoggedIn = true;
  }

  static void logout() {
    passengerName = 'Guest Passenger';
    phoneNumber = '';
    isLoggedIn = false;
    isStudent = false;
  }
}