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
}
