import 'package:bot_toast/bot_toast.dart';
import 'package:bubble_tab_indicator/bubble_tab_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/add_cate_order_model.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/add_order_model.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/product_follow_page.dart';
import 'package:food_buyer/pages/favourite_modules/follow_list_modules/follow_list_page.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';

import '../../../../../common/colors.dart';
import '../../../../../components/numchange_widget.dart';
import '../../../../../lang/message.dart';
import '../../../../../utils/prevent_double_tap.dart';
import 'order_detail_model.dart';
class AddOrderPage extends StatefulWidget {
  var supplier_id;
  var orderId;


  // List<Products>? products;
   AddOrderPage(this.supplier_id,this.orderId,
      {Key? key,}) : super(key: key);

  @override
  State<AddOrderPage> createState() => _AddOrderPageState();
}

class _AddOrderPageState extends State<AddOrderPage> with TickerProviderStateMixin {


  TextEditingController _editingController = TextEditingController();


  List dataArr = [];
  requestData()async{
    var params = {
      'page':'1',
      'keyword':_editingController.text,
      'page_size':'2000',
      'cate_id':cateId,
      'supplier_id':widget.supplier_id,
      'order_id':widget.orderId??''
    };
    var json = await DioManager().kkRequest(Address.productList,
        bodyParams: params);

    AddOrderModel model = AddOrderModel.fromJson(json);

    dataArr.clear();

    dataArr.addAll(model.data!.list!);

    setState(() {

    });

  }

  AddCateOrderModel? addCateOrderModel;
  requestDataWithCate()async{
    var params = {
      'supplier_id':widget.supplier_id
    };
    var json = await DioManager().
    kkRequest(Address.productCate,bodyParams: params);

    AddCateOrderModel model = AddCateOrderModel.fromJson(json);
    addCateOrderModel = model;
    tabController = TabController(length: model!.data!.list!.length,
        vsync: this);


    for(int i = 0;i<model!.data!.list!.length;i++){
      _tabs.add(model!.data!.list![i].cateName);
    }

    setState(() {

    });
  }

