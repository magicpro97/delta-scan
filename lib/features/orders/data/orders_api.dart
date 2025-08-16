import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import 'package:delta_scan/core/config.dart';
import 'package:delta_scan/core/dio_client.dart';
part 'orders_api.g.dart';

@RestApi(baseUrl: kBaseUrl)
abstract class OrdersApi {
  factory OrdersApi(Dio dio, {String baseUrl}) = _OrdersApi;

  @POST('/DispatchingOrders/GetPaging')
  Future<Map<String, dynamic>> getPagingRaw(@Body() Map<String, dynamic> body);

  @POST('/DispatchingOrders/GetById')
  Future<Map<String, dynamic>> getByIdRaw(@Body() Map<String, dynamic> body);

  @POST('/DispatchingProductsBarcode/Create')
  Future<HttpResponse<void>> createBarcodeRaw(@Body() Map<String, dynamic> body);

  static OrdersApi create() => OrdersApi(createDio(), baseUrl: kBaseUrl);
}