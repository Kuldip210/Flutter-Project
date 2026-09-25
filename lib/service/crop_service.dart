import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_agri_app/config.dart';
import 'package:smart_agri_app/local/pref_helper.dart';
import 'package:smart_agri_app/models/planning/crop.dart';
import 'package:smart_agri_app/models/planning/crop_planning.dart';
import 'package:smart_agri_app/models/planning/crop_task.dart';

class CropService {
  final Dio _dio;
  final String _authToken;
  static String get baseUrl => '${Config.baseUrl}/farmer';

  static final List<Crop> _fallbackCrops = [
    Crop(id: 1, name: 'Wheat', idealSeason: 'Rabi', durationDays: 120, idealSowingPeriod: 'Nov - Dec'),
    Crop(id: 2, name: 'Rice (Paddy)', idealSeason: 'Kharif', durationDays: 135, idealSowingPeriod: 'Jun - Jul'),
    Crop(id: 3, name: 'Tomato', idealSeason: 'Kharif / Rabi', durationDays: 90, idealSowingPeriod: 'Jul - Aug'),
    Crop(id: 4, name: 'Potato', idealSeason: 'Rabi', durationDays: 100, idealSowingPeriod: 'Oct - Nov'),
    Crop(id: 5, name: 'Maize (Corn)', idealSeason: 'Kharif', durationDays: 95, idealSowingPeriod: 'Jun - Jul'),
    Crop(id: 6, name: 'Cotton', idealSeason: 'Kharif', durationDays: 160, idealSowingPeriod: 'May - Jun'),
    Crop(id: 7, name: 'Soybean', idealSeason: 'Kharif', durationDays: 90, idealSowingPeriod: 'Jun - Jul'),
    Crop(id: 8, name: 'Mustard', idealSeason: 'Rabi', durationDays: 110, idealSowingPeriod: 'Oct - Nov'),
    Crop(id: 9, name: 'Onion', idealSeason: 'Rabi', durationDays: 120, idealSowingPeriod: 'Nov - Dec'),
    Crop(id: 10, name: 'Cabbage', idealSeason: 'Rabi', durationDays: 85, idealSowingPeriod: 'Sep - Oct'),
  ];

  CropService({required String authToken})
      : _authToken = authToken,
        _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        )) {
    _dio.options.baseUrl = baseUrl;
    _dio.options.headers = {
      'Authorization': 'Bearer $authToken',
      'Content-Type': 'application/json',
    };

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        responseBody: false,
        requestBody: false,
        requestHeader: false,
      ));
    }
  }

  bool get isOfflineMode => _authToken.startsWith("offline_") || _authToken.startsWith("local_auth_");

  Future<List<Crop>> getCropLibrary() async {
    if (isOfflineMode) return _fallbackCrops;
    try {
      final response = await _dio.get('/get_crop_list');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          List<dynamic> cropJson = data['data'];
          if (cropJson.isNotEmpty) {
            return cropJson.map((json) => Crop.fromJson(json)).toList();
          }
        }
      }
      return _fallbackCrops;
    } catch (_) {
      return _fallbackCrops;
    }
  }

  Future<CropPlanning> createCropPlanning(CropPlanning planning) async {
    if (isOfflineMode) {
      return await PrefHelper.saveLocalCropPlan(planning);
    }
    try {
      final response = await _dio.post(
        '/planning',
        data: planning.toJson(),
      );

      if (response.statusCode == 201) {
        final data = response.data;
        if (data['status'] == 'success') {
          return CropPlanning.fromJson(data['data']);
        }
      }
      return await PrefHelper.saveLocalCropPlan(planning);
    } catch (_) {
      // Offline fallback: save plan on device
      return await PrefHelper.saveLocalCropPlan(planning);
    }
  }

  Future<List<CropPlanning>> getCropPlannings() async {
    if (isOfflineMode) {
      return await PrefHelper.getLocalCropPlans();
    }
    try {
      final response = await _dio.get('/planning');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          List<dynamic> planningJson = data['data'];
          final list = planningJson.map((json) => CropPlanning.fromJson(json)).toList();
          if (list.isNotEmpty) return list;
        }
      }
      return await PrefHelper.getLocalCropPlans();
    } catch (_) {
      // Seamlessly fallback to locally stored plans
      return await PrefHelper.getLocalCropPlans();
    }
  }

  Future<bool> deleteCropPlanning(int planningId) async {
    await PrefHelper.deleteLocalCropPlan(planningId);
    if (!isOfflineMode) {
      try {
        await _dio.delete('/planning/$planningId');
      } catch (_) {}
    }
    return true;
  }

  Future<CropTask> createCropTask(int planningId, String taskType, String taskDate) async {
    final task = CropTask(
      id: 0,
      planningId: planningId,
      taskType: taskType,
      taskDate: taskDate,
      status: 'pending',
      cropId: 1,
      cropName: 'Crop',
    );

    if (isOfflineMode) {
      return await PrefHelper.saveLocalTask(task);
    }
    try {
      final response = await _dio.post(
        '/tasks',
        data: {
          'planning_id': planningId,
          'task_type': taskType,
          'task_date': taskDate,
        },
      );
      if (response.statusCode == 201) {
        final data = response.data;
        if (data['status'] == 'success') {
          return CropTask.fromJson(data['data']);
        }
      }
      return await PrefHelper.saveLocalTask(task);
    } catch (_) {
      return await PrefHelper.saveLocalTask(task);
    }
  }

  Future<List<CropTask>> getTaskByPlanningId(int planningId) async {
    if (isOfflineMode) {
      return await PrefHelper.getLocalTasks(planningId);
    }
    try {
      final response = await _dio.get('/tasks/$planningId/tasks');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          List<dynamic> taskJson = data['data'];
          final list = taskJson.map((json) => CropTask.fromJson(json)).toList();
          if (list.isNotEmpty) return list;
        }
      }
      return await PrefHelper.getLocalTasks(planningId);
    } catch (_) {
      return await PrefHelper.getLocalTasks(planningId);
    }
  }

  Future<CropTask> updateTaskStatus(int taskId, String status) async {
    await PrefHelper.updateLocalTaskStatus(taskId, status);
    if (!isOfflineMode) {
      try {
        await _dio.patch('/tasks/$taskId', data: {'status': status});
      } catch (_) {}
    }
    return CropTask(
      id: taskId,
      planningId: 1,
      taskType: 'Task',
      taskDate: '',
      status: status,
      cropId: 1,
      cropName: '',
    );
  }

  Future<bool> deleteTask(int taskId) async {
    await PrefHelper.deleteLocalTask(taskId);
    if (!isOfflineMode) {
      try {
        await _dio.delete('/tasks/$taskId');
      } catch (_) {}
    }
    return true;
  }
}