  /// 收藏
  requestDataWithFollow(var postId)async{
    var params = {
      'post_id':postId
    };
    var json = await DioManager().kkRequest(Address.postFollow,
        bodyParams: params);
    requestData();
  }
  /// 取消收藏
  requestDataWithDeleteFollow(var postId)async{
    var params = {
      'post_id':postId
    };
    var json = await DioManager().kkRequest(Address.postFollowDelete,
        bodyParams: params);
    requestData();
  }
//  你可以通过
//  api/v1/product.list 查找产品
//  api/v1/order_product.create 添加产品
//  api/v1/order_product.update_num 更新数量
//  api/v1/order_product.delete 删除产品
  /// 添加數量
  Future requestDataWithUpdateNum(var postId,var num)async{

    var supplier ;

   var roomSupplier = await PersistentStorage().getStorage('roomSupplier');


    var params = {
      'order_id':widget.orderId,
      'post_id':postId,
      'num':num,
      'supplier':roomSupplier==1?0:1, /// 1 供应商，2
    };
    var json = await DioManager().kkRequest(Address.orderProductUpdateNum,
    bodyParams: params);

    return json;
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tabController = TabController(length: _tabs.length,
        vsync: this);
    requestDataWithCate();
    requestData();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      // color: Colors.transparent,
      child: Center(
        child: GestureDetector(
          onTap: (){
            FocusScope.of(context).unfocus();

          },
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
                Container(
                  margin: EdgeInsets.only(top: 45),
                  height: 45,
                  color: Colors.white,
                  child: Row(
                    children: [
                      Expanded(child: buildTabBar(),),
                      GestureDetector(
                        onTap: (){
                          // Get.to(FollowListPage());
                          Get.to(ProductFollowPage(widget.orderId));
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 0,top: 0),
                          width: 90,
                          height: 55,
                          alignment: Alignment.center,
                          child: Text('我的收藏',style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Colors.white
                          ),),
                          decoration: BoxDecoration(
                            color: kDTCloud700,
                          ),
                        ),
                      )
                    ],
                  ),
                ),

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        // color: Colors.yellowAccent,
                        alignment: Alignment.topCenter,
                        height: 70,
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.only(left: 15),
                          margin: const EdgeInsets.only(left: 15, right: 15,top: 20,),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(Radius.circular(25)),
                            color: Colors.white,
                          ),
                          height: 45,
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
                                  requestData();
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
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  itemBuilder: (context,index){
                    AddOrderModelList model = dataArr[index];
                  return Container(
                    padding: EdgeInsets.only(right: 15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Stack(
                              alignment: Alignment.topLeft,
                              children: [
                                Container(
                                    width: 65,
                                    height: 65,
                                    margin: EdgeInsets.only(
                                        left: 25,top: 5,bottom: 5
                                    ),
                                    color: Colors.white,
                                    child: CachedNetworkImage(
                                      imageUrl: '${Address.storage}/${model.res}',
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                    )
                                ),
                                GestureDetector(
                                  onTap: (){
                                    if(model.isFollow==0){
                                      requestDataWithFollow(model.id);
                                    }else{
                                      requestDataWithDeleteFollow(model.id);
                                    }
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(top: 5,left: 25),
                                    child: model.isFollow==0?
                                    Image.asset('images/ic_add_follow.png',width: 18,height: 18,):
                                    Image.asset('images/ic_add_following.png',width: 18,height: 18,),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 5,),
                            Expanded(
                              child: Container(
                                // color: Colors.red,
                                // width: 160,
                                // height: 65,
                                width: Get.width - 300,
                                padding: EdgeInsets.only(left: 0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${model.productName}',maxLines: 2,overflow: TextOverflow.ellipsis,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          child: Text('${model.price??0}'),
                                        ),
                                        Row(
                                          children: [

                                            SizedBox(width: 5,),
                                            Container(
                                              height: 30,
                                              child: NumChangeWidget(onValueChanged: (int value)async {

                                                print('NumChangeWidget == ${value}');
                                                // if(PreventDoubleTap.onDoubleTap()){
                                                //   print('object1');
                                                // }else{
                                                //   print('object2');
                                                //   BotToast.showText(text: '點的太快了');
                                                //   return;
                                                // }
                                                var json = await requestDataWithUpdateNum(model.id,value);
                                                if(json['code'] == 200){
                                                  requestDataWithUpdateNum(model.id,value);
                                                }
                                              },num: model.num??0,),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ],
                                ),),
                            ),
                          ],
                        ),

                      ],
                    ),
                  );
                },itemCount: dataArr.length,)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Container(
                      height: 100,
                      // width: 200,
                      color: Colors.transparent,
                      child: Center(
                        child: MaterialButton(
                          onPressed: (){

                            Get.back(result: 'refresh');

                          },
                          color: kDTCloud700,
                          height: 45,
                          elevation: 0,
                          minWidth: 160,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(35))
                          ),
                          child: Text(I18nContent.enterLabel.tr,style: Theme.of(context).
                            textTheme.bodyLarge!.copyWith(
                            color: Colors.white
                          ),),
                        ),
                      ),
                    ),
                    Container(
                      height: 100,
                      // width: 200,
                      color: Colors.transparent,
                      child: Center(
                        child: MaterialButton(
                          onPressed: (){
                            Get.back();
                          },
                          color: kDTCloud700,
                          height: 45,
                          elevation: 0,
                          minWidth: 160,
                          shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(35))
                          ),
                          child: Text(I18nContent.searchCancel.tr,style: Theme.of(context).
                          textTheme.bodyLarge!.copyWith(
                              color: Colors.white
                          ),),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),

          ),
        ),
      ),
    );
  }
  List _tabs = [];
  TabController? tabController;
  var cateId = 0;
  Widget buildTabBar() {
    return Container(
      width: Get.width,

      margin: const EdgeInsets.only(left: 5),
      child: TabBar(
        onTap: (index){

          // page = 1;
          cateId = addCateOrderModel!.data!.list![index].cateId!;
          requestData();

          // if(index == 0){
          //   page = 1;
          //   order = 'latest';
          //   requestDataWithList();
          // }else if(index == 1){
          //   page = 1;
          //   order = 'all';
          //   requestDataWithList();
          // }else if(index == 2){
          //   page = 1;
          //   order = 'most';
          //   requestDataWithList();
          // }
        },
        indicatorSize: TabBarIndicatorSize.tab,
        // indicator: const BubbleTabIndicator(
        //     indicatorHeight: 45.0,
        //     indicatorColor: kDTCloud700,
        //     tabBarIndicatorSize: TabBarIndicatorSize.tab,
        //     // Other flags
        //     indicatorRadius: 8,
        //     insets: EdgeInsets.all(1),
        //     padding: EdgeInsets.all(155)),
        indicator:BoxDecoration() ,
        isScrollable: true,
        labelStyle: const TextStyle(
            fontWeight: FontWeight.w500, fontSize: 18,
        color: kDTCloud700),
        unselectedLabelStyle:
        const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        unselectedLabelColor: Colors.black,
        labelColor: kDTCloud700,
        // tabs: _tabs.map((String name) => Tab(text: name)).toList(),
        tabs: _tabs.map((e) => Tab(text: e,)).toList(),
        controller: tabController,
      ),
    );
  }
}
