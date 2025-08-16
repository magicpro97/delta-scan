// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

Paging<T> _$PagingFromJson<T>(Map<String, dynamic> json, T Function(Object? json) fromJsonT) =>
    Paging<T>(
      (json['items'] as List<dynamic>).map(fromJsonT).toList(),
      (json['total'] as num).toInt(),
    );

Map<String, dynamic> _$PagingToJson<T>(Paging<T> instance, Object? Function(T value) toJsonT) => <String, dynamic>{
      'items': instance.items.map(toJsonT).toList(),
      'total': instance.total,
    };

DispatchingOrder _$DispatchingOrderFromJson(Map<String, dynamic> json) => DispatchingOrder(
      dispatchingOrderID: (json['dispatchingOrderID'] as num).toInt(),
      dispatchingOrderNumber: json['dispatchingOrderNumber'] as String?,
      customerNumber: json['customerNumber'] as String?,
      customerOrderNumber: json['customerOrderNumber'] as String?,
      vehicleNumber: json['vehicleNumber'] as String?,
      dispatchingOrderDate: json['dispatchingOrderDate'] as String?,
      status: json['status'] as bool?,
      progressPercentage: (json['progressPercentage'] as num?)?.toDouble(),
      totalPackages: (json['totalPackages'] as num?)?.toInt(),
      totalWeight: (json['totalWeight'] as num?)?.toDouble(),
      products: (json['products'] as List<dynamic>?)?.map((e) => DispatchingProduct.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
    );

Map<String, dynamic> _$DispatchingOrderToJson(DispatchingOrder instance) => <String, dynamic>{
      'dispatchingOrderID': instance.dispatchingOrderID,
      'dispatchingOrderNumber': instance.dispatchingOrderNumber,
      'customerNumber': instance.customerNumber,
      'customerOrderNumber': instance.customerOrderNumber,
      'vehicleNumber': instance.vehicleNumber,
      'dispatchingOrderDate': instance.dispatchingOrderDate,
      'status': instance.status,
      'progressPercentage': instance.progressPercentage,
      'totalPackages': instance.totalPackages,
      'totalWeight': instance.totalWeight,
      'products': instance.products.map((e) => e.toJson()).toList(),
    };

DispatchingProduct _$DispatchingProductFromJson(Map<String, dynamic> json) => DispatchingProduct(
      dispatchingProductID: (json['dispatchingProductID'] as num).toInt(),
      dispatchingOrderID: (json['dispatchingOrderID'] as num).toInt(),
      productNumber: json['productNumber'] as String?,
      productName: json['productName'] as String?,
      totalPackages: (json['totalPackages'] as num?)?.toInt(),
      totalUnits: (json['totalUnits'] as num?)?.toInt(),
      totalWeight: (json['totalWeight'] as num?)?.toDouble(),
      barcode: json['barcode'] as String?,
    );

Map<String, dynamic> _$DispatchingProductToJson(DispatchingProduct instance) => <String, dynamic>{
      'dispatchingProductID': instance.dispatchingProductID,
      'dispatchingOrderID': instance.dispatchingOrderID,
      'productNumber': instance.productNumber,
      'productName': instance.productName,
      'totalPackages': instance.totalPackages,
      'totalUnits': instance.totalUnits,
      'totalWeight': instance.totalWeight,
      'barcode': instance.barcode,
    };