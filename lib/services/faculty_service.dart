import 'dart:io';

import 'package:dio/dio.dart';
import 'package:oth_app/models/faculty.dart';

class FacultyService {
  Dio _dio;

  FacultyService() {
    _dio = Dio();

    _dio.options = BaseOptions(
      baseUrl: "https://im-vm-031.oth-regensburg.de/v1",
      contentType: ContentType.json.toString(),
      responseType: ResponseType.json,
      connectTimeout: 5000,
      receiveTimeout: 5000,
    );
  }

  Future<List<Faculty>> getAllFaculties() async {
    Response res = await _dio.get("/faculty");
    final data = res.data;

    assert(data is List);

    return data.map<List<Faculty>>((faculty) => Faculty.fromJson(faculty)).toList();
  }

  Future<Faculty> getFacultyById(String id) async {
    Response res = await _dio.get("/faculty/" + id);
    final data = res.data;
    return Faculty.fromJson(data);
  }

}
