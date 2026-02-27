import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/home_modules/home_detail_page.dart';
import 'package:food_buyer/pages/home_modules/home_model.dart';
import 'package:food_buyer/pages/home_modules/home_search_modules/home_search_page.dart';
import 'package:food_buyer/pages/home_modules/number_format_util.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:food_buyer/utils/time_ago.dart';
import 'package:get/get.dart';
import 'package:bubble_tab_indicator/bubble_tab_indicator.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:like_button/like_button.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../components/zhihu_swiper_pagination.dart';
import '../../utils/image_utile.dart';
import '../filter_search_module/filter_search_page.dart';
import '../login_modules/cate_modules/cate_page.dart';
import '../login_modules/select_region_modules/select_region_page.dart';

import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );

  int page = 1;
  List dataArr = [];
  List heightArr = [];

  String order = 'latest';
  var cateId = 0;
  requestDataWithList() async {
    var params = {
      'page': page,
      'page_size': 20,
      'is_product': '',
      'supplier_id': '',
      'cate_id': cateId,
      // 'order':order, //对应 all,latest,most
    };

    var json = await DioManager().kkRequest(
        await PersistentStorage().getStorage('token') == null
            ? Address.homeList
            : Address.v1homeList,
        bodyParams: params);
    HomeModel model = HomeModel.fromJson(json);

    if (page == 1) {
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.fail);
    } else if (model.data!.list!.isEmpty) {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }

    setState(() {});
  }

  CateModel? _cateModel;
  requestDataWithCateList() async {
    var json = await DioManager().kkRequest(Address.supplierCate2);

    CateModel model = CateModel.fromJson(json);

    _cateModel = model;

    _cateModel!.data!.list!
        .insert(0, CateList(cateId: 0, cateName: I18nContent.all.tr));

    tabController =
        TabController(length: _cateModel!.data!.list!.length, vsync: this);

    for (int i = 0; i < _cateModel!.data!.list!.length; i++) {
      _tabs.add(_cateModel!.data!.list![i].cateName);
    }

    print('object ==== ${_tabs} id === ${_cateModel!.data!.list![0].cateId}');

    setState(() {});
  }

  List _tabs = [];

  //  List _tabs = [
  //   I18nContent.latest,
  //   I18nContent.recommend,
  //   I18nContent.mostView,
  // ];
  TabController? tabController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithList();
    requestDataWithCateList();
    tabController = TabController(length: _tabs.length, vsync: this);
    requestDataWithBanner();
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    //
    //
    // });
  }

  requestDataWithBanner() async {
    var json = await DioManager().kkRequest(Address.homeBanner);
    // if(json['data']['pic'] ==null){
    //   return;
    // }
    popUpAd(json);
  }

  popUpAd(var json) {
    Get.dialog(Center(
      child: SizedBox(
        width: Get.width,
        height: Get.height / 1.5,
        child: Material(
          type: MaterialType.card,
          child: Container(
            child: Stack(
              children: [
                SizedBox(
                  // height: 400,
                  width: Get.width,
                  child: Swiper(
                    autoplay: false,
                    // pagination: const SwiperPagination(alignment: Alignment.bottomCenter),
                    itemCount: json['data']['list'].length,
                    itemBuilder: (context, index) {
                      return CachedNetworkImage(
                          fit: BoxFit.cover,
                          height: Get.height / 1.5,
                          width: Get.width,
                          progressIndicatorBuilder:
                              (context, url, downloadProgress) => Center(
                                    child: SizedBox(
                                      width: 50,
                                      height: 50,
                                      child: CircularProgressIndicator(
                                          value: downloadProgress.progress),
                                    ),
                                  ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                          // imageUrl: '${Address.storage}/${json['data']['list'][index]['pic']}');
                          imageUrl:
                              '${Address.storage}/${json['data']['list'][index]['pic']}');
                    },
                    pagination: const SwiperPagination(
                      alignment: Alignment.bottomRight,
                      margin: EdgeInsets.fromLTRB(0, 0, 15, 10),
                      builder: DotSwiperPaginationBuilder(
                          color: Colors.black54, activeColor: Colors.white),
                    ),
                    // pagination: ZhiHuSwiperPagination(),
                  ),
                ),

                Container(
                  width: Get.width,
                  height: 60,
                  // color: Colors.red,
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(top: 5, right: 5),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                      color: kDTCloud500,
                    ),
                    child: IconButton(
                      onPressed: () {
                        // print('object');
                        // Get.back();
                        // Get.back();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(
                        Icons.close,
                        size: 25,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Text('广告',style: Theme.of(context).textTheme.headlineMedium,),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
              color: Colors.white,
              width: Get.width,
              padding: const EdgeInsets.only(left: 15, right: 15),
              height: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'images/ic_log.png',
                        width: 40,
                        height: 40,
                      ),
                      Text(
                        I18nContent.appTitleLabel,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 22),
                      ),
                      SizedBox(
                        width: 5,
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () async {
                      Get.to(const FilterSearchPage());
                    },
                    child: Center(
                      child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(5))),
                          child: const Icon(Icons.search)),
                    ),
                  ),
                ],
              )),
          buildTabBar(),
          Expanded(
              child: Container(
            padding: const EdgeInsets.all(0),
            color: Colors.grey[200],
            child: EasyRefresh(
              controller: easyRefreshController,
              onRefresh: () async {
                page = 1;
                requestDataWithList();
              },
              onLoad: () async {
                page++;
                requestDataWithList();
              },
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  dataArr.isEmpty == true
                      ? SliverToBoxAdapter(
                          child: SizedBox(
                              height: Get.height / 2,
                              child: NoDataPage(
                                onTap: () {
                                  // page = 1;
                                  // requestDataWithList();
                                },
                              )),
                        )
                      : SliverFillRemaining(
                          child: waterFallList(),
                        ),
                ],
              ),
            ),
          ))
        ],
      ),
    );
  }

  Widget buildTabBar() {
    return Container(
      // color: Colors.red,
      margin: const EdgeInsets.only(right: 10, left: 10, bottom: 0),
      child: TabBar(
        onTap: (index) {
          page = 1;
          cateId = _cateModel!.data!.list![index].cateId!;
          requestDataWithList();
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
        indicatorWeight: 5,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const BubbleTabIndicator(
          indicatorHeight: 45.0,
          indicatorColor: kDTCloud700,
          tabBarIndicatorSize: TabBarIndicatorSize.tab,
          // Other flags
          indicatorRadius: 8,
          insets: EdgeInsets.all(0),
        ),
        isScrollable: true,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        unselectedLabelColor: Colors.black,
        labelColor: Colors.white,
        // tabs: _tabs.map((String name) => Tab(text: name)).toList(),
        tabs: _tabs
            .map((e) => Tab(
                  text: e,
                ))
            .toList(),
        controller: tabController,
        tabAlignment: TabAlignment.start,
      ),
    );
  }

  Widget waterFallList() {
    return MasonryGridView.count(
      // shrinkWrap: true,
      // physics: NeverScrollableScrollPhysics(),
      // crossAxisCount: 2,
      // physics: ClampingScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      cacheExtent: 500,
      padding: const EdgeInsets.only(left: 10, right: 10, top: 5),
      itemBuilder: (context, index) {
        HomeList model = dataArr[index];

        return model.resType == 0
            ? GestureDetector(
                onTap: () {
                  // Get.to(YouTubePlayerPage(ids: '',));
                  Get.to(HomeDetailPage(
                    id: model.id,
                  ));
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
                          width: Get.width / 2,
                          padding: const EdgeInsets.only(right: 5),
                          child: Row(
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
                                    width: 100,
                                    child: Text(
                                      '${model.supplier_name}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall!
                                          .copyWith(color: kDTCloudGray),
                                    ),
                                  ),
                                ],
                              ),
                              // Row(
                              //   children: [
                              //     Image.asset('images/ic_like.png',width: 20,height: 20,
                              //     color: kDTCloudGray,),
                              //     const SizedBox(width: 5,),
                              //     Text(formatNumber(model.zanCount!),style: Theme.of(context).
                              //       textTheme.labelLarge!.copyWith(
                              //       color: kDTCloudGray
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
                  Get.to(HomeDetailPage(
                    id: model.id!,
                  ));
                },
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  // height: model.height,
                  // height: 300,

                  decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(5))),
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      model.resType == 3
                          ? const SizedBox()
                          : CachedNetworkImage(
                              imageUrl: '${Address.storage}'
                                  '/${model.res?.split(',')[0]}',
                              fit: BoxFit.cover,
                              width: Get.width,
                              height: 150,
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                      const SizedBox(
                        height: 5,
                      ),
                      Container(
                        padding: const EdgeInsets.only(left: 10, right: 10),
                        child: Text(
                          '${model.title}',
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 2,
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
                      GestureDetector(
                        onTap: () {
                          print('object');
                        },
                        child: Container(
                          width: Get.width / 2,
                          padding: const EdgeInsets.only(
                              left: 8, right: 5, bottom: 5),
                          child: Row(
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
                                  SizedBox(
                                    width: 50,
                                    child: Text(
                                      '${model.supplier_name}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall!
                                          .copyWith(
                                              color: kDTCloudGray,
                                              fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  LikeButton(
                                    size: 20,
                                    isLiked: model.isZan == 1 ? true : false,
                                    onTap: (bool isLiked) async {
                                      if (model.isZan == 0) {
                                        final bool success =
                                            await requestDataWithLike(model.id);
                                        requestDataWithList();
                                        return success ? !isLiked : isLiked;
                                      } else {
                                        final bool success =
                                            await requestDataWithCancelLike(
                                                model.id);
                                        requestDataWithList();
                                        return success ? isLiked : !isLiked;
                                      }
                                      // return !isLiked;
                                    },
                                  ),
                                  const SizedBox(
                                    width: 1,
                                  ),
                                  Text(
                                    NumberFormatUtil.formatCount(
                                        model.zanCount ?? 0),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge!
                                        .copyWith(color: kDTCloudGray),
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
      },
      itemCount: dataArr.length, crossAxisCount: 2,
    );
  }

  /// 點贊
  Future requestDataWithLike(var id, [int replyId = 0]) async {
    var params = {
      'post_id': id,
      'reply_id': replyId,
    };
    var json =
        await DioManager().kkRequest(Address.postLike, bodyParams: params);

    bool like;
    if (json['code'] == 200) {
      like = true;
    } else {
      like = false;
    }
    return like;
  }

  /// 取消點贊
  Future requestDataWithCancelLike(var id, [int replyId = 0]) async {
    var params = {
      'post_id': id,
      'reply_id': replyId,
    };
    var json = await DioManager()
        .kkRequest(Address.postDeleteLike, bodyParams: params);

    bool like;
    if (json['code'] == 200) {
      BotToast.showText(text: '取消了點贊');
      like = true;
    } else {
      like = false;
    }
    return like;
  }
}
