import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/chat_history_page.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/event_utils.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';

import '../../../../common/foodbuyer_colors.dart';
import '../../../../services/address.dart';
import '../../../mine_modules/sub_account_managerment_page.dart';

class ChatInformationDetailPage extends StatefulWidget {

  String charRoom;
  ChatInformationDetailPage(this.charRoom,{Key? key}) : super(key: key);

  @override
  State<ChatInformationDetailPage> createState() => _ChatInformationDetailPageState();
}

class _ChatInformationDetailPageState extends State<ChatInformationDetailPage> {


  ChatInfomationDetailModel? _detailModel;

  requestWithDetail()async{
    var params = {
      'room_key':widget.charRoom,
    };
    var json = await DioManager().kkRequest(Address.chatRoom,bodyParams: params);
    ChatInfomationDetailModel model = ChatInfomationDetailModel.fromJson(json);
    _detailModel = model;
    setState(() {

    });
  }

  /// 鎖定聊天室
  requestDataWithLockRoom(var room_key)async{
    var params = {
      'room_key': room_key,
    };
    var json =
    await DioManager().kkRequest(Address.chatLock, bodyParams: params);
    if(json['code'] ==200){
      BotToast.showText(text: '鎖定成功');
    }else{
      BotToast.showText(text: json['message']);
    }

    EventBusUtil.fire('refreshLock');
    requestWithDetail();
  }
  /// 添加人员
  requestDataAddUser(String email) async {
    var params = {
      'room_key': widget.charRoom,
      'email': email,
    };
    var json =
    await DioManager().kkRequest(Address.chatUserAdd, params: params);
    if (json['code'] == 200) {
      BotToast.showText(text: '添加人員成功');
      EventBusUtil.fire('chatListRefresh');
      Get.back();
      Get.back();
    } else {
      BotToast.showText(text: json['message']);
    }
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestWithDetail();
    getType();
  }

