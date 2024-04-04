import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_delivery_boy/data/api/api_checker.dart';
import 'package:sixvalley_delivery_boy/data/model/response/chat_model.dart';
import 'package:sixvalley_delivery_boy/data/model/response/message_model.dart';
import 'package:sixvalley_delivery_boy/data/repository/chat_repo.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../utill/app_constants.dart';

class ChatController extends GetxController implements GetxService {
  final ChatRepo chatRepo;
  ChatController({required this.chatRepo, required this.sharedPreferences});

  List<bool>? _showDate;
  List<XFile>? _imageFiles;
  bool _isSendButtonActive = false;
  final bool _isSeen = false;
  final bool _isSend = true;
  final bool _isMe = false;
  bool _isLoading = false;
  bool _isSending = false;
  bool get isSending => _isSending;
  List<XFile>? _chatImage = [];
  int? _pageSize;
  int? _offset;
  List<Chat> _chats = [];
  ChatModel? _conversationModel;
  MessageModel? _messageModel;

  bool get isLoading => _isLoading;
  List<bool>? get showDate => _showDate;
  List<XFile>? get imageFiles => _imageFiles;
  bool get isSendButtonActive => _isSendButtonActive;
  bool get isSeen => _isSeen;
  bool get isSend => _isSend;
  bool get isMe => _isMe;
  int? get pageSize => _pageSize;
  int? get offset => _offset;
  List<XFile>? get chatImage => _chatImage;
  List<Chat> get chats => _chats;
  ChatModel? get conversationModel => _conversationModel;
  MessageModel? get messageModel => _messageModel;

  int _userTypeIndex = 0;
  int get userTypeIndex => _userTypeIndex;
  SharedPreferences sharedPreferences;
  IO.Socket? socket;
  RxBool isConnectSocket = false.obs;

  bool _isChat = false;
  bool get isChat => _isChat;
  BuildContext? _buildCtx;
  BuildContext? get buildCtx => _buildCtx;

  RxInt senderUserId = 0.obs;
  void isChatBoolValue(bool newValue) {
    _isChat = newValue;
    // notifyListeners();
  }

  void isContextValue(BuildContext ctx) {
    _buildCtx = ctx;
    // notifyListeners();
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
      isConnectSocket.value = true;
    });

    socket!.off(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) => {print(data)});
    socket!.on(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) {
      if (_isChat == true) {
        if (senderUserId.value == data['id']) {
          data.containsKey('message') &&
                  messageModel!.message!.indexWhere(
                          (message) => message.id == data['message']['id']) ==
                      -1
              ? messageModel!.message!
                  .insert(0, Message.fromJson(data['message']))
              : null;
        }
      } else {
        getConversationList(1);
      }

      print("DeliveryBoy Messaged Recived : $data");

      update();
    });

    socket!.onDisconnect((_) {
      isConnectSocket.value = true;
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

  Future<void> getConversationList(int offset) async {
    _isLoading = true;
    _chats = [];
    Response response = await chatRepo.getConversationList(
        offset,
        _userTypeIndex == 0
            ? 'seller'
            : _userTypeIndex == 1
                ? 'customer'
                : 'admin');
    if (response.statusCode == 200) {
      if (offset == 1) {
        _conversationModel = ChatModel.fromJson(response.body);
        _chats.addAll(ChatModel.fromJson(response.body).chat!);
      } else {
        _conversationModel!.totalSize =
            ChatModel.fromJson(response.body).totalSize;
        _conversationModel!.offset = ChatModel.fromJson(response.body).offset;
        _conversationModel!.chat!
            .addAll(ChatModel.fromJson(response.body).chat!);
      }
    } else {
      ApiChecker.checkApi(response);
    }
    _isLoading = false;
    update();
  }

  Future<void> searchConversationList(String searchChat) async {
    _isLoading = true;
    _chats = [];
    Response response = await chatRepo.searchChatList(
        _userTypeIndex == 0
            ? 'seller'
            : _userTypeIndex == 1
                ? 'customer'
                : 'admin',
        searchChat);
    if (response.statusCode == 200) {
      _conversationModel =
          ChatModel(totalSize: 1, limit: '1', offset: '1', chat: []);
      response.body.forEach((chat) {
        _conversationModel!.chat!.add(Chat.fromJson(chat));
      });
    } else {
      ApiChecker.checkApi(response);
    }
    _isLoading = false;
    update();
  }

  void removeSearchMode() {}

  Future<void> getMessages(int offset, int? userId,
      {bool firstLoad = true}) async {
    senderUserId.value = userId!;
    String userType = 'admin';
    if (userId == 0) {
      userType = 'admin';
    } else {
      userType = _userTypeIndex == 0
          ? 'seller'
          : _userTypeIndex == 1
              ? "customer"
              : "admin";
    }

    _isLoading = true;
    Response _response =
        await chatRepo.getMessagesList(offset, userType, userId);
    if (_response.body != {} && _response.statusCode == 200) {
      if (offset == 1) {
        _messageModel = MessageModel.fromJson(_response.body);
      } else {
        _messageModel!.totalSize =
            MessageModel.fromJson(_response.body).totalSize;
        _messageModel!.offset = MessageModel.fromJson(_response.body).offset;
        _messageModel!.message!
            .addAll(MessageModel.fromJson(_response.body).message!);
      }
    } else {
      ApiChecker.checkApi(_response);
    }
    _isLoading = false;
    update();
  }

  void pickImage(bool isRemove) async {
    final ImagePicker _picker = ImagePicker();
    if (isRemove) {
      _imageFiles = [];
      _chatImage = [];
    } else {
      _imageFiles = await _picker.pickMultiImage(imageQuality: 30);
      if (_imageFiles != null) {
        _chatImage = imageFiles;
        _isSendButtonActive = true;
      }
    }
    update();
  }

  void removeImage(int index) {
    chatImage!.removeAt(index);
    update();
  }

  void toggleSendButtonActivity() {
    _isSendButtonActive = !_isSendButtonActive;
    update();
  }

  Future<Response> sendMessage(String message, int userId) async {
    String userType = 'admin';
    if (userId == 0) {
      userType = 'admin';
    } else {
      userType = _userTypeIndex == 0
          ? 'seller'
          : _userTypeIndex == 1
              ? "customer"
              : "admin";
    }
    _isSending = true;
    update();
    Response _response = await chatRepo.sendMessage(message, userId, userType);
    if (_response.statusCode == 200) {
      _isSendButtonActive = false;
      _isSending = false;
      // getMessages(1, userId);
    }
    update();
    return _response;
  }

  void setUserTypeIndex(int index) {
    _userTypeIndex = index;
    getConversationList(1);
    update();
  }
}
