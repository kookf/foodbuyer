import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:food_buyer/components/not_data_page.dart';
import '../../../common/colors.dart';
import '../../../lang/message.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/persisten_storage.dart';
import '../../home_modules/home_model.dart';
import '../../home_modules/post_create_page.dart';
import '../commodity_managetment_modules/edit_post_page.dart';
import 'package:get/get.dart';

class PostPage extends StatefulWidget {

  var supplier_id;
  PostPage(this.supplier_id,{Key? key}) : super(key: key);

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );

  int page = 1;
  List dataArr = [];
  requestDataWithList()async{
    var params = {
      'page':page,
      'page_size':2000,
      'supplier_id':widget.supplier_id,
      'cate_id':'',
      'keyword':postSearch.text

    };
    var json = await DioManager().kkRequest(Address.supplierPostList,bodyParams: params);
    HomeModel model = HomeModel.fromJson(json);
    if (page == 1) {
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.fail);

    } else if(model.data!.list!.isEmpty) {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }

    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithList();
  }

  @override


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(I18nContent.postManagement.tr),
        ),
        body: Column(
          children: [
            Expanded(child: EasyRefresh(
              child: postList(),
              // ListView.builder(
              //   itemBuilder: (context,index){
              //   HomeList model = dataArr[index];
              //   return GestureDetector(
              //     onTap: ()async{
              //
              //       var data = await Get.to(EditPostPage(is_product:0,id: model.id,restype: model.resType,
              //         title: model.title,body: model.body,cate_ids: model.cate_ids,
              //         imagePath: model.res,cate_names: model.cate_names,));
              //       if(data == 'refresh'){
              //         requestDataWithList();
              //       }
              //     },
              //     child: Column(
              //       children: [
              //         Container(
              //             child: ListTile(
              //               title: Text('${model.title}'),
              //               trailing: const Icon(Icons.arrow_forward_ios,size: 15,),)
              //         ),
              //         Container(
              //           height: 1,
              //           width: Get.width,
              //           color: Colors.grey.shade200,
              //         )
              //       ],
              //     ),
              //   );
              // },itemCount: dataArr.length,),
            ),),
            GestureDetector(
              onTap: ()async{
                var data = await Get.to(PostCreatePage(0));
                if(data == 'refresh'){
                  requestDataWithList();
                }
              },
              child: Container(
                color: Colors.white,
                height: 80,
                margin: EdgeInsets.only(bottom: kBottomNavigationBarHeight),
                child: Center(
                  child: Container(
                    height: 65,
                    margin: EdgeInsets.only(left: 35, right: 25),
                    padding: EdgeInsets.only(right: 0),
                    child: DottedBorder(
                      color: Colors.grey,
                      borderType: BorderType.RRect,
                      radius: Radius.circular(4),
                      strokeWidth: 0.5,
                      child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  I18nContent.createPost.tr,
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.smallTextColor,
                                      fontWeight: FontWeight.w600),
                                ),
                                SizedBox(
                                  width: 25,
                                ),
                                Image.asset(
                                  'images/ic_add.png',
                                  width: 25,
                                  height: 25,
                                ),
                              ],
                            ),
                          )),
                    ),
                  ),
                ),
              ),
            )
          ],
        )
    );
  }

  TextEditingController postSearch = TextEditingController();
  /// post 列表
  Widget postList() {
    return Column(
      children: [

        Expanded(child: Column(
          children: [
            Container(
              // alignment: Alignment.topCenter,
              height: 70,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(left: 15),
                margin: const EdgeInsets.only(left: 15, right: 15,top: 10,bottom: 10),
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
                          controller: postSearch,
                          onSubmitted: (value){
                            // if(productSearchController.text.isEmpty){
                            //   return;
                            // }
                            requestDataWithList();
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          textInputAction: TextInputAction.search,
                          style: const TextStyle(fontSize: 16),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            hintText: I18nContent.searchPost.tr,
                          ),
                        )) ,
                    GestureDetector(
                      onTap: (){
                        // if(productSearchController.text.isEmpty){
                        //   return;
                        // }
                        requestDataWithList();
                        FocusManager.instance.primaryFocus?.unfocus();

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
            dataArr.isEmpty?NoDataPage(
              onTap: (){
                requestDataWithList();
              },
            ):  Expanded(
              child: MasonryGridView.builder(
                shrinkWrap: true,
                // physics: NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                padding: const EdgeInsets.only(left: 10, right: 10, top: 5,
                    bottom: kBottomNavigationBarHeight),
                itemBuilder: (context, index) {
                  HomeList model = dataArr[index];
                  return model.resType == 0
                      ? GestureDetector(
                    onTap: ()async {

                      var data = await Get.to(EditPostPage(is_product:0,id: model.id,restype: model.resType,
                        title: model.title,body: model.body,cate_ids: model.cate_ids,
                        imagePath: model.res,cate_names: model.cate_names,));
                      if(data == 'refresh'){
                        requestDataWithList();
                      }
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
                                      SizedBox(
                                        width: Get.width - 270,
                                        child: Text(
                                          '${model.nickName}',
                                          style:Theme.of(context).textTheme.labelSmall!.copyWith(
                                              color: kDTCloudGray
                                          ),maxLines: 1,overflow: TextOverflow.ellipsis,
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
                    onTap: ()async {
                      var data = await Get.to(
                          EditPostPage(
                        is_product:0,id: model.id,restype: model.resType,
                        title: model.title,body: model.body,cate_ids: model.cate_ids,
                        imagePath: model.res,cate_names: model.cate_names,
                        titleEn: model.title_en,));

                      if(data == 'refresh'){
                        requestDataWithList();
                      }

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
                            errorWidget: (context, url, error) =>
                            const Icon(Icons.error),fit: BoxFit.cover,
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
                                        '${Address.storage}/${model.avatar}',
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
                                    SizedBox(
                                      width: Get.width /2-60,
                                      child: Text(
                                        '${model.nickName}',
                                        style:Theme.of(context).textTheme.labelSmall!.copyWith(
                                            color: kDTCloudGray
                                        ),maxLines: 1,overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                // Row(
                                //   children: [
                                //     model.isZan==1?
                                //     Image.asset('images/ic_zan-select.png',width: 20,height: 20,
                                //       color: Colors.red,):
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
                },
                gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2
                ),itemCount: dataArr.length,
              ),
            ),
          ],
        )),
      ],
    );
  }
}
