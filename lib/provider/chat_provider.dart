import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/body/message_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/chat_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/message_model.dart';
import 'package:sixvalley_vendor_app/data/repository/chat_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../utill/app_constants.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepo? chatRepo;
  ChatProvider({required this.chatRepo, required this.sharedPreferences});

  List<Chat>? _chatList;
  List<Chat>? get chatList => _chatList;
  List<Message>? _messageList;
  List<Message>? get messageList => _messageList;
  bool _isSendButtonActive = false;
  bool get isSendButtonActive => _isSendButtonActive;
  int _userTypeIndex = 0;
  int get userTypeIndex => _userTypeIndex;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isChat = false;
  bool get isChat => _isChat;
  BuildContext? _buildCtx;
  BuildContext? get buildCtx => _buildCtx;
  ChatModel? _chatModel;
  ChatModel? get chatModel => _chatModel;
  IO.Socket? socket;
  SharedPreferences sharedPreferences;
  int _chatUserId = 0;
  int get chatUserId => _chatUserId;

  // void socketConnect() {
  //   // Replace 'http://your_server_address' with the actual address of your server
  //   try{
  //
  //     socket = IO.io(AppConstants.socketUrl, <String, dynamic>{
  //       'transports': ['websocket'],
  //       'autoConnect': false,
  //     });
  //
  //     // Connect to the server
  //     socket!.connect();
  //
  //
  //     socket!.onConnect((data) {
  //       print('Socket connect');
  //     });
  //
  //     // Subscribe to the 'receiver-message-1' channel
  //     socket!.on('receiver-message-${sharedPreferences!.getString(AppConstants.token)}', (data) {
  //       print('Received message on channel receiver-message-1: $data');
  //       // Handle the received data as needed
  //     });
  //   }catch(e){
  //     print("Print Exaption $e");
  //   }
  //
  // }

  void isChatBoolValue(bool newValue) {
    _isChat = newValue;
    notifyListeners();
  }

  void isContextValue(BuildContext ctx) {
    _buildCtx = ctx;
  }



  void socketConnect() async {
    // Map<String, dynamic> map = {
    //   'auth': {'token': sharedPreferences!.getString(AppConstants.token), 'user_id':  sharedPreferences!.getString(AppConstants.userId)},
    // };
    // try {
    print(
        "Current User Id ${sharedPreferences!.getString(AppConstants.userId)}");
    IO.Socket socket = IO.io(
        AppConstants.socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .enableAutoConnect()
            .build());

    socket!.connect();

    socket!.onConnect((data) {
      print('Socket connect $data');
    });
    socket!.off(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) => {print(data)});
    socket!.on(
        'receiver-message-${sharedPreferences!.getString(AppConstants.userId)}',
        (data) {

          if(isChat == true){
            if (_chatUserId == data['id']) {
              print("Here is user Recieved : $data");
              data.containsKey('message') &&
                  data['message'].containsKey('id') &&
                  _messageList!.indexWhere(
                          (message) => message.id == data['message']['id']) ==
                      -1
                  ? _messageList!.insert(0, Message.fromJson(data['message']))
                  : null;
            }
          }else {
              if (_buildCtx != null) {
                getChatList(_buildCtx!, 1);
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

  Future<void> getChatList(BuildContext context, int offset,
      {bool reload = false}) async {
    if (reload) {
      _chatModel = null;
    }
    _isLoading = true;
    ApiResponse apiResponse = await chatRepo!
        .getChatList(_userTypeIndex == 0 ? 'customer' : 'delivery-man', offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      if (offset == 1) {
        _chatModel = null;
        _chatModel = ChatModel.fromJson(apiResponse.response!.data);
      } else {
        _chatModel!.totalSize =
            ChatModel.fromJson(apiResponse.response!.data).totalSize;
        _chatModel!.offset =
            ChatModel.fromJson(apiResponse.response!.data).offset;
        _chatModel!.chat!
            .addAll(ChatModel.fromJson(apiResponse.response!.data).chat!);
      }
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchedChatList(BuildContext context, String search) async {
    ApiResponse apiResponse = await chatRepo!
        .searchChat(_userTypeIndex == 0 ? 'customer' : 'delivery-man', search);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _chatModel = ChatModel(totalSize: 10, limit: '10', offset: '1', chat: []);
      apiResponse.response!.data.forEach((chat) {
        _chatModel!.chat!.add(Chat.fromJson(chat));
      });
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<void> getMessageList(int? id, int offset) async {
    _messageList = [];
    ApiResponse apiResponse = await chatRepo!.getMessageList(
        _userTypeIndex == 0 ? 'customer' : 'delivery-man', offset, id);
    _chatUserId = id!;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _messageList!
          .addAll(MessageModel.fromJson(apiResponse.response!.data).message!);
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<ApiResponse> sendMessage(
      MessageBody messageBody, BuildContext context) async {
    if (kDebugMode) {
      print('==message====>${messageBody.message}/ ${messageBody.userId}');
    }
    ApiResponse apiResponse = await chatRepo!.sendMessage(
        _userTypeIndex == 0 ? 'customer' : 'delivery-man', messageBody);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      getMessageList(messageBody.userId, 1);
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    _isSendButtonActive = false;
    notifyListeners();
    return apiResponse;
  }

  void toggleSendButtonActivity() {
    _isSendButtonActive = !_isSendButtonActive;
    notifyListeners();
  }

  void setUserTypeIndex(BuildContext context, int index) {
    _userTypeIndex = index;
    _chatModel = null;
    getChatList(context, 1);
    notifyListeners();
  }
}
