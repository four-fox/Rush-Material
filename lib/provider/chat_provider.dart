import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/message_body.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/base/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/chat_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/message_model.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/message_socket.dart';
import 'package:flutter_sixvalley_ecommerce/data/repository/chat_repo.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_checker.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../utill/app_constants.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepo? chatRepo;
  ChatProvider({required this.chatRepo, required this.sharedPreferences});
  bool _isSendButtonActive = false;
  bool get isSendButtonActive => _isSendButtonActive;
  List<Chat>? _chatList;
  List<Chat>? get chatList => _chatList;
  bool _isSearching = false;
  bool get isSearching => _isSearching;
  File? _imageFile;
  File? get imageFile => _imageFile;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _userTypeIndex = 0;
  int get userTypeIndex => _userTypeIndex;
  int _chatUserId = 0;
  int get chatUserId => _chatUserId;
  ChatModel? chatModel;
  IO.Socket? socket;
  SharedPreferences sharedPreferences;
  MessageSocket? messageSocketModel;
  bool _isChat = false;
  bool get isChat => _isChat;
  BuildContext? _buildCtx;
  BuildContext? get buildCtx => _buildCtx;

  void isChatBoolValue(bool newValue) {
    _isChat = newValue;
    // notifyListeners();
  }

  void isContextValue(BuildContext ctx) {
    _buildCtx = ctx;
  }



  Future<void> getChatList(BuildContext context, int offset,
      {bool reload = true}) async {
    if (reload) {
      _chatList = [];
    }
    _isLoading = true;
    ApiResponse apiResponse = await chatRepo!
        .getChatList(_userTypeIndex == 0 ? 'seller' : 'delivery-man', offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _chatList = ChatModel.fromJson(apiResponse.response!.data).chat;
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchChat(BuildContext context, String search) async {
    _isLoading = true;
    _chatList = [];
    ApiResponse apiResponse = await chatRepo!
        .searchChat(_userTypeIndex == 0 ? 'seller' : 'delivery-man', search);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      chatModel = ChatModel(totalSize: 1, limit: '1', offset: '1', chat: []);
      apiResponse.response!.data.forEach((chat) {
        chatModel!.chat!.add(Chat.fromJson(chat));
      });
      _chatList = chatModel!.chat;
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
  }

  MessageModel? messageModel;
  Future<void> getMessageList(BuildContext context, int? id, int offset,
      {bool reload = true}) async {
    _chatUserId = id!;
    if (reload) {
      messageModel = null;
    }
    _isLoading = true;
    ApiResponse apiResponse = await chatRepo!.getMessageList(
        _userTypeIndex == 0 ? 'seller' : 'delivery-man', id, offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {

      if (offset == 1) {
        messageModel = null;
        messageModel = MessageModel.fromJson(apiResponse.response!.data);
      } else {
        messageModel!.totalSize =
            MessageModel.fromJson(apiResponse.response!.data).totalSize;
        messageModel!.offset =
            MessageModel.fromJson(apiResponse.response!.data).offset;
        messageModel!.message!
            .addAll(MessageModel.fromJson(apiResponse.response!.data).message!);
      }

    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<ApiResponse> sendMessage(
      MessageBody messageBody, BuildContext context) async {
    _isSendButtonActive = true;
    ApiResponse apiResponse = await chatRepo!.sendMessage(
        messageBody, _userTypeIndex == 0 ? 'seller' : 'delivery-man');
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      messageModel!.message!.add(Message.fromJson({
        "delivery_man_id":"${messageBody.id}",
        "message": "${messageBody.message}",
        "sent_by_delivery_man": null,
        "sent_by_admin": null,
        "sent_by_seller": null,
        "seen_by_delivery_man": 1,
        "user_id": "${sharedPreferences!.getString(AppConstants.userId)}",
        "seen_by_customer": 0,
        "sent_by_customer": 1,
        "updated_at": "${DateTime.now()}",
        "created_at": "${DateTime.now()}",
        "id": null,
        "receiver_id": "${sharedPreferences!.getString(AppConstants.userId)}"
      }));
      // getMessageList(Get.context!, messageBody.id, 1);
    } else {
      _isSendButtonActive = false;
      ApiChecker.checkApi(apiResponse);
    }
    _isSendButtonActive = false;
    notifyListeners();
    return apiResponse;
  }

  ///----Socket

  void socketConnect() async {
    print(
        "Current User Id ${sharedPreferences!.getString(AppConstants.userId)}");

    IO.Socket socket = IO.io(
        AppConstants.socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .enableForceNewConnection()
            .disableAutoConnect()
            .build());

    socket!.connect();

    socket!.onConnect((data) {
      print('Socket connect ');
    });

    socket!.off(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) => {print(data)});
    socket!.on(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) {

          if(_isChat == true){
            if (_chatUserId == data['id']) {
              data.containsKey('message') &&
                  messageModel!.message!.indexWhere(
                          (message) => message.id == data['message']['id']) ==
                      -1
                  ? messageModel!.message!.add(Message.fromJson(data['message']))
                  : null;
            }


          }else{
            if(_buildCtx != null){
              getChatList(_buildCtx!,1);
            }

          }

      notifyListeners();
    });

    socket!.onDisconnect((_) {
      print('disconnect');
    });

    socket!.onConnectError((data) {
      print('Connection Error: $data');
    });

    socket!.onError((error) {
      print('Socket Error: $error');
    });

    // } catch (e) {
    //   print("Print Exaption $e");
    // }

    // connectDisconnect();
  }

  soceketOff() async {
    print(sharedPreferences.getString(AppConstants.userId));
    socket!.off(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) => {});
  }

  void toggleSendButtonActivity() {
    _isSendButtonActive = !_isSendButtonActive;
    notifyListeners();
  }

  void setImage(File image) {
    _imageFile = image;
    _isSendButtonActive = true;
    notifyListeners();
  }

  void removeImage(String text) {
    _imageFile = null;
    text.isEmpty ? _isSendButtonActive = false : _isSendButtonActive = true;
    notifyListeners();
  }

  void toggleSearch() {
    _isSearching = !_isSearching;
    notifyListeners();
  }

  void setUserTypeIndex(BuildContext context, int index) {
    _userTypeIndex = index;
    getChatList(context, 1);
    notifyListeners();
  }
}
