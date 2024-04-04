// To parse this JSON data, do
//
//     final messageSocket = messageSocketFromJson(jsonString);

import 'dart:convert';

MessageSocket messageSocketFromJson(String str) => MessageSocket.fromJson(json.decode(str));

String messageSocketToJson(MessageSocket data) => json.encode(data.toJson());

class MessageSocket {
  Data? data;
  dynamic socket;

  MessageSocket({
    this.data,
    this.socket,
  });

  factory MessageSocket.fromJson(Map<String, dynamic> json) => MessageSocket(
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
    socket: json["socket"],
  );

  Map<String, dynamic> toJson() => {
    "data": data?.toJson(),
    "socket": socket,
  };
}

class Data {
  int? userId;
  String? message;
  int? sentByCustomer;
  int? seenByCustomer;
  int? deliveryManId;
  int? seenByDeliveryMan;
  DateTime? updatedAt;
  DateTime? createdAt;
  int? id;
  int? receiverId;
  int? sellerId;
  int? sentBySeller;
  int? seenBySeller;
  int? shopId;

  Data({
    this.userId,
    this.message,
    this.sentByCustomer,
    this.seenByCustomer,
    this.deliveryManId,
    this.seenByDeliveryMan,
    this.updatedAt,
    this.createdAt,
    this.id,
    this.receiverId,
    this.sellerId,
    this.sentBySeller,
    this.seenBySeller,
    this.shopId,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    userId: json["user_id"],
    message: json["message"],
    sentByCustomer: json["sent_by_customer"],
    seenByCustomer: json["seen_by_customer"],
    deliveryManId: json["delivery_man_id"],
    seenByDeliveryMan: json["seen_by_delivery_man"],
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    id: json["id"],
    receiverId: json["receiver_id"],
    sellerId: json["seller_id"],
    sentBySeller: json["sent_by_seller"],
    seenBySeller: json["seen_by_seller"],
    shopId: json["shop_id"],
  );

  Map<String, dynamic> toJson() => {
    "user_id": userId,
    "message": message,
    "sent_by_customer": sentByCustomer,
    "seen_by_customer": seenByCustomer,
    "delivery_man_id": deliveryManId,
    "seen_by_delivery_man": seenByDeliveryMan,
    "updated_at": updatedAt?.toIso8601String(),
    "created_at": createdAt?.toIso8601String(),
    "id": id,
    "receiver_id": receiverId,
    "seller_id": sellerId,
    "sent_by_seller": sentBySeller,
    "seen_by_seller": seenBySeller,
    "shop_id": shopId,

  };
}
