import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/home_modules/home_search_modules/home_search_model.dart';
import 'package:food_buyer/pages/home_modules/home_search_modules/search_history_model.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
import '../../../common/colors.dart';
import '../../../common/foodbuyer_colors.dart';
import '../../../utils/time_ago.dart';
import '../home_detail_page.dart';

class HomeSearchPage extends StatefulWidget {
  const HomeSearchPage({Key? key}) : super(key: key);

  @override
  State<HomeSearchPage> createState() => _HomeSearchPageState();
}

class _HomeSearchPageState extends State<HomeSearchPage> {

  final TextEditingController _editingController = TextEditingController();

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );
  int page1 = 1;
  List dataArr = [];

  /// 搜索
  requestDataWithSearch()async{
    var params = {
      'page':page1,
      'keyword':_editingController.text,
      'page_size':10
      // 'tag':''
    };
    var json = await DioManager().kkRequest(Address.postSearch,bodyParams: params);
    HomeSearchModel model = HomeSearchModel.fromJson(json);
    if (page1 == 1) {
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    requestDataWithSearchHistory();
    setState(() {});
  }

  /// 搜索歷史
  List<Map> tagList = [];
  requestDataWithSearchHistory()async{

    var params = {
      'type':0
    };
    var json = await DioManager().kkRequest(Address.searchHistory,bodyParams: params);

    SearchHistoryModel model = SearchHistoryModel.fromJson(json);

    tagList.clear();

    // print(model.data!.list!.map((e) => e.keyword).toList());

    for(int i = 0;i<model.data!.list!.length;i++){

      var params = {
        'name':model.data!.list![i].keyword,
        'id':model.data!.list![i].id,
      };

      tagList.add(params);
    }

    // List<String> s  = model.data!.list!.map((e) => e.keyword!).toList();
    // tagList = s;
    setState(() {

    });
  }


  /// 删除搜索记录
  requestDataWithHistoryDelete(var id)async{
    var params = {
      'id': id,
    };
    var json = await DioManager().kkRequest(Address.searchHistoryDelete,bodyParams: params);
    requestDataWithSearchHistory();
  }




  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithSearchHistory();
    requestDataWithSearch();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text(I18nContent.searchChat.tr),
      // ),
      body: Column(
        children: [
          Container(
            // height: 60,
            // color: Colors.red,
            margin: const EdgeInsets.all(0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  alignment: Alignment.topCenter,
                  height: 80,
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
                              controller: _editingController,
                              onSubmitted: (value){
                                if(_editingController.text.isEmpty){
                                  return;
                                }
                                page1 = 1;
                                requestDataWithSearch();
                                requestDataWithSearchHistory();
                              },
                              // onChanged: (value){
                              //   if(productSearchController.text.isEmpty){
                              //     return;
                              //   }
                              //   requestDataWithProductSearch();
                              // },
                              textInputAction: TextInputAction.search,
                              style: const TextStyle(fontSize: 16),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                                hintText: I18nContent.post.tr,
                              ),
                            )),
                        GestureDetector(
                          onTap: (){
                            if(_editingController.text.isEmpty){
                              return;
                            }
                            page1 = 1;
                            requestDataWithSearch();
                            requestDataWithSearchHistory();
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

                // TextField(
                //   controller: _editingController,
                //   onChanged: (value){
                //     // _editingController.text = value;
                //     // requestDataWithSearch();
                //   },
                //   onSubmitted: (value){
                //     if(value == ''){
                //       return;
                //     }
                //     page1 = 1;
                //     requestDataWithSearch();
                //   },
                //   textInputAction: TextInputAction.search,
                //   decoration: InputDecoration(
                //       hintText: I18nContent.searchPost.tr,
                //   ),
                // ),
                // SizedBox(height: 5,),
                // Text(I18nContent.searchHistory.tr),
                SizedBox(height: 5,),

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
                          page1 = 1;
                          _editingController.text = tagList[index]['name'];
                          requestDataWithSearch();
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

                                  },
                                  child: Icon(Icons.close,size: 15,color: kDTCloud700,),
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },itemCount: tagList.length,),
                ),

                // Wrap(
                //   spacing: 10,
                //   runSpacing: 10,
                //   children: tagWidget(),
                // )
              ],
            ),
          ),
          Expanded(child: Container(
            padding: const EdgeInsets.all(0),
            color: Colors.grey[200],
            child: EasyRefresh(
              controller: easyRefreshController,
              onRefresh: () async {
                page1 = 1;
                requestDataWithSearch();
              },
              onLoad: ()async{
                page1++;
                requestDataWithSearch();
              },
              child: CustomScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverFillRemaining(
                    child:dataArr.isEmpty?
                    NoDataPage():
                    waterFallList(),
                  ),
                ],
              ),
            ),
          ))
        ],
      ),
    );
  }

  List<Widget> tagWidget(){
    List<Widget> page = [];
    int s = tagList.length;
    // if(s >=5){
    //   s = 5;
    // }
    for(int i = 0;i<s;i++){
      page.add(GestureDetector(
        onTap: (){
          page1 = 1;

          _editingController.text = tagList[i]['name'];
          requestDataWithSearch();
        },
        child: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(5)),
            color: kDTCloud100
          ),
          padding: const EdgeInsets.all(10),
          child: Text('${tagList[i]}'),
        ),
      ));
    }
    return page;
  }

  Widget waterFallList() {
    return MasonryGridView.builder(
      // shrinkWrap: true,
      // physics: NeverScrollableScrollPhysics(),
      // crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      padding: const EdgeInsets.only(left: 10, right: 10, top: 5),
      itemBuilder: (context, index) {
        HomeSearchList model = dataArr[index];
        return model.resType == 0
            ? GestureDetector(
          onTap: () {
            // Get.to(YouTubePlayerPage(ids: '',));
            Get.to(HomeDetailPage(id: model.id,));
          },
          child: Container(
            // height: 100,
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(5))),
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(5))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    '${model.title}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  // SizedBox(
                  //   height: 5,
                  // ),
                  // Text(
                  //   '${model.body}',
                  //   style: Theme.of(context).textTheme.bodySmall,
                  // ),
                  const SizedBox(
                    height: 5,
                  ),
                  Container(
                    width: Get.width/2,
                    padding: const EdgeInsets.only(right: 5),
                    child:  Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                borderRadius:
                                BorderRadius.all(Radius.circular(25)),
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: CachedNetworkImage(
                                imageUrl:
                                '${Address.storage}/${model.avatar}',
                                fit: BoxFit.cover,
                                progressIndicatorBuilder: (context, url,
                                    downloadProgress) =>
                                    CircularProgressIndicator(
                                        value: downloadProgress.progress),
                                errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                              ),
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Container(
                              width: Get.width/2 -100,
                              child: Text(
                                '${model.nickName}',
                                style:Theme.of(context).textTheme.labelSmall!.copyWith(
                                    color: kDTCloudGray
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Row(
                        //   children: [
                        //     Image.asset('images/ic_like.png',width: 20,height: 20,
                        //       color: kDTCloudGray,),
                        //     const SizedBox(width: 5,),
                        //     Text(formatNumber(model.zanCount!),style: Theme.of(context).
                        //     textTheme.labelLarge!.copyWith(
                        //         color: kDTCloudGray
                        //     ),)
                        //   ],
                        // )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        )
            : GestureDetector(
          onTap: () {
            Get.to(HomeDetailPage(id: model.id!,));
          },
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(5))),
            // height: 330,

            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                model.resType==3?const SizedBox():
                CachedNetworkImage(
                  imageUrl: '${Address.storage}'
                      '/${model.res?.split(',')[0]}',
                  // height: 220,
                  fit: BoxFit.cover,
                ),
                const SizedBox(
                  height: 5,
                ),
                Container(
                  padding: const EdgeInsets.only(left: 10,right: 10),
                  child: Text(
                    '${model.title}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                // Container(
                //   padding: const EdgeInsets.only(left: 5,),
                //   child: Text(
                //     '${model.body}',
                //     style: Theme.of(context).textTheme.bodySmall,
                //   ),
                // ),
                // const SizedBox(
                //   height: 5,
                // ),
                Container(
                  width: Get.width/2,
                  padding: const EdgeInsets.only(left: 8,right: 5,bottom: 5),
                  child:  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              borderRadius:
                              BorderRadius.all(Radius.circular(25)),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: CachedNetworkImage(
                              imageUrl:
                              '${Address.storage}/${model.avatar}',fit: BoxFit.cover,
                              progressIndicatorBuilder: (context, url,
                                  downloadProgress) =>
                                  CircularProgressIndicator(
                                      value: downloadProgress.progress),
                              errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Container(
                            width: Get.width/2 - 100,
                            child: Text(
                              '${model.nickName}',maxLines: 1,overflow: TextOverflow.ellipsis,
                              style:Theme.of(context).textTheme.labelSmall!.copyWith(
                                  color: kDTCloudGray
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Row(
                      //   children: [
                      //     Image.asset('images/ic_like.png',width: 20,height: 20,
                      //       color: kDTCloudGray,),
                      //     const SizedBox(width: 5,),
                      //     Text('${model.zanCount}',style: Theme.of(context).
                      //     textTheme.labelLarge!.copyWith(
                      //         color: kDTCloudGray
                      //     ),)
                      //   ],
                      // )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      }, gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2
    ),itemCount: dataArr.length,
    );
  }
}
