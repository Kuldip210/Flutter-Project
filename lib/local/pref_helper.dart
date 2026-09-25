import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/planning/crop_planning.dart';
import '../models/planning/crop_task.dart';

class PrefHelper {
  static const _tokenKey = 'token';
  static const _userKey = 'user';
  static const _plansKey = 'offline_crop_plans';
  static const _tasksKey = 'offline_crop_tasks';
  static const _usersDbKey = 'offline_users_db';

  static Future<void> saveLoginData(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  // --- Local User Accounts Database ---
  static Future<List<Map<String, dynamic>>> getLocalUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersDbKey);
    if (raw == null || raw.isEmpty) {
      final defaultUsers = [
        {
          "id": 1,
          "username": "farmer",
          "password": "password123",
          "name": "Kisan Demo",
          "role": "farmer",
          "address": "Green Valley, Farm #42",
          "phone_no": "9876543210",
          "farm_name": "Sunrise Organic Farm",
          "farmer_registration_no": "FARM-2024-001",
        }
      ];
      await prefs.setString(_usersDbKey, jsonEncode(defaultUsers));
      return defaultUsers;
    }
    try {
      final List<dynamic> list = jsonDecode(raw);
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> findLocalUser(String username) async {
    final users = await getLocalUsers();
    final cleanUsername = username.trim().toLowerCase();
    for (final u in users) {
      if ((u['username'] ?? '').toString().trim().toLowerCase() == cleanUsername) {
        return u;
      }
    }
    return null;
  }

  static Future<bool> saveLocalUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getLocalUsers();
    final cleanUsername = (user['username'] ?? '').toString().trim().toLowerCase();

    // Remove any existing user with same username to update
    users.removeWhere((u) => (u['username'] ?? '').toString().trim().toLowerCase() == cleanUsername);

    final sanitized = Map<String, dynamic>.from(user);
    if (sanitized['id'] == null || sanitized['id'] == 0) {
      sanitized['id'] = DateTime.now().millisecondsSinceEpoch % 100000;
    }
    users.add(sanitized);

    await prefs.setString(_usersDbKey, jsonEncode(users));

    // Also seed initial plan/task for this user if no plans exist yet
    final existingPlans = await getLocalCropPlans();
    if (existingPlans.isEmpty) {
      final now = DateTime.now();
      final plan = CropPlanning(
        id: 1,
        userId: sanitized['id'] is int ? sanitized['id'] as int : 1,
        cropId: 1,
        startDate: now.toIso8601String().substring(0, 10),
        expectedHarvestDate: now.add(const Duration(days: 90)).toIso8601String().substring(0, 10),
        notes: "Season Crop Plan for ${sanitized['farm_name'] ?? 'My Farm'}",
        irrigationReminder: true,
        fertilizerReminder: true,
        cropName: "Wheat",
      );
      await saveLocalCropPlan(plan);
      await saveLocalTask(CropTask(
        id: 101,
        planningId: 1,
        taskType: "Land Preparation & Sowing",
        taskDate: now.toIso8601String().substring(0, 10),
        status: "completed",
        cropId: 1,
        cropName: "Wheat",
      ));
      await saveLocalTask(CropTask(
        id: 102,
        planningId: 1,
        taskType: "First Irrigation",
        taskDate: now.add(const Duration(days: 7)).toIso8601String().substring(0, 10),
        status: "pending",
        cropId: 1,
        cropName: "Wheat",
      ));
    }
    return true;
  }