  var _type;
  getType()async{
    var type = await PersistentStorage().getStorage('type');
    _type = type;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.information.tr),
      ),
      body: ListView(
        children: [
          Container(
            alignment: Alignment(0, 0.2),
            child: Container(
              height: 120,
              width: 120,
              decoration: const BoxDecoration(
                color: kDTCloud50,
                borderRadius:
                BorderRadius.all(Radius.circular(60)),
              ),
              clipBehavior: Clip.hardEdge,
              child: CachedNetworkImage(
                imageUrl:
                '${Address.storage}/'
                    '${_detailModel?.data?.supplierAvatar}',
                fit: BoxFit.cover,
                progressIndicatorBuilder:
                    (context, url, downloadProgress) =>
                    CircularProgressIndicator(
                        value: downloadProgress.progress),
                errorWidget: (context, url, error) =>
                const Icon(Icons.error),
              ),
            ),
          ),
          SizedBox(height: 5,),
          Container(
            alignment: Alignment.center,
            color: Colors.white,
            child: Text('${_detailModel?.data?.targetName}',
              style: Theme.of(context).textTheme.headlineSmall,textAlign: TextAlign.center,),
          ),
          // Container(
          //   alignment: Alignment.center,
          //   child: Text('HONG KONG',style: Theme.of(context).textTheme.titleSmall!.copyWith(
          //       color: kDTCloudGray
          //   ),),
          // ),

          // Container(
          //   padding: EdgeInsets.only(left: 5),
          //   margin: EdgeInsets.only(left: 35,right: 35,top: 15),
          //   decoration: BoxDecoration(
          //     border: Border.all(width: 0.5,color: kDTCloudGray),
          //     borderRadius: BorderRadius.all(Radius.circular(5)),
          //   ),
          //   // height: 115,
          //   child: TextField(
          //     maxLines: 4,
          //     decoration: InputDecoration(
          //         hintText: '请输入',
          //         border: InputBorder.none
          //     ),
          //   ),
          // ),
          SizedBox(height: 15,),
          Container(
            padding: EdgeInsets.only(left: 15),
            alignment: Alignment.centerLeft,
            height: 40,
            color: kDTCloud50,
            child: Text(I18nContent.generalInfomation.tr,style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: kDTCloud700
            ),),
          ),
          SizedBox(height: 10,),
          Container(
            child: ListTile(
              leading: Image.asset('images/ic_picture.png',width: 45,height: 45,),
              title: Text(I18nContent.chatHistory.tr,style: Theme.of(context).textTheme.bodyLarge,),
              trailing: Icon(Icons.arrow_forward_ios,size: 15,),
              onTap: (){
                Get.to(ChatHistoryPage(widget.charRoom));
              },
            ),
          ),
          SizedBox(height: 10,),
          Container(
            padding: EdgeInsets.only(left: 15),
            alignment: Alignment.centerLeft,
            height: 40,
            color: kDTCloud50,
            child: Text(I18nContent.participantsInTheMessage.tr,style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: kDTCloud700
            ),),
          ),
          SizedBox(height: 10,),
          Container(
            height: 230,
            color: Colors.white,
            child:Column(
              children: [
                Expanded(child:  ListView.builder(
                  padding: EdgeInsets.all(0),
                  itemBuilder: (context,index){
                    return Container(
                      child:Container(
                        child: ListTile(
                          leading: Container(
                            child: Container(
                              height: 45,
                              width: 45,
                              decoration: const BoxDecoration(
                                color: kDTCloud50,
                                borderRadius:
                                BorderRadius.all(Radius.circular(60)),
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: CachedNetworkImage(
                                imageUrl:
                                '${Address.storage}/'
                                    '${_detailModel?.data?.userList?[index].avatar}',
                                fit: BoxFit.cover,
                                progressIndicatorBuilder:
                                    (context, url, downloadProgress) =>
                                    CircularProgressIndicator(
                                        value: downloadProgress.progress),
                                errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                              ),
                            ),
                          ),

                          title: Text('${_detailModel?.data?.userList?[index].nickName}',
                            style: Theme.of(context).textTheme.bodyLarge,),
                          subtitle: Text(
                            _detailModel?.data?.userList?[index].type==3?I18nContent.supplier.tr:_detailModel?.data?.userList?[index].type==1?
                            I18nContent.individualBuyer.tr:_detailModel?.data?.userList?[index].type==4?I18nContent.childen.tr:
                            I18nContent.enterPriseBuyerLabel.tr,style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: kDTCloud700
                          ),
                          ),
                          // trailing: Icon(Icons.delete_forever,size: 15,),
                          onTap: (){
                          },
                        ),
                      ) ,
                    );
                  },itemCount: _detailModel?.data?.userList?.length??0,),),
              // _type == 2||_type ==3?
              // GestureDetector(
              //     onTap: ()async{
              //      var data = await Get.to(SubAccountManagermentPage(1,_detailModel?.data?.userList?[0].type==3?'Suppler':'enterPrice'));
              //      if(data != null){
              //        requestDataAddUser(data);
              //      }
              //     },
              //     child: Container(
              //       margin: EdgeInsets.only(left: 15,right: 15),
              //       height: 50,
              //       decoration: BoxDecoration(
              //         color: Colors.white,
              //         border: Border.all(color: kDTCloudGray,width: 0.5)
              //       ),
              //       width: Get.width,
              //       alignment: Alignment.center,
              //
              //       child: Text(I18nContent.addAccount.tr),
              //     ),
              //   ):
              // SizedBox(),
              ],
            )
          ),
          // Container(
          //   padding: EdgeInsets.only(left: 15),
          //   alignment: Alignment.centerLeft,
          //   height: 40,
          //   color: kDTCloud50,
          //   child: Text('Settings',style: Theme.of(context).textTheme.bodyMedium!.copyWith(
          //       color: kDTCloud700
          //   ),),
          // ),
          // Container(
          //   child: ListTile(
          //     leading: Image.asset('images/ic_block_account.png',width: 45,height: 45,),
          //     title: Text('Block this Account',style: Theme.of(context).textTheme.bodyLarge,),
          //     trailing: Icon(Icons.arrow_forward_ios,size: 15,),
          //     onTap: (){
          //       requestDataWithLockRoom(widget.charRoom);
          //     },
          //   ),
          // ),

          // Container(
          //   child: ListTile(
          //     leading: Image.asset('images/ic_report_account.png',width: 45,height: 45,),
          //     title: Text('Report this Account',style: Theme.of(context).textTheme.bodyLarge,),
          //     trailing: Icon(Icons.arrow_forward_ios,size: 15,),
          //     onTap: (){
          //
          //     },
          //   ),
          // ),
        ],
      ),
    );
  }
}

