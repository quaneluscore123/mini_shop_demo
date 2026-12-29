import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../../../../../data.dart';

@LazySingleton()
class DummyJsonApiClient extends RestApiClient {
  DummyJsonApiClient()
      : super(
          // Never retry silently: a retried POST could submit the same cart twice, and the shop
          // screens already let the user retry.
          dio: DioBuilder.createDio(
            options: BaseOptions(baseUrl: UrlConstants.dummyJsonBaseUrl),
            retryOnError: false,
          ),
          successResponseMapperType: SuccessResponseMapperType.jsonObject,
        );

  Future<T> requestObject<T extends Object>({
    required RestMethod method,
    required String path,
    required T Function(Map<String, Object?> json) fromJson,
    Map<String, Object?>? queryParameters,
    Object? body,
    Options? options,
  }) async {
    final result = await request<T, T>(
      method: method,
      path: path,
      queryParameters: queryParameters,
      body: body,
      options: options,
      decoder: (json) => fromJson(json as Map<String, Object?>),
    );
    if (result == null) {
      // The response is empty or is not a JSON object.
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }

    return result;
  }
}
