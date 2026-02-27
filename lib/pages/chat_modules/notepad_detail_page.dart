import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_swipe_action_cell/core/cell.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
class NotePadDetailPage extends StatefulWidget {
  int cateId;
  String cateName;


  NotePadDetailPage({required this.cateName,
    required this.cateId,Key? key}) : super(key: key);

  @override
  State<NotePadDetailPage> createState() => _NotePadDetailPageState();
}

class _NotePadDetailPageState extends State<NotePadDetailPage> {


  NotePadDetailModel? _notePadDetailModel;
  requestData()async{

    var params = {
      'cate_id':widget.cateId,
      'page':1,
      'page_size':100,
    };
    var json = await DioManager().kkRequest(Address.notePadList,bodyParams: params);
    NotePadDetailModel model = NotePadDetailModel.fromJson(json);

    _notePadDetailModel = model;

    setState(() {

    });
  }
  /// 刪除
  requestDataWithDelete(var notepad_id)async{
    var params = {
      'notepad_id':notepad_id,
    };
    var json = await DioManager().kkRequest(Address.notepadDelete,bodyParams:params);
  }
  /// 更新
  /// sort=1 置顶  取消 sort=0
  requestDataWithUpdate(var notePadId,var sort)async{
    var params = {
      'notepad_id':notePadId,
      'sort':sort,
    };
    var json = await DioManager().kkRequest(Address.notepadUpdate,bodyParams:params);
    requestData();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDTCloud50,
      appBar: AppBar(
        title: Text(I18nContent.notePad.tr),
      ),
      body: EasyRefresh(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child:Container(
                padding: EdgeInsets.all(15),
                color: Colors.white,
                // height: 100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${widget.cateName}',style: Theme.of(context).textTheme.titleLarge,),
                  ],
                ),
              ) ,
            ),
            SliverToBoxAdapter(
              child:Container(
                padding: EdgeInsets.all(15),
                color: Colors.transparent,
                // height: 100,
                child: Text('Message',style: Theme.of(context).textTheme.headlineSmall!.
                copyWith(color: Colors.black),),
              ) ,
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context,index){
                      return SwipeActionCell(
                          key: ObjectKey(_notePadDetailModel?.data?.list?[index]),
                          trailingActions: <SwipeAction>[
                            SwipeAction(
                                title: I18nContent.delete.tr,
                                onTap: (CompletionHandler handler) async {
                                  requestDataWithDelete(_notePadDetailModel?.data?.list?[index].notepadId);
                                  // requestDataWithDeleteNotePad(model.notepads?[a].notepadId);
                                  await handler(true);
                                  // model.notepads?.removeAt(a);
                                  setState(() {});
                                },
                                color: Colors.red),
                            SwipeAction(
                                title:_notePadDetailModel?.data?.list?[index].sort==1?"取消置頂":'置頂',
                                onTap: (CompletionHandler handler) async {
                                  if(_notePadDetailModel?.data?.list?[index].sort==1){
                                    // requestDataWithCancelTop(model1.roomKey);
                                    requestDataWithUpdate(_notePadDetailModel?.data?.list?[index].notepadId, 0);
                                  }else{
                                    requestDataWithUpdate(_notePadDetailModel?.data?.list?[index].notepadId, 1);

                                  }
                                  await handler(false);
                                  // model.notepads?.removeAt(a);
                                  // setState(() {});
                                },
                                color: kDTCloud300),
                          ],
                          child:Center(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all
                                  (Radius.circular(kRadialReactionRadius)),
                                color: kDTCloud50,
                              ),
                              clipBehavior: Clip.hardEdge,
                              margin: EdgeInsets.all(15),
                              padding: EdgeInsets.all(15),
                              child: Row(
                                children: [
                                  Center(
                                    child: Container(
                                      height: 60,
                                      width: 60,
                                      decoration: const BoxDecoration(
                                        borderRadius:
                                        BorderRadius.all(Radius.circular(30)),
                                      ),
                                      clipBehavior: Clip.hardEdge,
                                      child: CachedNetworkImage(
                                        imageUrl:
                                        '${Address.storage}/'
                                            '${_notePadDetailModel?.data?.list![index].avatar}',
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
                                  SizedBox(width: 15,),
                                  Expanded(child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${_notePadDetailModel?.data?.list![index].nickName}'),
                                      SizedBox(height: 10,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 200,
                                            child: Text('${_notePadDetailModel?.data?.list![index].msg}',maxLines: 3,),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        alignment: Alignment.centerRight,
                                        width:Get.width,
                                        // color: Colors.yellowAccent,
                                        child: Text('${_notePadDetailModel?.data?.list![index].notepad_time}',
                                          style: Theme.of(context).textTheme.labelSmall!.copyWith(
                                              color: kDTCloudGray
                                          ),
                                        ),
                                      )
                                    ],
                                  ))
                                ],
                              ),
                            ),
                          )
                      );
                    }, itemCount: _notePadDetailModel?.data?.list?.length??0,),
                  Container(
                    height: 45,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20,top: 5),
                      child: Text('左拉信息可刪除或置頂'),
                    ),
                  )
                ],
              )
            )
          ],
        ),
      ),
    );
  }
}
class NotePadDetailModel {
  int? code;
  String? message;
  Data? data;

  NotePadDetailModel({this.code, this.message, this.data});

  NotePadDetailModel.fromJson(Map<String, dynamic> json) {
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
  List<NotePadDetailItem>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <NotePadDetailItem>[];
      json['list'].forEach((v) {
        list!.add(NotePadDetailItem.fromJson(v));
      });
    }
    totalRows = json['total_rows'];
    totalPage = json['total_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.list != null) {
      data['list'] = this.list!.map((v) => v.toJson()).toList();
    }
    data['total_rows'] = this.totalRows;
    data['total_page'] = this.totalPage;
    return data;
  }
}

class NotePadDetailItem {
  int? notepadId;
  int? msgId;
  String? nickName;
  String? avatar;
  int? type;
  String? msgTime;
  String? notepadTime;
  int? userId;
  String? msg;
  var fileName;
  var sort;
  var notepad_time;

  NotePadDetailItem(
      {this.notepadId,
        this.msgId,
        this.nickName,
        this.avatar,
        this.type,
        this.msgTime,
        this.notepadTime,
        this.userId,
        this.msg,
        this.sort,
        this.notepad_time,
        this.fileName});

  NotePadDetailItem.fromJson(Map<String, dynamic> json) {
    notepadId = json['notepad_id'];
    msgId = json['msg_id'];
    nickName = json['nick_name'];
    avatar = json['avatar'];
    type = json['type'];
    msgTime = json['msg_time'];
    notepadTime = json['notepad_time'];
    userId = json['user_id'];
    msg = json['msg'];
    sort = json['sort'];
    fileName = json['file_name'];
    notepad_time = json['notepad_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['notepad_id'] = this.notepadId;
    data['msg_id'] = this.msgId;
    data['nick_name'] = this.nickName;
    data['avatar'] = this.avatar;
    data['type'] = this.type;
    data['msg_time'] = this.msgTime;
    data['notepad_time'] = this.notepadTime;
    data['user_id'] = this.userId;
    data['msg'] = this.msg;
    data['file_name'] = this.fileName;
    return data;
  }
}
