class Address {
  /// 測試服務
  // static const String homeHost = 'http://118.190.37.156';

  /// 正式服务
  static const String homeHost = 'https://app.foodbuyer.com.hk/api/';
  static const String imageHomeHost = 'https://app.foodbuyer.com.hk/';
  static const String host1 = 'https://app.foodbuyer.com.hk/';
  ///socket
  static const String webSocket = 'wss://app.foodbuyer.com.hk/wss';
  static const String storage = '${Address.imageHomeHost}storage';

  ///测试服务
  // static const String homeHost = 'http://foodbuyer.web3-it.net/api/';
  // static const String imageHomeHost = 'http://foodbuyer.web3-it.net/';
  // static const String host1 = 'http://foodbuyer.web3-it.net/';
  // ///测试socket
  // static const String webSocket = 'ws://foodbuyer.web3-it.net/ws';
  // static const String storage = '${Address.imageHomeHost}storage';



  /// 获取个人信息
  static const String userProfile = 'v1/user.profile';
  /// 獲取供應商個人信息
  static const String supplierProfile = 'v1/supplier.profile';
  static const String userInfo = 'v1/user.info';
  static const String orderPayFor = 'v1/order.payfor';

  /// 修改用户信息
  static const String userSave = 'v1/user.save';

  static const String homeBanner = 'p1/home.banner';

  /// 修改供應商信息
  static const String supplierSave = 'v1/supplier.save';

  /// 修改用户密码
  static const String changePassword = 'v1/user.change_password';
  /// 验证邮箱验证码
  static const String userEmailVerified = 'p1/user.email_verified';
  /// 获取邮箱验证码
  static const String emailVerifiedSend = 'p1/user.email_verified_send';
  /// 密码重置
  static const String forgetPasswordSet = 'p1/user.forget_password_set';
  ///忘記密碼的驗證碼
  static const String forgetSendCode = 'p1/user.forget_send_code';
  /// 地區列表
  static const String locationList = 'p1/location.list';
  /// 城市列表
  static const String cityList = 'p1/location.city';
  ///
  static const String stripeInfo = 'v1/stripe.info';
  /// product 分類
  static const String cateProduct = 'v1/cate.product';

  static const String companyCate = 'p1/company.cate';
  /// post分類
  static const String catePost= 'v1/cate.post';
  /// post删除
  static const String catePostDelete= 'v1/post.cate_delete';
  /// 上传fille
  static const String supplierFileAdd= 'v1/supplier.file_add';
  static const String supplierFileDelete= 'v1/supplier.file_delete';

  /// post update
  static const String postUpdate = 'v1/post.update';
  /// post delete
  static const String postDelete = 'v1/post.delete';
  static const String notepadDelete = 'v1/notepad.delete';
  static const String notepadUpdate = 'v1/notepad.update';

  /// 更新背景
  static const String userUpdateProfileBg = 'v1/user.update_profile_bg';
  /// 優惠碼使用
  static const String couponGet = 'v1/coupon.get';
  /// 優惠碼信息
  static const String couponUse = 'v1/coupon.use';

  /// 用戶條款
  static const String platformPrivacy = 'p1/platform.privacy';
  static const String addressList = 'v1/address.list';



  static const String userLogin = 'p1/user.login';
  static const String userCreate = 'p1/user.create';
  static const String userCreateSupplier = 'p1/supplier.create';
  static const String userCreateCompany = 'p1/company.create';
  static const String chatList = 'v1/chat.list';
  static const String msgRead = 'v1/msg.read';
  static const String searchChatMeg = 'v1/search.chat_msg';
  static const String chatTop = 'v1/chat.top';
  static const String cancelTop = 'v1/chat.cancel_top';

  static const String supplierCate = 'v1/supplier.cate';
  static const String supplierCate2 = 'p1/supplier.cate2';
  static const String addressSaler = 'v1/address.saler';
  static const String addressBuyer = 'v1/address.buyer';
  static const String addressUpdateBuyer = 'v1/address.update_buyer';
  static const String addressUpdateSaler = 'v1/address.update_saler';
  /// 開新訂單
  static const String orderCreate = 'v1/order.create';
  /// 更新數量
  static const String orderProductUpdateNum = 'v1/order_product.update_num';
  /// 订单详情
  static const String orderDetail = 'v1/order.details';

  static const String supplierSubAccoutLogin = 'v1/supplier.sub_accout_login';
  static const String supplierSubAccoutBack = 'v1/supplier.sub_accout_back';
  static const String companySubAccoutLogin = 'v1/company.sub_accout_login';
  static const String companySubAccoutBack = 'v1/company.sub_accout_back';

  static const String stripeCancel = 'v1/stripe.cancel';
  static const String stripeResume = 'v1/stripe.resume';

  /// 了解更多
  // static const String stripeConfig = 'v1/stripe.config';
  static const String userCate = 'v1/user.cate';

  static const String chatLock = 'v1/chat.lock';
  static const String chatCancelLock = 'v1/chat.cancel_lock';

  static const String chatCreate = 'v1/chat.create';
  static const String chatReport = 'v1/chat.report';
  /// 退出登录
  static const String userLoginOut = 'v1/user.login_out';
  static const String userDeleteAccount = 'v1/user.delete';

  ///首页的列表
  static const String homeList = 'p1/post.list';
  static const String v1homeList = 'v1/post.list';
  /// 首頁詳情
  static const String postGet = 'v1/post.get';
  /// 未登录调用p1
  static const String p1PostGet = 'p1/post.get';
  /// 創建post
  static const String postCreate = 'v1/post.create';
  /// 搜索
  static const String postSearch = 'v1/search.post';
  /// 搜索歷史
  static const String searchHistory = 'v1/search.history';
  /// 關注列表
  static const String postFollowList = 'v1/post.follow_list';
  /// suppliers.ads
  static const String suppliersAds = 'v1/supplier.ads';

