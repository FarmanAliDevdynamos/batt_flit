/// code : ""
/// data : {}
/// message : ""

class VerificationCodeModel {
  VerificationCodeModel({
      String? code, 
      dynamic data, 
      String? message,}){
    _code = code;
    _data = data;
    _message = message;
}

  VerificationCodeModel.fromJson(dynamic json) {
    _code = json['code'];
    _data = json['data'];
    _message = json['message'];
  }
  String? _code;
  dynamic _data;
  String? _message;
VerificationCodeModel copyWith({  String? code,
  dynamic data,
  String? message,
}) => VerificationCodeModel(  code: code ?? _code,
  data: data ?? _data,
  message: message ?? _message,
);
  String? get code => _code;
  dynamic get data => _data;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['data'] = _data;
    map['message'] = _message;
    return map;
  }

}