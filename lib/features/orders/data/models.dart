import 'package:json_annotation/json_annotation.dart';
part 'models.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class Paging<T> {
  final List<T> items;
  final int total;
  Paging(this.items, this.total);

  factory Paging.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT) =>
      _$PagingFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) => _$PagingToJson(this, toJsonT);
}

@JsonSerializable()
class DispatchingOrder {
  final int dispatchingOrderID;
  final String? dispatchingOrderNumber;
  final String? customerNumber;
  final String? customerOrderNumber;
  final String? vehicleNumber;
  final String? dispatchingOrderDate;
  final bool? status;
  final double? progressPercentage;
  final int? totalPackages;
  final double? totalWeight;
  @JsonKey(defaultValue: [])
  final List<DispatchingProduct> products;

  DispatchingOrder({
    required this.dispatchingOrderID,
    this.dispatchingOrderNumber,
    this.customerNumber,
    this.customerOrderNumber,
    this.vehicleNumber,
    this.dispatchingOrderDate,
    this.status,
    this.progressPercentage,
    this.totalPackages,
    this.totalWeight,
    this.products = const [],
  });

  factory DispatchingOrder.fromJson(Map<String, dynamic> json) => _$DispatchingOrderFromJson(json);
  Map<String, dynamic> toJson() => _$DispatchingOrderToJson(this);
}

@JsonSerializable()
class DispatchingProduct {
  final int dispatchingProductID;
  final int dispatchingOrderID;
  final String? productNumber;
  final String? productName;
  final int? totalPackages;
  final int? totalUnits;
  final double? totalWeight;
  final String? barcode;

  DispatchingProduct({
    required this.dispatchingProductID,
    required this.dispatchingOrderID,
    this.productNumber,
    this.productName,
    this.totalPackages,
    this.totalUnits,
    this.totalWeight,
    this.barcode,
  });

  factory DispatchingProduct.fromJson(Map<String, dynamic> json) => _$DispatchingProductFromJson(json);
  Map<String, dynamic> toJson() => _$DispatchingProductToJson(this);
}