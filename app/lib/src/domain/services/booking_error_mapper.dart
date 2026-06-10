import '../../core/constants/app_strings.dart';
import '../exceptions/api_exception.dart';

class BookingErrorMapper {
  const BookingErrorMapper._();

  static String messageFor(ApiException error) {
    if (error.statusCode == 409) {
      return AppStrings.bookingConflictMessage;
    }
    return error.message;
  }
}
