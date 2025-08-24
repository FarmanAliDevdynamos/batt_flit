class NearStationModel {
  String? code;
  List<Data>? data;
  String? message;

  NearStationModel({this.code, this.data, this.message});

  NearStationModel.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data {
  int? id;
  String? branchName;
  double? lng;
  double? lat;
  String? openTime;
  double? distance;
  bool? isBusiness;
  String? logo;
  Null wallpaper;
  String? address;
  String? addressMap;
  Null website;
  Null facebook;
  Null instagram;
  Null landlinePhone;
  int? rent;
  int? recovery;
  Null billing;
  String? timeZoneId;
  int? cabinetType;

  Data(
      {this.id,
        this.branchName,
        this.lng,
        this.lat,
        this.openTime,
        this.distance,
        this.isBusiness,
        this.logo,
        this.wallpaper,
        this.address,
        this.addressMap,
        this.website,
        this.facebook,
        this.instagram,
        this.landlinePhone,
        this.rent,
        this.recovery,
        this.billing,
        this.timeZoneId,
        this.cabinetType});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    branchName = json['branchName'];
    lng = json['lng'];
    lat = json['lat'];
    openTime = json['openTime'];
    distance = json['distance'];
    isBusiness = json['isBusiness'];
    logo = json['logo'];
    wallpaper = json['wallpaper'];
    address = json['address'];
    addressMap = json['addressMap'];
    website = json['website'];
    facebook = json['facebook'];
    instagram = json['instagram'];
    landlinePhone = json['landlinePhone'];
    rent = json['rent'];
    recovery = json['recovery'];
    billing = json['billing'];
    timeZoneId = json['timeZoneId'];
    cabinetType = json['cabinetType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['branchName'] = this.branchName;
    data['lng'] = this.lng;
    data['lat'] = this.lat;
    data['openTime'] = this.openTime;
    data['distance'] = this.distance;
    data['isBusiness'] = this.isBusiness;
    data['logo'] = this.logo;
    data['wallpaper'] = this.wallpaper;
    data['address'] = this.address;
    data['addressMap'] = this.addressMap;
    data['website'] = this.website;
    data['facebook'] = this.facebook;
    data['instagram'] = this.instagram;
    data['landlinePhone'] = this.landlinePhone;
    data['rent'] = this.rent;
    data['recovery'] = this.recovery;
    data['billing'] = this.billing;
    data['timeZoneId'] = this.timeZoneId;
    data['cabinetType'] = this.cabinetType;
    return data;
  }
}