import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../components/my_webview.dart';
import '../../../../../services/dio_manager.dart';
import '../../../../../utils/persisten_storage.dart';
import 'order_detail_model.dart';
import 'package:get/get.dart';

class PayOrderPage extends StatefulWidget {
  var orderId;
  var roomKey;

  PayOrderPage(this.orderId, this.roomKey, {Key? key}) : super(key: key);

  @override
  State<PayOrderPage> createState() => _PayOrderPageState();
}

class _PayOrderPageState extends State<PayOrderPage> {
  /// 订单详情
  OrderDetailModel? _orderDetailModel;
  requestDataWithOrderDetail(String orderId) async {
    var supplier;
    if (roomSupplier == 1) {
      supplier = 0;
    } else {
      supplier = 1;
    }
    var params = {
      // 'order_id':orderId,
      'order_no': orderId.split(',')[0],
      'supplier': supplier,
    };
    var json =
        await DioManager().kkRequest(Address.orderDetail, bodyParams: params);

    OrderDetailModel model = OrderDetailModel.fromJson(json);

    _orderDetailModel = model;

    setState(() {});

    print('json ====== ${json}');
  }

  /// 结算
  requestDataWithPay() async {
    var params = {
      'user_id': '${await PersistentStorage().getStorage('id')}',
      'order_id': _orderDetailModel?.data?.orderId,
    };
    var json =
        await DioManager().kkRequest(Address.orderPayFor, bodyParams: params);
    if (json['code'] == 200) {
      if (await canLaunch('${json['data']['url']}')) {
        // Launch the App
        await launch('${json['data']['url']}');
        // and cancel the request
        // Get.to(MyWebView(
        //   '結算台',
        //   '${json['data']['url']}',
        //   orderNo: _orderDetailModel?.data?.orderNo,roomKey: widget.roomKey,
        // ));
      } else {
        BotToast.showText(text: '網絡錯誤');
      }
    } else {}
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getType();
    print('payorde roomkey == ${widget.roomKey}');
  }

  var type;
  var roomSupplier;
  getType() async {
    type = await PersistentStorage().getStorage('type');
    roomSupplier = await PersistentStorage().getStorage('roomSupplier');
    requestDataWithOrderDetail(widget.orderId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('結算台'),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 15, right: 15, top: 15),
            // height: 100,
            width: Get.width,
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '訂單產品',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(color: Colors.black, fontSize: 22),
                ),
                SizedBox(
                  height: 15,
                ),
                Text(
                  '訂單號碼 ${_orderDetailModel?.data?.orderNo}',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(color: Colors.black, fontSize: 18),
                ),
                _orderDetailModel?.data?.flow_no == '' ||
                        _orderDetailModel?.data?.flow_no == null
                    ? SizedBox()
                    : SizedBox(
                        height: 15,
                      ),
                _orderDetailModel?.data?.flow_no == '' ||
                        _orderDetailModel?.data?.flow_no == null
                    ? SizedBox()
                    : Text(
                        '交易號碼 ${_orderDetailModel?.data?.flow_no ?? ''}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(color: Colors.black, fontSize: 18),
                      ),
                SizedBox(
                  height: 15,
                ),
                Text(
                  '收货地址 ${_orderDetailModel?.data?.toAddr ?? ''}',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(color: Colors.black, fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          Container(
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                    flex: 5,
                    child: Container(
                        alignment: Alignment.center,
                        child: Text(
                          '產品名稱',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ))),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                    flex: 2,
                    child: Container(
                        padding: EdgeInsets.only(left: 0),
                        alignment: Alignment.center,
                        child: Text('數量',
                            style: Theme.of(context).textTheme.bodyLarge))),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                    flex: 3,
                    child: Container(
                        alignment: Alignment.center,
                        child: Text('金額',
                            style: Theme.of(context).textTheme.bodyLarge))),
              ],
            ),
          ),
          Container(
            // height: 150,
            child: ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.all(5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                              border: Border.all(color: kDTCloud700, width: 2)),
                          padding: EdgeInsets.all(5),
                          width: 190,
                          height: 45,
                          child: Text(
                            '${_orderDetailModel?.data?.products?[index].title}',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                              border: Border.all(color: kDTCloud700, width: 2)),
                          // width: 45,
                          height: 45,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_orderDetailModel?.data?.products?[index].num}',
                                overflow: TextOverflow.ellipsis,
                              ),
                              _orderDetailModel?.data?.products?[index].unit ==
                                          '' ||
                                      _orderDetailModel
                                              ?.data?.products?[index].unit ==
                                          null
                                  ? SizedBox()
                                  : Container(
                                      alignment: Alignment.centerLeft,
                                      width: 35,
                                      child: Text(
                                        '(${_orderDetailModel?.data?.products?[index].unit ?? ''})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    )
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Container(
                          margin: EdgeInsets.only(left: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                              border: Border.all(color: kDTCloud700, width: 2)),
                          width: 100,
                          height: 45,
                          child: Text(
                              '${_orderDetailModel?.data?.products?[index].price ?? 0}'),
                        ),
                      ),
                    ],
                  ),
                );
              },
              itemCount: _orderDetailModel?.data?.products?.length ?? 0,
            ),
          ),
          Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 15),
            color: Colors.white,
            height: 60,
            child: Column(
              children: [
                _orderDetailModel?.data?.promoCode == null
                    ? SizedBox()
                    : Text(
                        '優惠碼 ${_orderDetailModel?.data?.promoCode}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(color: Colors.black, fontSize: 22),
                      ),
                _orderDetailModel?.data?.promoCash == null
                    ? SizedBox()
                    : Text(
                        '折扣 ${_orderDetailModel?.data?.promoCash}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(color: Colors.black, fontSize: 22),
                      ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.only(left: 15, right: 15),
            color: kDTCloud700,
            height: 2,
            width: Get.width,
          ),
          SizedBox(
            height: 15,
          ),
          Container(
            color: Colors.white,
            width: Get.width,
            height: 55,
            padding: EdgeInsets.only(right: 25),
            alignment: Alignment.centerRight,
            child: Text(
              '${I18nContent.totalPrice.tr} ${_orderDetailModel?.data?.totalPrice ?? 0}',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .copyWith(color: Colors.black, fontSize: 22),
            ),
          ),
          SizedBox(
            height: 15,
          ),
          MaterialButton(
            onPressed: () {
              if (_orderDetailModel?.data?.online_payfor == 0) {
                BotToast.showText(text: '本公司不接受網上付款，請使用線下交易');
                return;
              }
              requestDataWithPay();
            },
            color: kDTCloud700,
            elevation: 0,
            minWidth: Get.width - 25,
            height: 45,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(25))),
            child: Text(
              '結算',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge!
                  .copyWith(color: Colors.white),
            ),
          ),
          SizedBox(
            height: 25,
          ),
          _orderDetailModel?.data?.online_payfor == 1
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'images/ic_or_check.png',
                      width: 25,
                      height: 25,
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Text(I18nContent
                        .suppliersSupportFoodbuyerPlatformTransactions.tr),
                  ],
                )
              : SizedBox(),
          _orderDetailModel?.data?.online_payfor == 1
              ? Image.asset(
                  'images/ic_visa.png',
                  width: 100,
                  height: 100,
                )
              : SizedBox()
        ],
      ),
    );
  }
}
