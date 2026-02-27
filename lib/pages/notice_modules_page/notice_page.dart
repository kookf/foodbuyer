import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/notice_modules_page/notice_model.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
class NoticePage extends StatefulWidget {
  const NoticePage({Key? key}) : super(key: key);

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {



  int page = 1;

  NoticeModel? _noticeModel;
  requestDataWithList()async{


    var params = {
      'page':page,
      'page_size':2000,
    };

    var json = await DioManager().kkRequest(Address.noticeList,bodyParams: params);

    NoticeModel model = NoticeModel.fromJson(json);

    _noticeModel = model;
    setState(() {

    });

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithList();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.notice.tr),
      ),
      body: EasyRefresh(
        onRefresh: ()async{
          page = 1;
          requestDataWithList();
        },
        child:
        _noticeModel?.data?.list?.length==0?NoDataPage(
          onTap: (){
            requestDataWithList();
          },
        ):
        ListView.builder(itemBuilder: (context,index){
          return Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(15)),
              color: kDTCloud50
            ),
            margin: EdgeInsets.only(left: 15,right: 15,top: 8),
            padding: EdgeInsets.only(left: 15,top: 10,bottom: 10,right: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text('${_noticeModel?.data?.list?[index].title}',style: Theme.of(context).textTheme.headlineSmall,),
                 Text('${_noticeModel?.data?.list?[index].body}',style: Theme.of(context).textTheme.bodySmall,),
                 Container(
                   padding: EdgeInsets.only(right: 0),
                   alignment: Alignment.centerRight,
                   // color: Colors.red,
                   width: Get.width,
                   child: Text('${_noticeModel?.data?.list?[index].createdAt}',style: Theme.of(context).textTheme.bodySmall,),
                 )
              ],
            )
            // ListTile(
            //   // isThreeLine: true,
            //   title: Text('${_noticeModel?.data?.list?[index].title}',style: Theme.of(context).textTheme.headlineSmall,),
            //   subtitle: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       Text('${_noticeModel?.data?.list?[index].body}',style: Theme.of(context).textTheme.bodySmall,),
            //       Text('${_noticeModel?.data?.list?[index].createdAt}',style: Theme.of(context).textTheme.bodySmall,)
            //     ],
            //   ),
            // )
          );
        },
          itemCount: _noticeModel?.data?.list?.length??0,),
      ),
    );
  }
}