  static Future<void> saveGuestSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, "offline_guest_farmer_token");
    await prefs.setString(_userKey, jsonEncode({
      "id": 999,
      "username": "guest_farmer",
      "name": "Guest Farmer",
      "role": "farmer",
    }));

    // Seed default plans if empty
    final existingPlans = await getLocalCropPlans();
    if (existingPlans.isEmpty) {
      final now = DateTime.now();
      final defaultPlan = CropPlanning(
        id: 1,
        userId: 999,
        cropId: 1,
        startDate: now.toIso8601String().substring(0, 10),
        expectedHarvestDate: now.add(const Duration(days: 90)).toIso8601String().substring(0, 10),
        notes: "Field Demo Plan (Offline Mode)",
        irrigationReminder: true,
        fertilizerReminder: true,
        cropName: "Wheat (Rabi Season)",
      );
      await saveLocalCropPlan(defaultPlan);

      // Seed starter tasks
      await saveLocalTask(CropTask(
        id: 101,
        planningId: 1,
        taskType: "Land Preparation & Sowing",
        taskDate: now.toIso8601String().substring(0, 10),
        status: "completed",
        cropId: 1,
        cropName: "Wheat",
      ));
      await saveLocalTask(CropTask(
        id: 102,
        planningId: 1,
        taskType: "First Irrigation",
        taskDate: now.add(const Duration(days: 7)).toIso8601String().substring(0, 10),
        status: "pending",
        cropId: 1,
        cropName: "Wheat",
      ));
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    return data != null ? jsonDecode(data) : null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // --- Local Offline Plans Storage ---
  static Future<List<CropPlanning>> getLocalCropPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_plansKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(raw);
      return list.map((item) => CropPlanning.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<CropPlanning> saveLocalCropPlan(CropPlanning plan) async {
    final prefs = await SharedPreferences.getInstance();
    final plans = await getLocalCropPlans();
    
    // Assign unique id if 0
    final int nextId = plan.id > 0 
        ? plan.id 
        : (plans.isEmpty ? 1 : plans.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1);

    final newPlan = CropPlanning(
      id: nextId,
      userId: plan.userId > 0 ? plan.userId : 999,
      cropId: plan.cropId,
      startDate: plan.startDate,
      expectedHarvestDate: plan.expectedHarvestDate,
      notes: plan.notes,
      irrigationReminder: plan.irrigationReminder,
      fertilizerReminder: plan.fertilizerReminder,
      cropName: plan.cropName,
    );

    plans.removeWhere((p) => p.id == newPlan.id);
    plans.insert(0, newPlan);

    await prefs.setString(_plansKey, jsonEncode(plans.map((p) => {
      'id': p.id,
      'user_id': p.userId,
      'crop_id': p.cropId,
      'start_date': p.startDate,
      'expected_harvest_date': p.expectedHarvestDate,
      'notes': p.notes,
      'irrigation_reminder': p.irrigationReminder,
      'fertilizer_reminder': p.fertilizerReminder,
      'crop_name': p.cropName,
    }).toList()));

    return newPlan;
  }

  static Future<void> deleteLocalCropPlan(int planId) async {
    final prefs = await SharedPreferences.getInstance();
    final plans = await getLocalCropPlans();
    plans.removeWhere((p) => p.id == planId);
    await prefs.setString(_plansKey, jsonEncode(plans.map((p) => {
      'id': p.id,
      'user_id': p.userId,
      'crop_id': p.cropId,
      'start_date': p.startDate,
      'expected_harvest_date': p.expectedHarvestDate,
      'notes': p.notes,
      'irrigation_reminder': p.irrigationReminder,
      'fertilizer_reminder': p.fertilizerReminder,
      'crop_name': p.cropName,
    }).toList()));

    // Also remove associated tasks
    final tasks = await _getAllLocalTasks();
    tasks.removeWhere((t) => t.planningId == planId);
    await prefs.setString(_tasksKey, jsonEncode(tasks.map((t) => {
      'id': t.id,
      'planning_id': t.planningId,
      'task_type': t.taskType,
      'task_date': t.taskDate,
      'status': t.status,
      'crop_id': t.cropId,
      'crop_name': t.cropName,
    }).toList()));
  }

  // --- Local Offline Tasks Storage ---
  static Future<List<CropTask>> _getAllLocalTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(raw);
      return list.map((item) => CropTask.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<CropTask>> getLocalTasks(int planningId) async {
    final all = await _getAllLocalTasks();
    return all.where((t) => t.planningId == planningId).toList();
  }

  static Future<CropTask> saveLocalTask(CropTask task) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await _getAllLocalTasks();

    final int nextId = task.id > 0
        ? task.id
        : (tasks.isEmpty ? 100 : tasks.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1);

    final newTask = CropTask(
      id: nextId,
      planningId: task.planningId,
      taskType: task.taskType,
      taskDate: task.taskDate,
      status: task.status,
      cropId: task.cropId,
      cropName: task.cropName,
    );

    tasks.removeWhere((t) => t.id == newTask.id);
    tasks.add(newTask);

    await prefs.setString(_tasksKey, jsonEncode(tasks.map((t) => {
      'id': t.id,
      'planning_id': t.planningId,
      'task_type': t.taskType,
      'task_date': t.taskDate,
      'status': t.status,
      'crop_id': t.cropId,
      'crop_name': t.cropName,
    }).toList()));

    return newTask;
  }

  static Future<void> updateLocalTaskStatus(int taskId, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await _getAllLocalTasks();
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final old = tasks[index];
      tasks[index] = CropTask(
        id: old.id,
        planningId: old.planningId,
        taskType: old.taskType,
        taskDate: old.taskDate,
        status: status,
        cropId: old.cropId,
        cropName: old.cropName,
      );
      await prefs.setString(_tasksKey, jsonEncode(tasks.map((t) => {
        'id': t.id,
        'planning_id': t.planningId,
        'task_type': t.taskType,
        'task_date': t.taskDate,
        'status': t.status,
        'crop_id': t.cropId,
        'crop_name': t.cropName,
      }).toList()));
    }
  }

  static Future<void> deleteLocalTask(int taskId) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await _getAllLocalTasks();
    tasks.removeWhere((t) => t.id == taskId);
    await prefs.setString(_tasksKey, jsonEncode(tasks.map((t) => {
      'id': t.id,
      'planning_id': t.planningId,
      'task_type': t.taskType,
      'task_date': t.taskDate,
      'status': t.status,
      'crop_id': t.cropId,
      'crop_name': t.cropName,
    }).toList()));
  }
}