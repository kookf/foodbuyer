import 'package:bot_toast/bot_toast.dart';
import 'package:bubble_tab_indicator/bubble_tab_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/filter_search_module/supplier_info_model.dart';
import 'package:food_buyer/pages/mine_modules/user_info_model.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/foodbuyer_colors.dart';
import '../../common/style.dart';
import '../../services/address.dart';
import '../../services/dio_manager.dart';
import '../../utils/time_ago.dart';
import '../chat_modules/components/body.dart';
import '../home_modules/home_detail_page.dart';
import '../home_modules/home_model.dart';
import 'account_profile_page.dart';
import 'cate_post_model.dart';
import 'cate_product_model.dart';

class SupplierMinePage extends StatefulWidget {
  int? userId;

  SupplierMinePage({this.userId, Key? key}) : super(key: key);

  @override
  State<SupplierMinePage> createState() => _SupplierMinePageState();
}

final List<String> _tabs = <String>[
  I18nContent.product,
  I18nContent.post,
  I18nContent.about,
];
TabController? tabController;

class _SupplierMinePageState extends State<SupplierMinePage>
    with TickerProviderStateMixin {
  TabController? cateProductTabController;
  TabController? catePostTabController;

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );

  int selectIndex = 0;

  // SupplierInfoModel? _supplierInfoModel;
  // requestDataWithInfo()async{
  //   var params = {
  //     'supplier_id':widget.supplierId,
  //   };
  //   var json = await DioManager().kkRequest(Address.supplierInfo,bodyParams: params);
  //   SupplierInfoModel model = SupplierInfoModel.fromJson(json);
  //   _supplierInfoModel = model;
  //
  //   requestDataWithCateProduct(_supplierInfoModel?.data?.id);
  //   requestDataWithCatePost(_supplierInfoModel?.data?.id);
  //   setState(() {
  //
  //   });
  // }

  UserInfoModel? _userInfoModel;
  requestDataWithUserInfo() async {
    var params = {
      'user_id': widget.userId,
    };
    var json =
        await DioManager().kkRequest(Address.userInfo, bodyParams: params);

    UserInfoModel model = UserInfoModel.fromJson(json);

    _userInfoModel = model;
    requestDataWithCateProduct(_userInfoModel?.data?.userId);
    requestDataWithCatePost(_userInfoModel?.data?.userId);
    requestDataWithProductList(_userInfoModel?.data?.supplier?.supplierId);
    // SupplierInfoModel model = SupplierInfoModel.fromJson(json);
    // _supplierInfoModel = model;
    //
    // requestDataWithCateProduct(_supplierInfoModel?.data?.id);
    // requestDataWithCatePost(_supplierInfoModel?.data?.id);
    setState(() {});
  }

  List dataArr = [];
  int page = 1;
  requestDataWithProductList(var supplierId, {var cate_id}) async {
    var params = {
      'supplier_id': supplierId,
      'page': page,
      'page_size': 2000,
      'cate_id': cate_id,
      'keyword': productSearch.text
    };
    var json = await DioManager()
        .kkRequest(Address.supplierProductList, params: params);
    HomeModel model = HomeModel.fromJson(json);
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
    setState(() {});
  }

  List dataPostArr = [];
  int postPage = 1;
  requestDataWithPostList({var cate_id}) async {
    var params = {
      'supplier_id': _userInfoModel?.data?.supplier?.supplierId,
      'page': postPage,
      'page_size': 2000,
      'cate_id': cate_id,
      'keyword': postSearch.text
    };
    var json =
        await DioManager().kkRequest(Address.supplierPostList, params: params);
    HomeModel model = HomeModel.fromJson(json);
    if (page == 1) {
      dataPostArr.clear();
      dataPostArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataPostArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    setState(() {});
  }

  /// 创建一个聊天室
  requestDataWithCreateChat(int targetId) async {
    var params = {'target_id': targetId};
    var json =
        await DioManager().kkRequest(Address.chatCreate, bodyParams: params);
    if (json['code'] == 200) {
      BotToast.showText(text: json['message']);
      // Get.back(result: 'refresh');
      Get.to(ChatPage(
        json['data']['room_key'],
        target_name: json['data']['target_name'],
        addUser: true,
      ));
    } else {
      BotToast.showText(text: json['message']);
    }
  }

  /// 关注供应商
  requestDataWithFollow(var target_id) async {
    var params = {'target_id': target_id};
    var json = await DioManager()
        .kkRequest(Address.supplierFollow, bodyParams: params);
    requestDataWithUserInfo();
  }

  /// 取消关注供应商
  requestDataWithCancelFollow(var target_id) async {
    var params = {'target_id': target_id};
    var json = await DioManager()
        .kkRequest(Address.supplierFollowDelete, bodyParams: params);
    requestDataWithUserInfo();
  }

  CateProductModel? _cateProductModel;
  requestDataWithCateProduct(var userId) async {
    var params = {'page': 1, 'page_size': 2000, 'user_id': userId};
    var json =
        await DioManager().kkRequest(Address.cateProduct, bodyParams: params);
    CateProductModel model = CateProductModel.fromJson(json);

    model.data!.list!.insert(0, CateProductList(cateName: '全部', cateId: ''));

    _cateProductModel = model;

    cateProductTabController =
        TabController(length: model.data!.list!.length, vsync: this);

    setState(() {});
  }

  CatePostModel? _catePostModel;
  requestDataWithCatePost(var userId) async {
    var params = {
      'page': 1,
      'page_size': 2000,
      'user_id': userId,
    };
    var json =
        await DioManager().kkRequest(Address.catePost, bodyParams: params);
    CatePostModel model = CatePostModel.fromJson(json);

    model.data!.list!.insert(0, CatePostList(cateName: '全部', cateId: ''));

    _catePostModel = model;

    catePostTabController =
        TabController(length: model.data!.list!.length, vsync: this);

    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithUserInfo();

    tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: NestedScrollView(
        floatHeaderSlivers: true,
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Container(
                // color: Colors.redAccent,
                // height: Get.height / 3 + 55 ,
                constraints: BoxConstraints(
                  maxHeight: Get.height / 3 + 70,
                  minHeight: Get.height / 3 + 45,
                ),
                child: Stack(
                  children: [
                    _userInfoModel?.data?.profileBg == null ||
                            _userInfoModel?.data?.profileBg == ''
                        ? Container(
                            width: Get.width,
                            height: 200,
                            color: Colors.white,
                            child: Image.asset(
                              'images/ic_mine_bg.png',
                              fit: BoxFit.fill,
                            ),
                          )
                        : Container(
                            height: 200,
                            width: Get.width,
                            child: CachedNetworkImage(
                              imageUrl: '${Address.storage}/'
                                  '${_userInfoModel?.data?.profileBg}',
                              fit: BoxFit.cover,
                              progressIndicatorBuilder:
                                  (context, url, downloadProgress) => Center(
                                child: CircularProgressIndicator(
                                    value: downloadProgress.progress),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                    // GestureDetector(
                    //   onTap: (){
                    //     Get.to(SupplierDetailPage(_supplierInfoModel));
                    //   },
                    //   child: Container(
                    //     padding: EdgeInsets.only(right: 15),
                    //     alignment: Alignment.centerRight,
                    //     width: Get.width,
                    //     height: 35,
                    //     color: Colors.transparent,
                    //     child: Image.asset('images/ic_threedot.png',width: 15,height: 15,),
                    //   ),
                    // ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              backgroundColor: Colors.black,
                              body: Center(
                                child: CachedNetworkImage(
                                  imageUrl:
                                      '${Address.storage}/${_userInfoModel?.data?.avatar}',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        alignment: Alignment(0, 0.0),
                        child: Container(
                          height: 120,
                          width: 120,
                          decoration: const BoxDecoration(
                            color: kDTCloud50,
                            borderRadius: BorderRadius.all(Radius.circular(60)),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: CachedNetworkImage(
                            width: 100,
                            height: 100,
                            imageUrl: '${Address.storage}/'
                                '${_userInfoModel?.data?.avatar}',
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
                    ),
                    Container(
                        color: Colors.white,
                        margin: EdgeInsets.only(top: 255),
                        alignment: Alignment(0, 0.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: Get.width - 30,
                              // height: 50,
                              child: Text(
                                '${_userInfoModel?.data?.supplier?.supplierName}',
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Text(
                              '${_userInfoModel?.data?.supplier?.location ?? ''}',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                        child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_userInfoModel?.data?.supplier?.post_num ?? ''}',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          'Posts',
                          style: TextStyle(
                              fontSize: 21,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    )),
                    Expanded(
                        child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_userInfoModel?.data?.supplier?.follow_num ?? ''}',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          'Follow',
                          style: TextStyle(
                              fontSize: 21,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    )),
                    Expanded(
                        child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_userInfoModel?.data?.supplier?.product_num ?? ''}',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          'Products',
                          style: TextStyle(
                              fontSize: 21,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    )),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                height: 100,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        margin: const EdgeInsets.only(left: 5, right: 5),
                        child: MaterialButton(
                          onPressed: () {
                            requestDataWithCreateChat(
                                _userInfoModel!.data!.userId!);
                          },
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(30)),
                          ),
                          color: AppColor.themeColor,
                          height: 55,
                          child: Text(
                            I18nContent.message.tr,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        margin: const EdgeInsets.only(left: 5, right: 5),
                        child: MaterialButton(
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(5))),
                          onPressed: () {
                            // https://app.foodbuyer.com.hk/share_supplier?sup_id=1178
                            // customscheme://foodbuyer.com/supplier?type=supplier&id=
                            Share.share(
                                'https://app.foodbuyer.com.hk/share_supplier?sup_id=${widget.userId}');
                          },
                          color: kDTCloud100,
                          height: 55,
                          child: Image.asset(
                            'images/ic_shard.png',
                            width: 25,
                            height: 25,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        margin: const EdgeInsets.only(left: 5, right: 5),
                        child: MaterialButton(
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(5))),
                            onPressed: () {
                              if (_userInfoModel?.data?.supplier?.is_follow ==
                                  0) {
                                requestDataWithFollow(
                                    _userInfoModel?.data?.supplier?.supplierId);
                              } else {
                                requestDataWithCancelFollow(
                                    _userInfoModel?.data?.supplier?.supplierId);
                              }
                            },
                            color:
                                _userInfoModel?.data?.supplier?.is_follow == 0
                                    ? kDTCloud100
                                    : kDTCloud500,
                            // color: HexColor('#e9e9e9'),
                            height: 55,
                            child: Image.asset(
                              'images/ic_like.png',
                              width: 25,
                              height: 25,
                            )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildStickBox()
          ];
        },
        body: selectIndex == 0
            ? productList()
            : selectIndex == 1
                ? postList()
                : aboutList(),

        // CustomScrollView(
        //   slivers: [
        //     // _buildStickBox(),
        //     selectIndex == 0?SliverToBoxAdapter(
        //       child: aboutList(),
        //     ):selectIndex==1? SliverFillRemaining(
        //       // padding: EdgeInsets.only(left: 15, right: 15),
        //       child: waterFallList(),
        //     ):SliverFillRemaining(
        //       child: postList(),
        //     )
        //   ],
        // ),
      ),
    );
  }

  /// 供應商簡介
  Widget aboutList() {
    return Container(
      padding: EdgeInsets.all(15),
      margin: EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 25),
            child: Text(
              I18nContent.about.tr,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 25, right: 15),
            child: Text(
              _userInfoModel?.data?.supplier?.introduce == ''
                  ? '暫無'
                  : '${_userInfoModel?.data?.supplier?.introduce}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge!
                  .copyWith(color: kDTCloudGray, fontSize: 16),
            ),
          ),
          // Padding(
          //   padding: const EdgeInsets.only(left: 25,top: 15),
          //   child: Text(I18nContent.phoneLabel.tr,style: Theme.of(context).textTheme.headlineSmall,),
          // ),
          // Padding(padding: EdgeInsets.only(left: 25,right: 15),
          //   child: Text(_userInfoModel?.data?.supplier?.introduce==''?
          //   '暫無':'${_userInfoModel?.data?.supplier?.contact_number}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
          //       color: kDTCloudGray,fontSize: 16
          //   ),),
          // ),

          _userInfoModel?.data?.supplier?.acceptOverseas == 0
              ? SizedBox()
              : Padding(
                  padding: const EdgeInsets.only(left: 25, top: 15),
                  child: Text(
                    I18nContent.overseasService.tr,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
          _userInfoModel?.data?.supplier?.acceptOverseas == 0
              ? SizedBox()
              : Padding(
                  padding: EdgeInsets.only(left: 25, right: 15),
                  child: Text(
                    _userInfoModel?.data?.supplier?.acceptOverseas == 0
                        ? I18nContent.notAccepted.tr
                        : I18nContent.acceptOverseasBusiness.tr,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(color: kDTCloudGray, fontSize: 16),
                  ),
                ),
          _userInfoModel?.data?.supplier?.acceptIndividual == 0
              ? SizedBox()
              : Padding(
                  padding: const EdgeInsets.only(left: 25, top: 15),
                  child: Text(
                    I18nContent.acceptanceOfIndividualBuyer.tr,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
          _userInfoModel?.data?.supplier?.acceptIndividual == 0
              ? SizedBox()
              : Padding(
                  padding: EdgeInsets.only(left: 25, right: 15),
                  child: Text(
                    _userInfoModel?.data?.supplier?.acceptIndividual == 0
                        ? I18nContent.notAccepted.tr
                        : I18nContent.acceptanceOfIndividualBuyer.tr,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(color: kDTCloudGray, fontSize: 16),
                  ),
                ),
          _userInfoModel?.data?.supplier?.acceptEnterprise == 0
              ? SizedBox()
              : Padding(
                  padding: const EdgeInsets.only(left: 25, top: 15),
                  child: Text(
                    I18nContent.acceptanceOfEnterpriseBuyer.tr,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
          _userInfoModel?.data?.supplier?.acceptEnterprise == 0
              ? SizedBox()
              : Padding(
                  padding: EdgeInsets.only(left: 25, right: 15),
                  child: Text(
                    _userInfoModel?.data?.supplier?.acceptEnterprise == 0
                        ? I18nContent.notAccepted.tr
                        : I18nContent.acceptanceOfEnterpriseBuyer.tr,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(color: kDTCloudGray, fontSize: 16),
                  ),
                ),

          Padding(
            padding: const EdgeInsets.only(left: 25, top: 15),
            child: Text(
              I18nContent.files.tr,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 25, right: 15),
              child: ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      launch(
                          '${Address.storage}/${_userInfoModel?.data?.supplier?.files?[index].path}');
                    },
                    child: Container(
                      padding: EdgeInsets.all(5),
                      alignment: Alignment.center,
                      margin: EdgeInsets.only(top: 5),
                      color: Colors.grey.shade200,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 250,
                            margin: EdgeInsets.only(top: 0),
                            child: Text(
                              _userInfoModel?.data?.supplier?.files?[index]
                                          .name ==
                                      ''
                                  ? 'file'
                                  : '${_userInfoModel?.data?.supplier?.files?[index].name}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(
                                    color: kDTCloudGray,
                                    fontSize: 16,
                                  ),
                              maxLines: 1,
                            ),
                          ),
                          Link(
                              uri: Uri.parse(
                                  '${Address.storage}/${_userInfoModel?.data?.supplier?.files?[index].path}'),
                              target: LinkTarget.blank,
                              builder:
                                  (BuildContext ctx, FollowLink? openLink) {
                                return GestureDetector(
                                    onTap: openLink,
                                    child: Image.asset(
                                      'images/ic_download.png',
                                      width: 15,
                                      height: 15,
                                    ));
                              }),
                        ],
                      ),
                    ),
                  );
                },
                itemCount: _userInfoModel?.data?.supplier?.files?[0].path == ''
                    ? 0
                    : _userInfoModel?.data?.supplier?.files?.length ?? 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextEditingController productSearch = TextEditingController();
  TextEditingController postSearch = TextEditingController();

  /// product 列表
  Widget productList() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(left: 25, right: 25),
          color: Colors.grey.shade200,
          width: Get.width,
          height: 55,
          child: _cateProductModel == null
              ? SizedBox()
              : TabBar(
                  onTap: (index) {
                    requestDataWithProductList(
                        _userInfoModel?.data?.supplier?.supplierId,
                        cate_id: _cateProductModel?.data?.list?[index].cateId);
                  },
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: const BubbleTabIndicator(
                      indicatorHeight: 45.0,
                      indicatorColor: kDTCloud700,
                      tabBarIndicatorSize: TabBarIndicatorSize.tab,
                      // Other flags
                      indicatorRadius: 8,
                      insets: EdgeInsets.all(1),
                      padding: EdgeInsets.all(155)),
                  controller: cateProductTabController,
                  tabs: _cateProductModel!.data!.list!
                      .map((e) => Text('${e.cateName}'))
                      .toList(),
                  isScrollable: true,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 18),
                  unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 18),
                  unselectedLabelColor: Colors.black,
                  labelColor: Colors.white,
                ),
        ),
        Expanded(
            child: Column(
          children: [
            Container(
              // alignment: Alignment.topCenter,
              height: 70,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(left: 15),
                margin: const EdgeInsets.only(
                    left: 15, right: 15, top: 10, bottom: 10),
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
                      controller: productSearch,
                      onSubmitted: (value) {
                        // if(productSearchController.text.isEmpty){
                        //   return;
                        // }
                        requestDataWithProductList(
                            _userInfoModel?.data?.supplier?.supplierId);
                      },
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: I18nContent.productSearch.tr,
                      ),
                    )),
                    GestureDetector(
                      onTap: () {
                        // if(productSearchController.text.isEmpty){
                        //   return;
                        // }
                        requestDataWithProductList(
                            _userInfoModel?.data?.supplier?.supplierId);
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 15),
                        width: 70,
                        height: 35,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: kDTCloud700,
                            borderRadius: BorderRadius.all(
                                Radius.circular(kRadialReactionRadius))),
                        child: Text(
                          I18nContent.search.tr,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            dataArr.isEmpty
                ? NoDataPage(
                    onTap: () {
                      requestDataWithProductList(
                          _userInfoModel?.data?.supplier?.supplierId);
                    },
                  )
                : Expanded(
                    child: ListView.builder(
                      itemBuilder: (context, index) {
                        HomeList model = dataArr[index];
                        return GestureDetector(
                          onTap: () {
                            Get.to(HomeDetailPage(
                              id: model.id!,
                            ));
                          },
                          child: Container(
                            padding: EdgeInsets.only(right: 15),
                            color: Colors.transparent,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: EdgeInsets.all(15),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Container(
                                                  // color: Colors.red,
                                                  width: Get.width - 150,
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 10, right: 10),
                                                  child: Text(
                                                    '${model.title}',
                                                    maxLines: 2,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleLarge,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(
                                              height: 15,
                                            ),
                                            Container(
                                              color: Colors.white,
                                              width: Get.width,
                                              padding: const EdgeInsets.only(
                                                left: 8,
                                              ),
                                              child: Row(
                                                // crossAxisAlignment: CrossAxisAlignment.center,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        width: 20,
                                                        height: 20,
                                                        decoration:
                                                            const BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          25)),
                                                        ),
                                                        clipBehavior:
                                                            Clip.hardEdge,
                                                        child:
                                                            CachedNetworkImage(
                                                          imageUrl:
                                                              '${Address.storage}/${model.avatar}',
                                                          progressIndicatorBuilder: (context,
                                                                  url,
                                                                  downloadProgress) =>
                                                              CircularProgressIndicator(
                                                                  value: downloadProgress
                                                                      .progress),
                                                          errorWidget: (context,
                                                                  url, error) =>
                                                              const Icon(
                                                                  Icons.error),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        width: 5,
                                                      ),
                                                      Container(
                                                        width: 120,
                                                        child: Text(
                                                          '${model.nickName}',
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .labelSmall!
                                                              .copyWith(
                                                                  color:
                                                                      kDTCloudGray),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            18)),
                                                            color: kDTCloud700,
                                                          ),
                                                          padding:
                                                              EdgeInsets.only(
                                                                  left: 10,
                                                                  right: 10,
                                                                  top: 5,
                                                                  bottom: 5),
                                                          child: model.price ==
                                                                      '0.00' ||
                                                                  model.price ==
                                                                      null
                                                              ? Text(
                                                                  I18nContent
                                                                      .requestQuotesFromSupplier
                                                                      .tr,
                                                                  style: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .bodyLarge!
                                                                      .copyWith(
                                                                          color: Colors
                                                                              .white,
                                                                          fontSize:
                                                                              12),
                                                                )
                                                              : Text(
                                                                  'HK\$ ${model.price}',
                                                                  style: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .bodyLarge!
                                                                      .copyWith(
                                                                          color: Colors
                                                                              .white,
                                                                          fontSize:
                                                                              12),
                                                                ),
                                                        )
                                                      ],
                                                    ),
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
                                    ),
                                    model.res == ''
                                        ? SizedBox(
                                            height: 90,
                                            width: 90,
                                            child: Image.asset(
                                                'images/not_image.png'),
                                          )
                                        : CachedNetworkImage(
                                            imageUrl: '${Address.storage}'
                                                '/${model.res?.split(',')[0]}',
                                            height: 65,
                                            width: 65,
                                            fit: BoxFit.cover,
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                  ],
                                ),
                                Container(
                                  color: kDTCloudGray,
                                  height: 0.2,
                                )
                              ],
                            ),
                          ),
                        );
                      },
                      itemCount: dataArr.length,
                    ),
                  ),
          ],
        )),
      ],
    );
  }

  /// post 列表
  Widget postList() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(left: 25, right: 25),
          color: Colors.grey.shade200,
          width: Get.width,
          height: 55,
          child: TabBar(
            onTap: (index) {
              requestDataWithPostList(
                  cate_id: _catePostModel?.data?.list?[index].cateId);
            },
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: const BubbleTabIndicator(
                indicatorHeight: 45.0,
                indicatorColor: kDTCloud700,
                tabBarIndicatorSize: TabBarIndicatorSize.tab,
                // Other flags
                indicatorRadius: 8,
                insets: EdgeInsets.all(1),
                padding: EdgeInsets.all(155)),
            controller: catePostTabController,
            tabs: _catePostModel!.data!.list!
                .map((e) => Text('${e.cateName}'))
                .toList(),
            isScrollable: true,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
            unselectedLabelColor: Colors.black,
            labelColor: Colors.white,
          ),
        ),
        Expanded(
            child: Column(
          children: [
            Container(
              // alignment: Alignment.topCenter,
              height: 70,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(left: 15),
                margin: const EdgeInsets.only(
                    left: 15, right: 15, top: 10, bottom: 10),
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
                      onSubmitted: (value) {
                        // if(productSearchController.text.isEmpty){
                        //   return;
                        // }
                        requestDataWithPostList();
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: I18nContent.searchPost.tr,
                      ),
                    )),
                    GestureDetector(
                      onTap: () {
                        // if(productSearchController.text.isEmpty){
                        //   return;
                        // }
                        requestDataWithPostList();
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 15),
                        width: 70,
                        height: 35,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: kDTCloud700,
                            borderRadius: BorderRadius.all(
                                Radius.circular(kRadialReactionRadius))),
                        child: Text(
                          I18nContent.search.tr,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: MasonryGridView.builder(
                shrinkWrap: true,
                // physics: NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    top: 5,
                    bottom: kBottomNavigationBarHeight),
                itemBuilder: (context, index) {
                  HomeList model = dataPostArr[index];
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
                                borderRadius:
                                    BorderRadius.all(Radius.circular(5))),
                            child: Container(
                              margin: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5))),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    '${model.title}',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 20,
                                              height: 20,
                                              decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(25)),
                                              ),
                                              clipBehavior: Clip.hardEdge,
                                              child: CachedNetworkImage(
                                                imageUrl:
                                                    '${Address.storage}/${model.avatar}',
                                                progressIndicatorBuilder:
                                                    (context, url,
                                                            downloadProgress) =>
                                                        CircularProgressIndicator(
                                                            value:
                                                                downloadProgress
                                                                    .progress),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        const Icon(Icons.error),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            SizedBox(
                                              width: Get.width - 250,
                                              child: Text(
                                                '${model.nickName}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall!
                                                    .copyWith(
                                                        color: kDTCloudGray),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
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
                            Get.to(HomeDetailPage(
                              id: model.id!,
                            ));
                          },
                          child: Container(
                            clipBehavior: Clip.hardEdge,
                            decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(5))),
                            // height: 330,

                            alignment: Alignment.topCenter,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                model.resType == 3
                                    ? const SizedBox()
                                    : CachedNetworkImage(
                                        imageUrl: '${Address.storage}'
                                            '/${model.res?.split(',')[0]}',
                                        // height: 220,
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                        fit: BoxFit.cover,
                                      ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Container(
                                  padding: const EdgeInsets.only(
                                      left: 10, right: 10),
                                  child: Text(
                                    '${model.title}',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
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
                                  width: Get.width / 2,
                                  padding: const EdgeInsets.only(
                                      left: 8, right: 5, bottom: 5),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 20,
                                            height: 20,
                                            decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(25)),
                                            ),
                                            clipBehavior: Clip.hardEdge,
                                            child: CachedNetworkImage(
                                              imageUrl:
                                                  '${Address.storage}/${model.avatar}',
                                              progressIndicatorBuilder:
                                                  (context, url,
                                                          downloadProgress) =>
                                                      CircularProgressIndicator(
                                                          value:
                                                              downloadProgress
                                                                  .progress),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      const Icon(Icons.error),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          SizedBox(
                                            width: Get.width / 2 - 60,
                                            child: Text(
                                              '${model.nickName}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall!
                                                  .copyWith(
                                                      color: kDTCloudGray),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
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
                gridDelegate:
                    const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2),
                itemCount: dataPostArr.length,
              ),
            ),
          ],
        )),
      ],
    );
  }

  Widget _buildStickBox() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: FixedPersistentHeaderDelegate(onClick, height: 54),
    );
  }

  onClick(int index) {
    setState(() {
      selectIndex = index;
    });

    if (index == 0) {
      requestDataWithProductList(_userInfoModel?.data?.supplier?.supplierId);
    } else if (index == 1) {
      requestDataWithPostList();
    } else {
      requestDataWithUserInfo();
    }
  }
}

typedef CallbackFunction = void Function(int);

class FixedPersistentHeaderDelegate extends SliverPersistentHeaderDelegate {
  final CallbackFunction callback;

  final double height;
  FixedPersistentHeaderDelegate(this.callback, {required this.height});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
        height: height,
        alignment: Alignment.center,
        color: Colors.white,
        child: buildTabBar());
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant FixedPersistentHeaderDelegate oldDelegate) {
    return oldDelegate.height != height;
  }

  Widget buildTabBar() {
    return Container(
      margin: EdgeInsets.only(left: 5),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(),
        onTap: (index) {
          callback(index);
        },
        // indicator: const BubbleTabIndicator(
        //     indicatorHeight: 45.0,
        //     indicatorColor: Colors.yellow,
        //     tabBarIndicatorSize: TabBarIndicatorSize.tab,
        //     // Other flags
        //     indicatorRadius: 8,
        //     insets: EdgeInsets.all(1),
        //     padding: EdgeInsets.all(155)
        // ),
        isScrollable: false,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        unselectedLabelColor: Colors.grey,
        labelColor: AppColor.themeColor,
        tabs: _tabs.map((String name) => Tab(text: name.tr)).toList(),
        controller: tabController,
      ),
    );
  }
}
