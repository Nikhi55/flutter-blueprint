import 'package:dio/dio.dart';
import 'package:flutter_blueprint_example/core/constants/api_constants.dart';
import 'package:flutter_blueprint_example/features/auth/data/models/auth_response_model.dart';
import 'package:flutter_blueprint_example/features/auth/data/models/login_request_model.dart';
import 'package:flutter_blueprint_example/features/auth/data/models/signup_request_model.dart';
import 'package:flutter_blueprint_example/features/auth/data/models/user_model.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_remote_data_source.g.dart';

@RestApi()
abstract class AuthRemoteDataSource {
  factory AuthRemoteDataSource(Dio dio, {String baseUrl}) =
      _AuthRemoteDataSource;

  @POST(ApiConstants.login)
  Future<AuthResponseModel> login(@Body() LoginRequestModel request);

  @POST(ApiConstants.signup)
  Future<AuthResponseModel> signup(@Body() SignupRequestModel request);

  @POST(ApiConstants.forgotPassword)
  Future<void> forgotPassword(@Body() Map<String, dynamic> request);

  @GET(ApiConstants.me)
  Future<UserModel> getCurrentUser();

  @POST(ApiConstants.logout)
  Future<void> logout();
}
