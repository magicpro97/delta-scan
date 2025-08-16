// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'orders_api.dart';

class _OrdersApi implements OrdersApi {
  _OrdersApi(this._dio, {this.baseUrl}) {
    baseUrl ??= kBaseUrl;
  }

  final Dio _dio;
  String? baseUrl;

  @override
  Future<Map<String, dynamic>> getPagingRaw(body) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = body;
    final _result = await _dio.fetch<Map<String, dynamic>>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(_dio.options, '/DispatchingOrders/GetPaging', queryParameters: queryParameters, data: _data)
          .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl),
    );
    return _result.data ?? <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> getByIdRaw(body) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = body;
    final _result = await _dio.fetch<Map<String, dynamic>>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(_dio.options, '/DispatchingOrders/GetById', queryParameters: queryParameters, data: _data)
          .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl),
    );
    return _result.data ?? <String, dynamic>{};
  }

  @override
  Future<HttpResponse<void>> createBarcodeRaw(body) async {
    const _extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final _headers = <String, dynamic>{};
    final _data = body;
    final _result = await _dio.fetch<void>(
      Options(method: 'POST', headers: _headers, extra: _extra)
          .compose(_dio.options, '/DispatchingProductsBarcode/Create', queryParameters: queryParameters, data: _data)
          .copyWith(baseUrl: baseUrl ?? _dio.options.baseUrl),
    );
    final value = _result.data;
    return HttpResponse(value, _result);
  }
}