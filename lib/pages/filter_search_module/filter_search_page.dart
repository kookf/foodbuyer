import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/pages/filter_search_module/regional_search_page.dart';
import 'package:food_buyer/pages/filter_search_module/supplier_cate_model.dart';
import 'package:food_buyer/pages/filter_search_module/supplier_search_model.dart';
import 'package:food_buyer/pages/home_modules/home_detail_page.dart';
import 'package:food_buyer/pages/login_modules/select_region_modules/city_page.dart';
import 'package:simple_tags/simple_tags.dart';
import '../../common/colors.dart';
import '../../lang/message.dart';
import 'package:get/get.dart';

import '../../services/address.dart';
import '../../services/dio_manager.dart';
import '../chat_modules/addchat_from_phone.dart';
import '../home_modules/home_search_modules/home_search_page.dart';
import '../home_modules/home_search_modules/search_history_model.dart';
import '../login_modules/select_region_modules/select_region_page.dart';
import '../mine_modules/supplier_mine_page.dart';
import 'filter_message_page.dart';
import 'filter_message_page2.dart';
class FilterSearchPage extends StatefulWidget {
  const FilterSearchPage({Key? key}) : super(key: key);

  @override
  State<FilterSearchPage> createState() => _FilterSearchPageState();
}

class _FilterSearchPageState extends State<FilterSearchPage>with SingleTickerProviderStateMixin {

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );
  EasyRefreshController easyRefreshController1 = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );

  bool isShowCategory = false;

  List <AddUserList>filterMessageArr = [];

  List <SupplierSearchList>filterMessageArr1 = [];

  TextEditingController productSearchController = TextEditingController();

  TextEditingController supplerSearchController = TextEditingController();

  /// 删除搜索记录
  requestDataWithHistoryDelete(var id)async{
    var params = {
      'id': id,
    };

    var json = await DioManager().kkRequest(Address.searchHistoryDelete,bodyParams: params);

  }


  int page = 1;
  List dataArr = [];
  requestDataWithProductSearch({var cate_ids}) async {
    var params = {
      'keyword': productSearchController.text,
      // 'cate_ids': cate_ids,
      // 'keyword': 'Foodbuyer Demo Company ',
      // 'type': 3,
      'page': page,
      'page_size': 10,
    };
    var json =
    await DioManager().kkRequest(Address.searchProduct, bodyParams: params);
    AddUserModel model = AddUserModel.fromJson(json);

    if (page == 1) {
      if (model.data!.list == null) {
        easyRefreshController.finishRefresh(IndicatorResult.fail);
      }
      page = 1;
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



  List supplierSearchArr = [];
  int supplierPage = 1;
  requestDataWithSupplierSearch({var location_id,var city_pid,var city_cid,var city_id})async{

    var params = {
      'page': supplierPage,
      'page_size': 10,
      'keyword':supplerSearchController.text,
      // 'location_id':location_id,
      // 'city_pid':city_pid,
      // 'city_cid':city_cid,
      // 'city_id':city_id,
    };

    var json = await DioManager().kkRequest(Address.searchSupplier,bodyParams: params);

    SupplierSearchModel model = SupplierSearchModel.fromJson(json);
    if (supplierPage == 1) {
      if (model.data!.list == null) {
        easyRefreshController1.finishRefresh(IndicatorResult.fail);
      }
      supplierPage = 1;
      easyRefreshController1.resetFooter();
      supplierSearchArr.clear();
      supplierSearchArr.addAll(model.data!.list!);
    } else if (model.data!.list!.isNotEmpty) {
      supplierSearchArr.addAll(model.data!.list!);
      easyRefreshController1.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController1.finishLoad(IndicatorResult.noMore);
    }
    setState(() {});

  }



  /// 搜索歷史
  List<Map> tagList = [];
  requestDataWithSearchHistory(var type)async{
  /// 1 產品 2供應商
    var params = {
      'type':type,
    };

    var json = await DioManager().kkRequest(Address.searchHistory,bodyParams: params);

    SearchHistoryModel model = SearchHistoryModel.fromJson(json);
    print(model.data!.list!.map((e) => e.keyword).toList());

    tagList.clear();
    for(int i = 0;i<model.data!.list!.length;i++){
      var params = {
        'name':'${model.data!.list![i].keyword}',
        'id':'${model.data!.list![i].id}',
      };
      tagList.add(params);
    }

    // List<String> s  = model.data!.list!.map((e) => e.keyword!).toList();
    // tagList = s;
    setState(() {

    });
  }




  // List cateArr = [];

  // SupplierCateModel? _supplierCateModel;
  // requestDataWithCate()async{
  //   var params = {
  //     'keyword': searchTextEditingController.text,
  //   };
  //
  //   var json =
  //   await DioManager().kkRequest(Address.supplierCate, bodyParams: params);
  //
  //   SupplierCateModel model = SupplierCateModel.fromJson(json);
  //   _supplierCateModel = model;
  //   setState(() {
  //
  //   });
  //
  // }

  late TabController _tabController;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    requestDataWithSearchHistory(1);
    requestDataWithProductSearch();
  }

  int select = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.filterSearch.tr),
        actions: [
        // select==0?SizedBox():GestureDetector(
        //     onTap: ()async{
        //
        //      var data = await Get.to(RegionalSearchPage());
        //      print(data);
        //      print(data);
        //      print(data);
        //      print(data);
        //
        //      if(data != null){
        //        requestDataWithSupplierSearch(location_id: data['location_id'],city_pid: data['pid'],
        //            city_cid: data['cityId'],city_id: data['id']);
        //      }
        //     },
        //     child: Container(
        //       margin: EdgeInsets.only(right: 15),
        //       height: 35,
        //       width: 35,
        //       alignment: Alignment.center,
        //       decoration: const BoxDecoration(
        //         color: kDTCloud50,
        //         borderRadius: BorderRadius.all(Radius.circular(5))
        //       ),
        //       child: Image.asset('images/filter_icon.png',width: 15,height: 15,),
        //     ),
        //   )
        ],
      ),
      body: Column(
        children: [
          Container(
            width: Get.width,
            height: 45,
            child: TabBar(
              onTap: (value){
                print('${value}');
                select = value;
                if(value == 0){
                  requestDataWithSearchHistory(1);
                  requestDataWithProductSearch();
                }else if(value==1){

                }else {
                  requestDataWithSearchHistory(2);
                  requestDataWithSupplierSearch();
                }
                setState(() {

                });
              },
                controller: 
                _tabController, tabs: [
                  Text(I18nContent.product.tr),
                  Text(I18nContent.post.tr),
                  Text(I18nContent.supplier.tr),
            ],
             ),
          ),
          Expanded(
              child: TabBarView(
                  controller: _tabController,
                  physics: NeverScrollableScrollPhysics(),
                  children: [
                    Column(
                      children: [
                        Container(
                          alignment: Alignment.topCenter,
                          height: 90,
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.only(left: 15),
                            margin: const EdgeInsets.only(left: 15, right: 15,top: 20,),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(Radius.circular(25)),
                              color: AppColor.searchBgColor,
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
                                      controller: productSearchController,
                                      onSubmitted: (value){
                                        // if(productSearchController.text.isEmpty){
                                        //   return;
                                        // }
                                        page = 1;
                                        requestDataWithProductSearch();
                                        requestDataWithSearchHistory(1);
                                      },
                                      textInputAction: TextInputAction.search,
                                      style: const TextStyle(fontSize: 16),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        isCollapsed: true,
                                        hintText: I18nContent.productSearch.tr,
                                      ),
                                    )) ,
                                GestureDetector(
                                  onTap: (){
                                    // if(productSearchController.text.isEmpty){
                                    //   return;
                                    // }
                                    page = 1;
                                    requestDataWithProductSearch();
                                    requestDataWithSearchHistory(1);
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(right:15 ),
                                    width: 70, height: 35,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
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
                        tagList.isEmpty?SizedBox(): Container(
                          padding: EdgeInsets.only(left: 20),
                          height: 44,
                          color: Colors.white,
                          width: Get.width,
                          child: ListView.builder(
                            padding: EdgeInsets.only(bottom: 5),
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context,index){
                              return GestureDetector(
                                onTap: (){
                                  page = 1;
                                  productSearchController.text = tagList[index]['name'];
                                  requestDataWithProductSearch();
                                },
                                child: Center(
                                  child: Container(
                                    constraints: BoxConstraints(
                                        minWidth: 60
                                    ),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.all(Radius.circular(8)),
                                        color: kDTCloud50,
                                        border: Border.all(color: kDTCloud700)
                                    ),
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.only(left: 10,right: 10,top: 5,bottom: 5),
                                    margin: EdgeInsets.only(left: 0,right: 5,top: 5),
                                    child: Row(
                                      children: [
                                        Text(tagList[index]['name'],style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                            color: kDTCloud700,fontWeight: FontWeight.w500
                                        ),),
                                        GestureDetector(
                                            onTap: (){

                                              requestDataWithHistoryDelete(tagList[index]['id']);
                                              requestDataWithSearchHistory(1);

                                            },
                                            child: Icon(Icons.close_rounded,size: 15,color: kDTCloud700,))
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },itemCount: tagList.length,),
                        ),
                        Expanded(child: productSearchList(),),
                        Container(
                          color: Colors.white,
                          height: 100,
                          child: Center(
                            child: MaterialButton(
                              onPressed: () {
                                // Get.to(CreateNotePadPage());
                                // requestDataWithUserList();

                                filterMessageArr.clear();

                                for(int i = 0;i<dataArr.length;i++){
                                  AddUserList model = dataArr[i];
                                  if(model.isSelect==true){
                                    filterMessageArr.add(model);
                                  }else if(model.isSelect==false){
                                    filterMessageArr.remove(model);
                                  }
                                }
                                if(filterMessageArr.isEmpty){
                                  BotToast.showText(text: '至少選擇一個供應商');
                                  return;
                                }
                                // print(filterMessageArr.length);
                                Get.to(FilterMessagePage(supplerSearchController.text,productTitle: productSearchController.text,
                                  arr: filterMessageArr,));
                              },
                              color: kDTCloud700,
                              minWidth: Get.width - 80,
                              height: 45,
                              shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.
                                  all(Radius.circular(22))),
                              child: filterMessageArr.isEmpty?Text('${I18nContent.select.tr} ${I18nContent.supplier.tr}',
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Colors.white),
                              ):Text(
                                '"${filterMessageArr.length}" ${I18nContent.select.tr} ${I18nContent.boardcast.tr}',
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    HomeSearchPage(),
                    Column(
                     children: [
                       Container(
                         alignment: Alignment.topCenter,
                         height: 90,
                         decoration: BoxDecoration(
                             color: Colors.white,
                             // boxShadow: [
                             //   BoxShadow(
                             //     color: Colors.grey.withOpacity(0.1),
                             //     spreadRadius: 2,
                             //     blurRadius: 5,
                             //     offset: Offset(0, 3), // 阴影的偏移量，可以调整阴影的位置
                             //   ),
                             // ]
                         ),
                         child: Container(
                           alignment: Alignment.center,
                           padding: const EdgeInsets.only(left: 15),
                           margin: const EdgeInsets.only(left: 15, right: 15,top: 20),
                           decoration: BoxDecoration(
                             borderRadius: const BorderRadius.all(Radius.circular(25)),
                             color: AppColor.searchBgColor,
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
                                     controller: supplerSearchController,
                                     onSubmitted: (value){
                                       // if(supplerSearchController.text.isEmpty){
                                       //   return;
                                       // }
                                       // requestDataWithUserList();
                                       supplierPage = 1;
                                       requestDataWithSearchHistory(2);
                                       requestDataWithSupplierSearch();
                                     },
                                     // onChanged: (value){
                                     //   if(supplerSearchController.text.isEmpty){
                                     //     return;
                                     //   }
                                     //   // requestDataWithUserList();
                                     //   requestDataWithSupplierSearch();
                                     // },
                                     textInputAction: TextInputAction.search,
                                     style: const TextStyle(fontSize: 16),
                                     decoration: InputDecoration(
                                       border: InputBorder.none,
                                       isCollapsed: true,
                                       hintText: I18nContent.supplierSearch.tr,
                                     ),
                                   )),
                               GestureDetector(
                                 onTap: (){
                                   supplierPage = 1;
                                   requestDataWithSupplierSearch();
                                   requestDataWithSearchHistory(2);
                                 },
                                 child: Container(
                                   width: 70, height: 35,
                                   margin: EdgeInsets.only(right: 15),
                                   alignment: Alignment.center,
                                   decoration: BoxDecoration(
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
                       tagList.isEmpty?SizedBox():Container(
                         height: 44,
                         width: Get.width ,
                         color: Colors.white,
                         padding: EdgeInsets.only(left: 20),
                         child: ListView.builder(
                           padding: EdgeInsets.only(bottom: 5),
                           scrollDirection: Axis.horizontal,
                           itemBuilder: (context,index){
                             return GestureDetector(
                               onTap: (){
                                 supplierPage = 1;
                                 supplerSearchController.text = tagList[index]['name'];
                                 requestDataWithSupplierSearch();
                               },
                               child: Center(
                                 child: Container(
                                   constraints: BoxConstraints(
                                       minWidth: 60
                                   ),
                                   decoration: BoxDecoration(
                                       borderRadius: BorderRadius.all(Radius.circular(8)),
                                       color: kDTCloud50,
                                       border: Border.all(color: kDTCloud700)
                                   ),
                                   alignment: Alignment.center,
                                   padding: EdgeInsets.only(left: 10,right: 10,top: 5,bottom: 5),
                                   margin: EdgeInsets.only(left: 0,right: 5,top: 5),
                                   child: Row(
                                     children: [
                                       Text('${tagList[index]['name']}',style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                           color: kDTCloud700,fontWeight: FontWeight.w500
                                       ),),
                                       GestureDetector(onTap: (){
                                         requestDataWithHistoryDelete(tagList[index]['id']);
                                         requestDataWithSearchHistory(2);
                                       },child: Icon(Icons.close,size: 15,color: kDTCloud700,),)
                                     ],
                                   ),
                                 ),
                               ),
                             );
                           },itemCount: tagList.length,),
                       ),
                       Expanded(child: supplierSearchList(),),
                       Container(
                         color: Colors.white,
                         height: 100,
                         child: Center(
                           child: MaterialButton(
                             onPressed: () {
                               // Get.to(CreateNotePadPage());
                               // requestDataWithUserList();

                               filterMessageArr1.clear();

                               for(int i = 0;i<supplierSearchArr.length;i++){
                                 SupplierSearchList model = supplierSearchArr[i];
                                 if(model.isSelect==true){
                                   filterMessageArr1.add(model);
                                 }else if(model.isSelect==false){
                                   filterMessageArr1.remove(model);
                                 }
                               }
                               if(filterMessageArr1.isEmpty){
                                 BotToast.showText(text: '至少選擇一個供應商');
                                 return;
                               }
                               // print(filterMessageArr.length);
                               Get.to(FilterMessagePage2(arr: filterMessageArr1,));
                             },
                             color: kDTCloud700,
                             minWidth: Get.width - 80,
                             height: 45,
                             shape: const RoundedRectangleBorder(
                                 borderRadius: BorderRadius.
                                 all(Radius.circular(22))),
                             child: filterMessageArr1.isEmpty?Text('${I18nContent.select.tr} ${I18nContent.supplier.tr}',
                               style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Colors.white),
                             ):Text(
                               '"${filterMessageArr1.length}" ${I18nContent.select.tr} ${I18nContent.boardcast.tr}',
                               style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Colors.white),
                             ),
                           ),
                         ),
                       )
                     ],
                   ),

          ])),
        ],
      ),
    );
  }

  Widget productSearchList(){
    return dataArr.isEmpty?
    NoDataPage(onTap: (){
      requestDataWithProductSearch();
    },): EasyRefresh(
        controller: easyRefreshController,
        onRefresh: ()async{
          if(productSearchController.text.isEmpty){
            return;
          }
          page = 1;
          requestDataWithProductSearch();
        },
        onLoad: ()async{
          page++;
          requestDataWithProductSearch();
        },
        child: ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemBuilder: (context,index){
          AddUserList model = dataArr[index];
      return GestureDetector(
        onTap: (){
          Get.to(SupplierMinePage(userId: model.id,));
        },
        child: Container(
          child: Column(
            children: [
              GestureDetector(
                child: Column(
                  children: [
                    SizedBox(height: 15,),
                    Container(
                      padding: const EdgeInsets.only(left: 15, right: 25),
                      // height: 75,
                      color: Colors.white,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Center(child:
                                Container(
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
                                        '${model.avatar}',fit: BoxFit.cover,
                                    progressIndicatorBuilder:
                                        (context, url, downloadProgress) =>
                                        CircularProgressIndicator(
                                            value: downloadProgress.progress),
                                    errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: Get.width -150,
                                    child: Text(
                                      '${model.supplierName}',style: Theme.of(context).
                                    textTheme.titleLarge,maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(height: 10,),
                                  Text(
                                      '${model.location??''}',style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                      color: kDTCloudGray)
                                  ),
                                  SizedBox(height: 5,),
                                  // productTag(model.productList!),

                                ],
                              )
                            ],
                          ),
                          GestureDetector(
                            onTap: (){
                              model.isSelect =! model.isSelect!;

                              filterMessageArr.clear();

                              for(int i = 0;i<dataArr.length;i++){
                                AddUserList model = dataArr[i];
                                if(model.isSelect==true){
                                  filterMessageArr.add(model);
                                }else if(model.isSelect==false){
                                  filterMessageArr.remove(model);
                                }
                              }
                              print(filterMessageArr);
                              print('object');
                              setState(() {

                              });
                            },
                            child:  Container(
                              height: 55,
                              width: 30,
                              child: model.isSelect == false?Image.asset(
                                'images/ic_filter_check.png',
                                width: 20,
                                height: 20,
                              ):
                              Image.asset('images/ic_check.png',width: 20,height: 20,color: kDTCloud500,),
                            )
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 15,),
                    model.productList!.isEmpty?SizedBox():Container(
                      height: 55,
                      width: Get.width-25,
                      child: ListView.builder(
                        padding: EdgeInsets.only(left: 15),
                        physics: ClampingScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context,a){
                          return GestureDetector(
                            onTap: (){
                              Get.to(HomeDetailPage(id: model.productList?[a].id,));
                            },
                            child: Container(
                              alignment: Alignment.center,
                              padding: EdgeInsets.all(5),
                              margin: EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                  border: Border.all(width: 0.5,color: kDTCloudGray),
                                  borderRadius: BorderRadius.all(Radius.circular(5))
                              ),
                              child: Text('${model.productList?[a].title}'),
                            ),
                          );
                        },itemCount: model.productList?.length??0,),
                    ),
                    Container(
                      height: 0.3,
                      color: kDTCloudGray,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },itemCount: dataArr.length,));
  }
  Widget productTag(List<ProductList> productList){

    List<String> name = [];
    for(int i = 0;i<productList.length;i++){
      name.add(productList[i].title!);
    }

    return Container(
      width: Get.width-150,
      child: SimpleTags(
        content: name,
        wrapSpacing: 4,
        wrapRunSpacing: 4,
        tagContainerPadding: EdgeInsets.all(6),
        onTagPress: (tag) {
          for(int i = 0;i<productList.length;i++){
            if(productList[i].title == tag){
              Get.to(HomeDetailPage(id:productList[i].id,));
            }
          }
        },
        tagContainerDecoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.all(
            Radius.circular(5),
          ),
        ),
      ),
    );
  }

  Widget supplierSearchList(){
    return supplierSearchArr.isEmpty?
    NoDataPage(onTap: (){

    },):
    EasyRefresh(
        controller: easyRefreshController1,
        onRefresh: ()async{
          supplierPage = 1;
          requestDataWithSupplierSearch();
        },
        onLoad: ()async{
          supplierPage++;
          requestDataWithSupplierSearch();
        },
        child: ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemBuilder: (context,index){
          SupplierSearchList model = supplierSearchArr[index];
          return GestureDetector(
            onTap: (){
              Get.to(SupplierMinePage(userId: model.id,));
            },
            child: Container(
              child: Column(
                children: [
                  GestureDetector(
                    child: Column(
                      children: [
                        SizedBox(height: 15,),

                        Container(
                          padding: const EdgeInsets.only(left: 15, right: 25),
                          // height: 75,
                          color: Colors.white,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Center(child:
                                  Container(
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
                                          '${model.avatar}',fit: BoxFit.cover,
                                      progressIndicatorBuilder:
                                          (context, url, downloadProgress) =>
                                          CircularProgressIndicator(
                                              value: downloadProgress.progress),
                                      errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                    ),
                                  ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: Get.width -150,
                                        child: Text(
                                          '${model.supplierName}',style: Theme.of(context).
                                        textTheme.titleLarge,maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      SizedBox(height: 10,),
                                      Text(
                                          '${model.location??''}',style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                          color: kDTCloudGray)
                                      ),
                                      SizedBox(height: 5,),
                                      // productTag(model.productList!),

                                    ],
                                  )
                                ],
                              ),
                              GestureDetector(
                                  onTap: (){
                                    model.isSelect =! model.isSelect!;

                                    filterMessageArr1.clear();

                                    for(int i = 0;i<supplierSearchArr.length;i++){
                                      SupplierSearchList model = supplierSearchArr[i];
                                      if(model.isSelect==true){
                                        filterMessageArr1.add(model);
                                      }else if(model.isSelect==false){
                                        filterMessageArr1.remove(model);
                                      }
                                    }
                                    print(filterMessageArr);
                                    print('object');
                                    setState(() {

                                    });
                                  },
                                  child:  Container(
                                    height: 55,
                                    width: 30,
                                    child: model.isSelect == false?Image.asset(
                                      'images/ic_filter_check.png',
                                      width: 20,
                                      height: 20,
                                    ):
                                    Image.asset('images/ic_check.png',width: 20,height: 20,color: kDTCloud500,),
                                  )
                              )
                            ],
                          ),
                        ),
                        SizedBox(height: 15,),
                        Container(
                          height: 0.3,
                          color: kDTCloudGray,
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },itemCount:supplierSearchArr.length,)
    );
  }


}
