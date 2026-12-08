class ApiConstants {
  const ApiConstants._();

  /// Placeholder. Ganti dengan base URL API sebenarnya saat migrasi dari mock.
  static const String baseUrl = 'https://api.example.com/v1';

  static const String courses = '/courses';
  static String courseDetail(String id) => '/courses/$id';
}