  /// 搜索產品
  static const String searchProduct = 'v1/search.product';
  /// 删除搜索记录
  static const String searchHistoryDelete = 'v1/search.history_delete';
  /// 刪除
  static const String supplierDelete = 'v1/supplier.delete_ad';
  /// 更新
  static const String supplierUpdate_ad= 'v1/supplier.update_ad';

  /// 查看post類別
  static const String postCateList = 'v1/post.cate_list';
  /// 創建post類別
  static const String postCateCreate = 'v1/post.cate_create';
  /// 評論列表
  static const String postReplyList = 'v1/post.reply_list';
  /// 評論
  static const String postReplyCreate = 'v1/post.reply_create';
  /// 刪除評論
  static const String s = 'v1/post.reply_delete';
  /// 關注
  static const String postFollow = 'v1/post.follow';
  /// 取消關注
  static const String postFollowDelete = 'v1/post.follow_delete';
  /// 點贊
  static const String postLike = 'v1/post.zan';
  /// 取消點贊
  static const String postDeleteLike = 'v1/post.zan_delete';
  /// stripe config
  static const String stripeConfig = 'v1/stripe.config';
  /// stripe create
  static const String stripeCreate = 'v1/stripe.create';
  /// 通知
  static const String noticeList = 'v1/notice.list';
  /// 產品列表
  static const String productList = 'v1/product.list';
  static const String productCate = 'v1/product.cate';

  static const String supplierSubAccountList = 'v1/supplier.sub_accout_list';
  static const String supplierSubAccountCreate = 'v1/supplier.sub_accout_create';
  static const String supplierSubAccountDelete = 'v1/supplier.sub_accout_delete';

  static const String companySubAccountList = 'v1/company.sub_accout_list';
  static const String companySubAccountCreate = 'v1/company.sub_accout_create';
  static const String companySubAccountDelete = 'v1/company.sub_accout_delete';
  static const String orderPromo = 'v1/order.promo';
  static const String orderConfirm = 'v1/order.confirm';
  ///發票確認
  static const String billConfirm = 'v1/bill.confirm';
  ///發票更正
  static const String billCorrect = 'v1/bill.correct';
  /// 訂單列表
  static const String orderList = 'v1/order.list';

  static const String refundCreate = 'v1/refund.create';

  static const String refundReason = 'v1/refund.reason';

  /// 發貨
  static const String billDisPath = 'v1/bill.dispatch';

  /// 發票列表
  static const String billList = 'v1/bill.list';
  /// 創建發票
  static const String billCreate = 'v1/bill.create';
  /// 修改金额
  static const String updatePrice = 'v1/order_product.update_price';
  /// 取消发票
  static const String billCancel = 'v1/bill.cancel';
  /// 删除订单
  static const String orderDelete = 'v1/order.delete';
  /// 签收
  static const String billComplete = 'v1/bill.complete';
  /// 發送email
  static const String billEmail = 'v1/bill.email';

  ///  v1/search.user  参数 keyword
  static const String searchUse = 'v1/search.user';
  static const String searchSupplier = 'v1/search.supplier';
  /// 喜好
  static const String supllierCate = 'v1/suplliers.cate';
  /// 修改分类
  static const String supplierUpdateCate = 'v1/supplier.update_cate';
  /// 创建分类
  static const String cateCreate = 'v1/notepad.cate_create';
  /// 分類的列表
  static const String cateList = 'v1/notepad.cate_list';
  /// 笔记列表
  static const String notePadCates = 'v1/notepad.cates';
  /// 供應商個人詳情
  static const String supplierInfo = 'v1/supplier.info';
  /// 供應商商品列表
  static const String supplierProductList = 'v1/supplier.product_list';
  /// 供應商post list
  static const String supplierPostList = 'v1/supplier.post_list';
  /// 供应商关注
  static const String supplierFollow = 'v1/supplier.follow';
  /// 供应商关注列表
  static const String supplierFollowList = 'v1/supplier.follow_list';
  /// 供应商列表关注删除
  static const String supplierFollowDelete = 'v1/supplier.follow_delete';


  static const String notePadList= 'v1/notepad.list';

  /// 笔记添加
  static const String notePadAdd = 'v1/notepad.create';

  /// 地址创建
  static const String addressCreate = 'v1/address.create';

  /// 修改订单地址
  static const String orderChangeAddress = 'v1/order.change_address';
  /// 更新地址
  static const String addressUpdate = 'v1/address.update';
  /// 地址删除
  static const String addressDelete = 'v1/address.delete';
  /// 刪除條目
  static const String notePaDelete = 'v1/notepad.delete';
  /// 聊天记录
  static const String chatRoom = 'v1/chat.room';

  static const String msgList = 'v1/msg.list';
  /// 離開聊天室
  static const String leaveChatRoom = 'v1/chat.leave';

  /// 聊天室添加人員
  static const String chatUserAdd = 'v1/chat.user_add';

  /// 聊天室添加人員
  static const String chatChangeName = 'v1/chat.change_name';
  /// userQA
  static const String UserQa = 'p1/user.qa';
  /// 供应商发送广告
  static const String supplierCreateAd = 'v1/supplier.create_ad';


  /// 用户头像设置
  static const String updateAvatar = 'v1/user.update_avatar';

  static const String host = 'v1/public';
  static const String hostAuth = 'v1/auth';
  static const String upload = 'v1/upload';
  static const String pUpload = 'p1/upload';

  /// 退出登录
  static const String loginOut = 'v1/user.login_out';
}
