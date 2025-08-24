
class PhoneNumberModel {
  PhoneNumberModel({
      String? code, 
      Data? data, 
      String? message,}){
    _code = code;
    _data = data;
    _message = message;
}

  PhoneNumberModel.fromJson(dynamic json) {
    _code = json['code'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
    _message = json['message'];
  }
  String? _code;
  Data? _data;
  String? _message;
PhoneNumberModel copyWith({  String? code,
  Data? data,
  String? message,
}) => PhoneNumberModel(  code: code ?? _code,
  data: data ?? _data,
  message: message ?? _message,
);
  String? get code => _code;
  Data? get data => _data;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    map['message'] = _message;
    return map;
  }

}


class Data {
  Data({
    dynamic msgCode,
    List<AllCountry>? allCountry,
    List<dynamic>? hotCountry,
    dynamic isInCabinet,
    dynamic isPay,
    dynamic rentOrNot,
    dynamic isDeposit,
    dynamic deposit,
    dynamic payMoney,
    dynamic penaltyAmount,
    dynamic orderNo,
  }) {
    _msgCode = msgCode;
    _allCountry = allCountry;
    _hotCountry = hotCountry;
    _isInCabinet = isInCabinet;
    _isPay = isPay;
    _rentOrNot = rentOrNot;
    _isDeposit = isDeposit;
    _deposit = deposit;
    _payMoney = payMoney;
    _penaltyAmount = penaltyAmount;
    _orderNo = orderNo;
  }

  Data.fromJson(dynamic json) {
    _msgCode = json['msgCode'];
    if (json['allCountry'] != null) {
      _allCountry = [];
      json['allCountry'].forEach((v) {
        _allCountry?.add(AllCountry.fromJson(v));
      });
    }
    // Remove the Dynamic.fromJson call since hotCountry is empty and no structure is defined
    _hotCountry = json['hotCountry'] ?? []; // Default to empty list if null
    _isInCabinet = json['isInCabinet'];
    _isPay = json['isPay'];
    _rentOrNot = json['rentOrNot'];
    _isDeposit = json['isDeposit'];
    _deposit = json['deposit'];
    _payMoney = json['payMoney'];
    _penaltyAmount = json['penaltyAmount'];
    _orderNo = json['orderNo'];
  }

  dynamic _msgCode;
  List<AllCountry>? _allCountry;
  List<dynamic>? _hotCountry; // No need for a specific class unless structure is provided
  dynamic _isInCabinet;
  dynamic _isPay;
  dynamic _rentOrNot;
  dynamic _isDeposit;
  dynamic _deposit;
  dynamic _payMoney;
  dynamic _penaltyAmount;
  dynamic _orderNo;

  Data copyWith({
    dynamic msgCode,
    List<AllCountry>? allCountry,
    List<dynamic>? hotCountry,
    dynamic isInCabinet,
    dynamic isPay,
    dynamic rentOrNot,
    dynamic isDeposit,
    dynamic deposit,
    dynamic payMoney,
    dynamic penaltyAmount,
    dynamic orderNo,
  }) => Data(
    msgCode: msgCode ?? _msgCode,
    allCountry: allCountry ?? _allCountry,
    hotCountry: hotCountry ?? _hotCountry,
    isInCabinet: isInCabinet ?? _isInCabinet,
    isPay: isPay ?? _isPay,
    rentOrNot: rentOrNot ?? _rentOrNot,
    isDeposit: isDeposit ?? _isDeposit,
    deposit: deposit ?? _deposit,
    payMoney: payMoney ?? _payMoney,
    penaltyAmount: penaltyAmount ?? _penaltyAmount,
    orderNo: orderNo ?? _orderNo,
  );

  dynamic get msgCode => _msgCode;
  List<AllCountry>? get allCountry => _allCountry;
  List<dynamic>? get hotCountry => _hotCountry;
  dynamic get isInCabinet => _isInCabinet;
  dynamic get isPay => _isPay;
  dynamic get rentOrNot => _rentOrNot;
  dynamic get isDeposit => _isDeposit;
  dynamic get deposit => _deposit;
  dynamic get payMoney => _payMoney;
  dynamic get penaltyAmount => _penaltyAmount;
  dynamic get orderNo => _orderNo;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['msgCode'] = _msgCode;
    if (_allCountry != null) {
      map['allCountry'] = _allCountry?.map((v) => v.toJson()).toList();
    }
    if (_hotCountry != null) {
      map['hotCountry'] = _hotCountry; // No need to map if it's dynamic
    }
    map['isInCabinet'] = _isInCabinet;
    map['isPay'] = _isPay;
    map['rentOrNot'] = _rentOrNot;
    map['isDeposit'] = _isDeposit;
    map['deposit'] = _deposit;
    map['payMoney'] = _payMoney;
    map['penaltyAmount'] = _penaltyAmount;
    map['orderNo'] = _orderNo;
    return map;
  }
}


class AllCountry {
  AllCountry({
      String? country, 
      String? name, 
      String? code, 
      num? type, 
      String? abb, 
      String? image,}){
    _country = country;
    _name = name;
    _code = code;
    _type = type;
    _abb = abb;
    _image = image;
}

  AllCountry.fromJson(dynamic json) {
    _country = json['country'];
    _name = json['name'];
    _code = json['code'];
    _type = json['type'];
    _abb = json['abb'];
    _image = json['image'];
  }
  String? _country;
  String? _name;
  String? _code;
  num? _type;
  String? _abb;
  String? _image;
AllCountry copyWith({  String? country,
  String? name,
  String? code,
  num? type,
  String? abb,
  String? image,
}) => AllCountry(  country: country ?? _country,
  name: name ?? _name,
  code: code ?? _code,
  type: type ?? _type,
  abb: abb ?? _abb,
  image: image ?? _image,
);
  String? get country => _country;
  String? get name => _name;
  String? get code => _code;
  num? get type => _type;
  String? get abb => _abb;
  String? get image => _image;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['country'] = _country;
    map['name'] = _name;
    map['code'] = _code;
    map['type'] = _type;
    map['abb'] = _abb;
    map['image'] = _image;
    return map;
  }

}

