import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';

import '../../../../services/address.dart';
import '../../../../services/dio_manager.dart';
import '../../../../utils/persisten_storage.dart';
import '../../models/ChatMessage.dart';
import '../../models/message_model.dart';
import '../message.dart';

class ChatHistoryPage extends StatefulWidget {

  String roomKey;

  ChatHistoryPage(this.roomKey,{Key? key}) : super(key: key);

  @override
  State<ChatHistoryPage> createState() => _ChatHistoryPageState();
}

class _ChatHistoryPageState extends State<ChatHistoryPage> {

  final _listenable = IndicatorStateListenable();

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: true,
    controlFinishLoad: true,
  );

  bool _shrinkWrap = false;
  ScrollController _scrollController = ScrollController();

  int page = 1;
  List<ChatMessage> mesArr = [];

  /// 搜索
  requestDataWithSearch()async{
    var params = {
      'page': page,
      'page_size':200,
      'room_key':widget.roomKey
    };
    var json =
    await DioManager().kkRequest(Address.searchChatMeg, bodyParams: params);
    MessageModel messageModel = MessageModel.fromJson(json);

    for (int i = 0; i < messageModel.data!.list!.length; i++) {
      bool isSender;
      ChatMessageType? messageType;

      if (await PersistentStorage().getStorage('id') ==
          messageModel.data!.list![i].userId) {
        isSender = true;
      } else {
        isSender = false;
      }
      if (messageModel.data!.list![i].type == 1) {
        messageType = ChatMessageType.text;
      } else if (messageModel.data!.list![i].type == 2) {
        messageType = ChatMessageType.image;
      } else if (messageModel.data!.list![i].type == 3) {
        messageType = ChatMessageType.file;
      } else if (messageModel.data!.list![i].type == 4) {
        messageType = ChatMessageType.leaveText;
      } else if (messageModel.data!.list![i].type == 5) {
        messageType = ChatMessageType.audio;
      }    else if (messageModel.data!.list![i].type == 6) {
        messageType = ChatMessageType.invoiceMessage;
      }

      print(messageModel.data!.list![i].type);
      mesArr.add(ChatMessage(
        text: '${messageModel.data!.list![i].msg}',
        time: '${messageModel.data!.list![i].createdAt!}',
        messageType: messageType!,
        messageStatus: MessageStatus.viewed,
        isSender: isSender,
        nick_name: '${messageModel.data!.list![i].nickName}',
        fileImagePath: '${messageModel.data!.list![i].msg}',
        filePath: '${messageModel.data!.list![i].msg}',
        fileName: messageModel.data!.list![i].file_name,
        avatar: messageModel.data!.list![i].avatar,
        msgId: messageModel.data!.list![i].msgId,
        userId: messageModel.data!.list![i].userId,
        type: messageModel.data!.list![i].type,
      ));
    }

    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithSearch();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Expanded(
              child: EasyRefresh(
                header: ListenerHeader(
                  triggerOffset: 100000,
                  clamping: false,
                  listenable: _listenable,
                ),
                onRefresh: () {},
                clipBehavior: Clip.none,

                // footer: MaterialFooter(),
                controller: easyRefreshController,
                onLoad: () async {
                  page++;
                  await Future.delayed(const Duration(seconds: 1));
                  if (!mounted) {
                    return;
                  }
                  requestDataWithSearch();
                  setState(() {});
                },
                child: CustomScrollView(
                  reverse: true,
                  shrinkWrap: _shrinkWrap,
                  clipBehavior: Clip.none,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  controller: _scrollController,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.only(left: 5, right: 5,bottom: 15),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) {
                            return Message(message: mesArr[index],roomKey: 'history',);
                          },
                          childCount: mesArr.length,
                        ),
                      ),
                    )
                  ],

                ),
              )),

          // Container(
          //   color: Colors.red,
          //   height: 70+MediaQuery.of(context).padding.bottom,
          //   child: Row(
          //     children: [
          //       Image.asset('images/ic_chat_photo.png',width: 25,
          //           height: 25,),
          //       Image.asset('images/ic_chat_add.png',width: 25,height: 25,),
          //       Image.asset('images/ic_chat_audio.png',width: 25,height: 25,),
          //       Container(
          //         height: 55,
          //         width: 200,
          //         color: Colors.yellowAccent,
          //         child: TextField(
          //           decoration: InputDecoration(
          //             border: InputBorder.none
          //           ),
          //         ),
          //       )
          //     ],
          //   ),
          // )
        ],
      ),
    );
  }
}
