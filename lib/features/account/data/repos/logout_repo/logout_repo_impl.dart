import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/constants/end_points.dart';
import '../../../../../core/data/models/basic_model.dart';
import '../../../../../core/data/models/localized_text_model.dart';
import '../../../../../core/databases/api/dio_consumer.dart';
import '../../../../../core/databases/cache/secure_storage_helper.dart';
import '../../../../../core/databases/cache/user_data_manager.dart';
import '../../../../../core/state_management/network_connection_cubit/network_connection_cubit.dart';
import 'logout_repo.dart';
import 'logout_response.dart';

class LogoutRepoImpl implements LogoutRepo {
  final DioConsumer dioConsumer;
  final SecureStorageHelper secureStorageHelper;
  final NetworkConnectionCubit networkCubit;
  final UserDataManager userDataManager;

  LogoutRepoImpl({
    required this.dioConsumer,
    required this.secureStorageHelper,
    required this.networkCubit,
    required this.userDataManager,
  });

  @override
  Future<BasicModel> logout() async {
    BasicModel failure(String message) => BasicModel(
      status: false,
      message: LocalizedText(ar: message, en: message),
    );

    try {
      final token = (await secureStorageHelper.getToken())?.trim();
      if (token != null && token.isNotEmpty) {
        if (!await networkCubit.networkInfo.isConnected) {
          return failure(AppStrings.noInternetConnection.tr());
        }
        // Keep the status code, including 401, instead of just the body.
        final response = await dioConsumer.dio.post<dynamic>(
          EndPoints.logout,
          options: Options(
            headers: {
              ...dioConsumer.defaultHeaders,
              Params.authorization: "${Params.bearer} $token",
            },
            followRedirects: false,
            validateStatus: (code) =>
                code != null && ((code >= 200 && code < 300) || code == 401),
          ),
        );
        if (!sessionEnded(response.statusCode, response.data)) {
          final body = response.data;
          if (body is Map && body['message'] is Map<String, dynamic>) {
            return BasicModel(
              status: false,
              message: LocalizedText.fromJson(body['message']),
            );
          }
          return failure(AppStrings.serverConnectionFailed.tr());
        }
      }

      await secureStorageHelper.deleteToken();
      await userDataManager.clearAllUserData();
      return BasicModel(
        status: true,
        message: LocalizedText(
          ar: 'تم تسجيل الخروج بنجاح',
          en: 'Signed out successfully',
        ),
      );
    } on DioException {
      return failure(AppStrings.serverConnectionFailed.tr());
    } catch (_) {
      return failure(AppStrings.unexpectedError.tr());
    }
  }
}
