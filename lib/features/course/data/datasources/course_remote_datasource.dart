import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/conectivity_service.dart';
import '../models/course_model.dart';
import 'course_datasource.dart';

class CourseRemoteDataSource implements CourseDataSource {
  CourseRemoteDataSource(this._dio, this._connectivity);

  final Dio _dio;
  final ConnectivityService _connectivity;

  @override
  Future<List<CourseModel>> fetchCourses() async {
    await _ensureOnline();
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.courses);
    final body = response.data;
    if (body == null) throw const ParsingFailure();

    return (body['data'] as List<dynamic>)
        .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CourseModel> fetchCourseDetail(String id) async {
    await _ensureOnline();
    final response =
        await _dio.get<Map<String, dynamic>>(ApiConstants.courseDetail(id));
    final body = response.data;
    if (body == null) throw const ParsingFailure();

    return CourseModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> _ensureOnline() async {
    if (!await _connectivity.isOnline()) throw const NetworkFailure();
  }
}