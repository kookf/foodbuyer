import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:get/get.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/persisten_storage.dart';
import '../../home_modules/post_create_page.dart';
import '../cate_product_model.dart';
import 'commodity_managetment_page.dart';

class ProductCatePage extends StatefulWidget {

  var supplier_id;

   ProductCatePage(this.supplier_id,{Key? key}) : super(key: key);

  @override
  State<ProductCatePage> createState() => _ProductCatePageState();
}

class _ProductCatePageState extends State<ProductCatePage> {

  CateProductModel? _cateProductModel;

  requestDataWithCateProduct()async{
    var params = {
      'page':1,
      'page_size':2000,
      'user_id':await PersistentStorage().getStorage('id'),
    };
    var json = await DioManager().kkRequest(Address.cateProduct,bodyParams:params);
    CateProductModel model = CateProductModel.fromJson(json);


    _cateProductModel = model;


    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCateProduct();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.productCate.tr),
        actions: [
          TextButton(onPressed: ()async{
            var data = await Get.to(PostCreatePage(1));
            if(data == 'refresh'){
              requestDataWithCateProduct();
            }

          }, child: Text(I18nContent.createProduct.tr))
        ],
      ),
      body: ListView.builder(itemBuilder: (context,index){
        return GestureDetector(
          onTap: (){
            Get.to(CommodityManagetMentPage(widget.supplier_id,_cateProductModel?.data?.list?[index].cateId));
          },
          child: Container(
            child: ListTile(
              title: Text('${_cateProductModel?.data?.list?[index].cateName}'),
              trailing: Icon(Icons.arrow_forward_ios,size: 15,),
            ),
          ),
        );
      },itemCount: _cateProductModel?.data?.list?.length??0,),
    );
  }
}
