import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/components/body.dart';
import 'package:food_buyer/pages/chat_modules/models/message_model.dart';
import 'package:food_buyer/pages/chat_modules/searc_message_modules/search_message_model.dart';
import 'package:get/get.dart';

import '../../../components/text_highlight.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/persisten_storage.dart';
import '../chat_list_model.dart';

class SearchMessagePage extends StatefulWidget {


  String keyWord;
   SearchMessagePage(this.keyWord,{Key? key}) : super(key: key);

  @override
  State<SearchMessagePage> createState() => _SearchMessagePageState();
}

class _SearchMessagePageState extends State<SearchMessagePage> {



  TextEditingController searchController = TextEditingController();

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );
  /// 搜索
  List dataArr = [];
  int page = 1;

  /// 查找聊天消息
  requestDataWithSearch()async{
    var params = {
      'page': page,
      'page_size':200,
      'keyword': widget.keyWord,
    };
    var json =
    await DioManager().kkRequest(Address.searchChatMeg, bodyParams: params);
    SearchMessageModel model = SearchMessageModel.fromJson(json);
    if (page == 1) {
      if (model.data!.list == null) {
        easyRefreshController.finishRefresh(IndicatorResult.fail);
      }
      easyRefreshController.resetFooter();
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.fail);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }

    setState(() {});

  }



  ///获取聊天人列表
  List chatList = [];

  requestDataWithChatList() async {
    var params = {
      // 'page': page,
      'page_size':200,
      'keyword':widget.keyWord,
    };
    var json =
    await DioManager().kkRequest(Address.chatList, bodyParams: params);
    ChatListModel model = ChatListModel.fromJson(json);
    if (page == 1) {
      chatList.clear();
      chatList.addAll(model.data!);
      easyRefreshController.resetFooter();
    } else if (model.data!.isNotEmpty) {
      chatList.addAll(model.data!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    // chatList.clear();
    // chatList.addAll(model.data!);
    // easyRefreshController.finishRefresh(IndicatorResult.fail);
    setState(() {});
  }



  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    searchController.text = widget.keyWord;
    requestDataWithSearch();
    requestDataWithChatList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Container(
            // width: 200,
            height: 55,
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: I18nContent.searchChat.tr,
                border: InputBorder.none,
                  suffixIcon: IconButton(onPressed: () {
                    searchController.text = '';
                }, icon: Icon(Icons.close),)
              ),
            ),
          ),
        ),
      ),
      body: EasyRefresh(
        controller: easyRefreshController,
        onRefresh: ()async{
          page = 1;
          requestDataWithSearch();
        },
        onLoad: ()async{
          page++;
          requestDataWithSearch();
        },
        child:CustomScrollView(
          slivers: [

            SliverPadding(padding: EdgeInsets.only(left: 0,top: 15),
              sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.only(left: 15),
                    alignment: Alignment.centerLeft,
                    color: kDTCloud100,
                    height: 55,
                    child: Text(I18nContent.users.tr),
                  )
              ),
            ),
            SliverList(delegate: SliverChildBuilderDelegate(childCount: chatList.length,(context,index){
              ChatListData model1 = chatList[index];
              
              return GestureDetector(
                onTap: () async {
                  /// 调用megread；
                  if(await PersistentStorage().getStorage('id') == model1.target_id){
                    var data = await Get.to(ChatPage(model1.roomKey!,
                      target_name:model1.target_name,roomLock: model1.room_lock,addUser: true,));

                    if (data == 'chatListRefresh') {
                      requestDataWithChatList();
                    }
                  }else{
                    var data = await Get.to(ChatPage(model1.roomKey!,
                      target_name:model1.target_name,
                      roomLock: model1.room_lock,addUser: false,));

                    if (data == 'chatListRefresh') {
                      requestDataWithChatList();
                    }
                  }


                },
                child: Column(
                  children: [
                    Container(
                      height: 80,
                      color: Colors.white,
                      padding: const EdgeInsets.only(left: 15),
                      child: Row(
                        children: [
                          Container(
                            color: Colors.white,
                            height: 50,
                            width: 50,
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(Radius.circular(30)),
                                  ),
                                  clipBehavior: Clip.hardEdge,
                                  child: CachedNetworkImage(
                                    width: 35,
                                    height: 35,
                                    imageUrl: '${Address.storage}/'
                                        '${model1.target_avatar}',
                                    fit: BoxFit.cover,
                                    progressIndicatorBuilder:
                                        (context, url, downloadProgress) =>
                                        CircularProgressIndicator(
                                            value: downloadProgress.progress),
                                    errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                                  ),
                                );
                              },
                              itemCount: model1.userList!.length > 1
                                  ? 1
                                  : model1.userList!.length,
                              gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 1,
                                  crossAxisSpacing: 1,
                                  mainAxisSpacing: 1,
                                  childAspectRatio: 1),
                            ),
                          ),
                          const SizedBox(
                            width: 15,
                          ),
                          Expanded(
                              child: Container(
                                padding: const EdgeInsets.only(right: 25),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 0),
                                          child: Text(
                                            '${model1.target_name}',
                                            style: Theme.of(context).textTheme.titleLarge!
                                                .copyWith(color: Colors.black),maxLines: 1,
                                            overflow: TextOverflow.ellipsis,),
                                        ),
                                        // model1.is_top==1?Image.asset('images/ic_top.png',width: 15,height: 15,):
                                        // SizedBox(),
                                      ],
                                    ),
                                    // Container(
                                    //   margin: EdgeInsets.only(top: 10),
                                    //   child: Row(
                                    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    //     children: [
                                    //       Text(
                                    //         '${model1.chatlastMsg}',
                                    //         style: const TextStyle(
                                    //             color: Colors.red,
                                    //             fontSize: 11,
                                    //             fontWeight: FontWeight.w500),
                                    //         maxLines: 1,
                                    //       ),
                                    //       model1.chat_msg_not_read_nums==0?SizedBox():
                                    //       Container(
                                    //         height: 20,
                                    //         width: 20,
                                    //         alignment: Alignment.center,
                                    //         decoration: BoxDecoration(
                                    //             borderRadius: BorderRadius.all(Radius.circular(25)),
                                    //             color: kDTCloud500
                                    //         ),
                                    //         child: Text('${model1.chat_msg_not_read_nums}',
                                    //           style: Theme.of(context).textTheme.labelSmall!.copyWith(
                                    //               color: Colors.white
                                    //           ),),
                                    //       )
                                    //     ],
                                    //   ),
                                    // )
                                  ],
                                ),
                              ))
                        ],
                      ),
                    ),
                    Container(
                      color: Colors.grey,
                      width: Get.width,
                      height: 0.3,
                    )
                  ],
                ),
              );
            }
            )),

            SliverPadding(padding: EdgeInsets.only(left: 0,top: 15),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.only(left: 15),
                alignment: Alignment.centerLeft,
                color: kDTCloud100,
                height: 55,
                child: Text(I18nContent.chatHistory.tr),
              )
            ),
            ),
            SliverList(delegate: SliverChildBuilderDelegate(
              childCount: dataArr.length,(context,index){
              SearchMessageList model = dataArr[index];
              return GestureDetector(
                onTap: (){
                  Get.to(ChatPage(model.roomKey!,target_name: model.target_name,));
                },
                child: Container(
                  color: Colors.transparent,
                  padding: EdgeInsets.only(left: 15,right: 15,top: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${model.nickName}'),
                            SizedBox(height: 10,),
                            TextHighlight(
                              '${model.msg}',
                              '${widget.keyWord}',
                              TextStyle(fontSize: 12,color: kDTCloudGray),
                              TextStyle(fontSize: 12,color: kDTCloud500),
                            ),
                            SizedBox(height: 10,),
                            Text('${model.createdAt}',style: Theme.of(context).textTheme.labelSmall,),
                          ],
                        ),
                      ),
                      SizedBox(height: 15,),
                      Container(
                        height: 0.2,
                        color: kDTCloudGray,
                      )
                    ],
                  ),
                ),
              );
            }
            ))
          ],
        ),
      ),
        
        // dataArr.isEmpty?NoDataPage():
        // ListView.builder(itemBuilder: (context,index){
        //   SearchMessageList model = dataArr[index];
        //   return GestureDetector(
        //     onTap: (){
        //       Get.to(ChatPage(model.roomKey!,
        //           roomName: model.nickName!,));
        //     },
        //     child: Container(
        //       padding: EdgeInsets.only(left: 15,right: 15,top: 5),
        //       child: Column(
        //         crossAxisAlignment: CrossAxisAlignment.start,
        //         children: [
        //           Container(
        //             child: Column(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //               children: [
        //                 Text('${model.nickName}'),
        //                 SizedBox(height: 10,),
        //                 TextHighlight(
        //                   '${model.msg}',
        //                   '${widget.keyWord}',
        //                   TextStyle(fontSize: 12,color: kDTCloudGray),
        //                   TextStyle(fontSize: 12,color: kDTCloud500),
        //                 ),
        //                 SizedBox(height: 10,),
        //                 Text('${model.createdAt}'),
        //               ],
        //             ),
        //           ),
        //           SizedBox(height: 15,),
        //           Container(
        //             height: 0.2,
        //             color: kDTCloudGray,
        //           )
        //         ],
        //       ),
        //     ),
        //   );
        // },
        //   itemCount: dataArr.length,),),
    );
  }
}
