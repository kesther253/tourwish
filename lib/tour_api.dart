import 'dart:convert';
import 'package:http/http.dart' as http;

/// 빌드 시: --dart-define=TOUR_API_KEY=발급받은_일반인증키(Decoding)
const kTourKey = String.fromEnvironment('TOUR_API_KEY');
const _host = 'apis.data.go.kr';
// 활용신청한 버전에 맞게 변경 (KorService2 / KorService1)
const _base = '/B551011/KorService2';

class Place {
  final String id, title, addr, image, typeId;
  Place({required this.id, required this.title, required this.addr, required this.image, required this.typeId});

  factory Place.fromApi(Map<String, dynamic> j) => Place(
        id: '${j['contentid']}',
        title: '${j['title'] ?? ''}',
        addr: '${j['addr1'] ?? ''}',
        image: '${j['firstimage'] ?? ''}',
        typeId: '${j['contenttypeid'] ?? ''}',
      );
  factory Place.fromDoc(Map<String, dynamic> j) => Place(
        id: j['id'], title: j['title'], addr: j['addr'], image: j['image'], typeId: j['typeId']);
  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'addr': addr, 'image': image, 'typeId': typeId};
}

const areas = {
  '': '전국', '1': '서울', '2': '인천', '3': '대전', '4': '대구', '5': '광주', '6': '부산',
  '7': '울산', '8': '세종', '31': '경기', '32': '강원', '33': '충북', '34': '충남',
  '35': '경북', '36': '경남', '37': '전북', '38': '전남', '39': '제주',
};
const types = {
  '': '전체', '12': '관광지', '14': '문화시설', '15': '축제/행사', '28': '레포츠', '32': '숙박', '39': '음식점',
};

Future<List<Place>> fetchPlaces({String keyword = '', String area = '', String type = ''}) async {
  final search = keyword.trim().isNotEmpty;
  final params = <String, String>{
    'serviceKey': kTourKey, // 디코딩 키를 그대로 넣어야 함 (Uri가 인코딩) → 이중 인코딩 방지
    'MobileOS': 'ETC',
    'MobileApp': 'TourWish',
    '_type': 'json',
    'numOfRows': '30',
    'pageNo': '1',
      'arrange': 'Q',
    if (search) 'keyword': keyword.trim(),
    if (area.isNotEmpty) 'areaCode': area,
    if (type.isNotEmpty) 'contentTypeId': type,
  };
  final uri = Uri.https(_host, '$_base/${search ? 'searchKeyword2' : 'areaBasedList2'}', params);
  final res = await http.get(uri);
  if (res.statusCode != 200) throw Exception('API 오류 ${res.statusCode}: ${res.body}');
  final body = json.decode(utf8.decode(res.bodyBytes));
  final items = body['response']?['body']?['items'];
  if (items == null || items is String) return [];
  final list = items['item'];
  return (list as List).map((e) => Place.fromApi(e as Map<String, dynamic>)).toList();
}
