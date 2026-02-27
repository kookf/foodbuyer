import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';

import '../../../../../components/numchange_widget.dart';
import '../../../../../lang/message.dart';
import '../../../../../services/dio_manager.dart';
import '../../../../../utils/persisten_storage.dart';
import '../../../../favourite_modules/follow_list_modules/follow_model.dart';
import 'package:get/get.dart';
class ProductFollowPage extends StatefulWidget {

  var orderId;
   ProductFollowPage(this.orderId,{Key? key}) : super(key: key);

  @override
  State<ProductFollowPage> createState() => _ProductFollowPageState();
}

class _ProductFollowPageState extends State<ProductFollowPage> {

  TextEditingController _editingController = TextEditingController();

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );
  int page = 1;
  List dataArr = [];
  requestDataWithList()async{
    var params = {
      'page':page,
      'page_size':20,
      'search':'',
    };
    var json = await DioManager().kkRequest(Address.postFollowList,bodyParams: params);
    FollowModel model = FollowModel.fromJson(json);
    if (page == 1) {
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    setState(() {

    });
  }


  /// 添加數量
  requestDataWithUpdateNum(var postId,var num)async{
    var params = {
      'order_id':widget.orderId,
      'post_id':postId,
      'num':num,
      'supplier':type==3?1:0, /// 1 供应商，2
    };
    var json = await DioManager().kkRequest(Address.orderProductUpdateNum,
        bodyParams: params);
  }

  var type;
  getType()async{
    type = await PersistentStorage().getStorage('type');
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithList();

    getType();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('我的收藏夹'),
      ),
      body: Material(
        // type: MaterialType.card,
        color: Colors.white,
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(15)),
              color: Colors.grey.shade200,
            ),
            height: Get.height-200,
            width: Get.width - 25,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Container(
                //   margin: EdgeInsets.only(top: 45),
                //   height: 45,
                //   color: Colors.white,
                //   child: buildTabBar(),
                // ),

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        alignment: Alignment.topLeft,
                        height: 80,
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.only(left: 15),
                          margin: const EdgeInsets.only(left: 15, right: 15,top: 20,),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(Radius.circular(25)),
                            color: Colors.white,
                          ),
                          height: 55,
                          child: Row(
                            children: [
                              Image.asset(
                                'images/ic_search.png',
                                width: 25,
                                height: 25,
                              ),
                              const SizedBox(
                                width: 15,
                              ),
                              Expanded(
                                  child: TextField(
                                    controller: _editingController,
                                    onSubmitted: (value){
                                    },
                                    textInputAction: TextInputAction.search,
                                    style: const TextStyle(fontSize: 16),
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      isCollapsed: true,
                                    ),
                                  )),
                              GestureDetector(
                                onTap: (){

                                },
                                child: Container(
                                  margin: EdgeInsets.only(right:15 ),
                                  width: 70, height: 35,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                      color: kDTCloud700,
                                      borderRadius: BorderRadius.all(Radius.circular(kRadialReactionRadius))
                                  ),
                                  child: Text(I18nContent.search.tr,style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                      color: Colors.white
                                  ),),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(child: ListView.builder(
                  itemBuilder: (context,index){
                    FollowList model = dataArr[index];

                    return Container(
                      padding: EdgeInsets.only(right: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Stack(
                                alignment: Alignment.topLeft,
                                children: [
                                  Container(
                                      width: 50,
                                      height: 50,
                                      margin: EdgeInsets.only(
                                          left: 25,top: 5,bottom: 5
                                      ),
                                      color: Colors.white,
                                      child: CachedNetworkImage(
                                        imageUrl: '${Address.storage}/${model.res}',
                                        fit: BoxFit.cover,
                                      )
                                  ),
                                  GestureDetector(
                                    onTap: (){

                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(top: 5,left: 25),
                                      child:
                                      Image.asset('images/ic_add_following.png',width: 18,height: 18,),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(width: 15,),
                              Container(
                                // color: Colors.red,
                                width: 80,
                                padding: EdgeInsets.only(left: 0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${model.title}',maxLines: 1,overflow: TextOverflow.ellipsis,),
                                    Container(
                                      child: Text('${model.price??0}'),
                                    ),
                                  ],
                                ),),
                            ],
                          ),
                          Row(
                            children: [

                              SizedBox(width: 5,),
                              Container(
                                child: NumChangeWidget(onValueChanged: (int value) {
                                  requestDataWithUpdateNum(model.id,value);
                                },num: 0,),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },itemCount: dataArr.length,)),
                Container(
                  height: 100,
                  width: Get.width,
                  color: Colors.transparent,
                  child: Center(
                    child: MaterialButton(
                      onPressed: (){

                        Get.back(result: 'refresh');
                        Get.back(result: 'refresh');

                      },
                      color: kDTCloud700,
                      height: 55,
                      elevation: 0,
                      minWidth: Get.width - 50,
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(35))
                      ),
                      child: Text(I18nContent.enterLabel.tr,style: Theme.of(context).
                      textTheme.bodyLarge!.copyWith(
                          color: Colors.white
                      ),),
                    ),
                  ),
                )
              ],
            ),

          ),
        ),
      ),
    );
  }
}