class ChatInfomationDetailModel {
  int? code;
  String? message;
  Data? data;

  ChatInfomationDetailModel({this.code, this.message, this.data});

  ChatInfomationDetailModel.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? roomId;
  String? roomName;
  String? roomKey;
  int? userId;
  String? nickName;
  String? avatar;
  String? supplierAvatar;
  String? supplierName;
  var  supplier_id;
  var  target_supplier_id;
  String? roomType;
  var chatLastMsgId;
  var chatLastAt;
  int? isTop;
  int? roomLock;
  String? targetName;
  String? targetAvatar;
  var target_type;
  var target_id;
  var hide_chat;
  List<UserList>? userList;

  Data(
      {this.roomId,
        this.roomName,
        this.roomKey,
        this.userId,
        this.nickName,
        this.avatar,
        this.supplierAvatar,
        this.supplierName,
        this.supplier_id,
        this.target_supplier_id,
        this.roomType,
        this.chatLastMsgId,
        this.chatLastAt,
        this.isTop,
        this.roomLock,
        this.targetName,
        this.targetAvatar,
        this.hide_chat,
        this.target_type,
        this.target_id,
        this.userList});

  Data.fromJson(Map<String, dynamic> json) {
    roomId = json['room_id'];
    roomName = json['room_name'];
    roomKey = json['room_key'];
    userId = json['user_id'];
    nickName = json['nick_name'];
    supplier_id = json['supplier_id'];
    avatar = json['avatar'];
    supplierAvatar = json['supplier_avatar'];
    supplierName = json['supplier_name'];
    roomType = json['room_type'];
    chatLastMsgId = json['chat_last_msg_id'];
    chatLastAt = json['chat_last_at'];
    isTop = json['is_top'];
    roomLock = json['room_lock'];
    targetName = json['target_name'];
    targetAvatar = json['target_avatar'];
    target_type = json['target_type'];
    target_id = json['target_id'];
    target_supplier_id = json['target_supplier_id'];
    hide_chat = json['hide_chat'];
    if (json['user_list'] != null) {
      userList = <UserList>[];
      json['user_list'].forEach((v) {
        userList!.add(new UserList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['room_id'] = this.roomId;
    data['room_name'] = this.roomName;
    data['room_key'] = this.roomKey;
    data['user_id'] = this.userId;
    data['nick_name'] = this.nickName;
    data['avatar'] = this.avatar;
    data['supplier_avatar'] = this.supplierAvatar;
    data['supplier_name'] = this.supplierName;
    data['room_type'] = this.roomType;
    data['chat_last_msg_id'] = this.chatLastMsgId;
    data['chat_last_at'] = this.chatLastAt;
    data['is_top'] = this.isTop;
    data['room_lock'] = this.roomLock;
    data['target_name'] = this.targetName;
    data['target_avatar'] = this.targetAvatar;
    if (this.userList != null) {
      data['user_list'] = this.userList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserList {
  int? userId;
  String? nickName;
  var type;
  String? avatar;

  UserList({this.userId, this.nickName,
    this.avatar,
    this.type,

  });

  UserList.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    nickName = json['nick_name'];
    type = json['type'];
    avatar = json['avatar'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['nick_name'] = this.nickName;;
    data['avatar'] = this.avatar;
    return data;
  }
}
