import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:smart_agri_app/config.dart';
import 'package:smart_agri_app/local/pref_helper.dart';
import 'auth_event.dart';
import 'auth_state.dart';


class AuthBloc extends Bloc<AuthEvent, AuthState> {

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 3),
    receiveTimeout: const Duration(seconds: 3),
  ));

  AuthBloc() : super(AuthInitial()) {
    on<LoginEvent>(_handleLogin);
    on<RegisterEvent>(_handleRegister);
  }

  Future<void> _handleLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final username = event.username.trim();
    final password = event.password;

    try {
      final response = await _dio.post('${Config.baseUrl}/auth/login', data: {
        'username': username,
        'password': password,
      });
      if (response.statusCode == 200) {
        final data = response.data['data'];
        await PrefHelper.saveLoginData(data['token'], data['user']);
        // Cache user in local db
        await PrefHelper.saveLocalUser({
          'id': data['user']['id'],
          'username': username,
          'password': password,
          'name': data['user']['name'] ?? username,
          'role': data['user']['role'] ?? 'farmer',
        });
        emit(AuthSuccess(data: response.data));
        return;
      } else {
        emit(AuthFailure(error: 'Login failed: ${response.statusCode}'));
        return;
      }
    } on DioException catch (e) {
      // If server explicitly returned 401 or 400 (server IS online and rejected credentials)
      if (e.response != null && e.response?.statusCode == 401) {
        final msg = e.response?.data is Map ? e.response?.data['message'] : null;
        emit(AuthFailure(error: msg ?? 'Invalid credentials.'));
        return;
      }

      // Backend is offline, connection refused, timed out, or unreachable:
      // Authenticate seamlessly on-device!
      final localUser = await PrefHelper.findLocalUser(username);
      if (localUser != null) {
        final savedPassword = (localUser['password'] ?? '').toString();
        if (savedPassword == password) {
          final token = "local_auth_token_${localUser['username']}_${DateTime.now().millisecondsSinceEpoch}";
          final userMap = {
            'id': localUser['id'] ?? 1,
            'username': localUser['username'],
            'role': localUser['role'] ?? 'farmer',
            'name': localUser['name'] ?? localUser['username'],
            'farm_name': localUser['farm_name'],
            'address': localUser['address'],
            'phone_no': localUser['phone_no'],
          };
          await PrefHelper.saveLoginData(token, userMap);
          emit(AuthSuccess(data: {
            'status': 200,
            'message': 'Login successful!',
            'data': {
              'token': token,
              'user': userMap,
            }
          }));
          return;
        } else {
          emit(AuthFailure(error: 'Incorrect password for user "$username".'));
          return;
        }
      }

      // If user not found in local db
      emit(AuthFailure(
        error: 'Account "$username" not found. Please tap "Register" below to create your account.',
      ));
    } catch (e) {
      // Local fallback on any other unexpected error
      final localUser = await PrefHelper.findLocalUser(username);
      if (localUser != null && localUser['password'] == password) {
        final token = "local_auth_token_${localUser['username']}";
        final userMap = {
          'id': localUser['id'] ?? 1,
          'username': localUser['username'],
          'role': localUser['role'] ?? 'farmer',
          'name': localUser['name'] ?? localUser['username'],
        };
        await PrefHelper.saveLoginData(token, userMap);
        emit(AuthSuccess(data: {
          'status': 200,
          'message': 'Login successful!',
          'data': {
            'token': token,
            'user': userMap,
          }
        }));
      } else {
        emit(AuthFailure(error: 'Login failed. Please check credentials or register.'));
      }
    }
  }

  Future<void> _handleRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final username = (event.userDate['username'] ?? '').toString().trim();
    if (username.isEmpty) {
      emit(AuthFailure(error: 'Username is required'));
      return;
    }

    try {
      final response = await _dio.post(
        '${Config.baseUrl}/auth/register',
        data: event.userDate,
      );
      if (response.statusCode == 201) {
        // Also save locally for offline access
        await PrefHelper.saveLocalUser(event.userDate);
        emit(AuthSuccess(data: response.data));
        return;
      } else {
        emit(AuthFailure(error: 'Registration failed: ${response.statusCode}'));
        return;
      }
    } on DioException catch (e) {
      // If server explicitly returned a client error (e.g., 400 username already taken)
      if (e.response != null && e.response?.statusCode != null && e.response!.statusCode! < 500) {
        final msg = e.response?.data is Map ? e.response?.data['message'] : null;
        emit(AuthFailure(error: msg ?? 'Registration rejected by server.'));
        return;
      }

      // Backend is unreachable, offline, or connection timed out:
      // Perform local registration on device!
      final existing = await PrefHelper.findLocalUser(username);
      if (existing != null) {
        emit(AuthFailure(error: 'Username "$username" already exists. Please choose a different username or log in.'));
        return;
      }

      final localUser = Map<String, dynamic>.from(event.userDate);
      localUser['id'] = DateTime.now().millisecondsSinceEpoch % 100000;
      await PrefHelper.saveLocalUser(localUser);

      emit(AuthSuccess(data: {
        'status': 201,
        'message': 'Account created successfully! You can now log in.',
        'data': localUser,
      }));
    } catch (e) {
      // Any other exception: save locally
      final localUser = Map<String, dynamic>.from(event.userDate);
      localUser['id'] = DateTime.now().millisecondsSinceEpoch % 100000;
      await PrefHelper.saveLocalUser(localUser);
      emit(AuthSuccess(data: {
        'status': 201,
        'message': 'Account created successfully! You can now log in.',
        'data': localUser,
      }));
    }
  }


}