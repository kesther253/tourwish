import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'tour_api.dart';

CollectionReference<Map<String, dynamic>> _favCol() => FirebaseFirestore.instance
    .collection('users')
    .doc(FirebaseAuth.instance.currentUser!.uid)
    .collection('favorites');

Future<void> _toggleFav(Place p, bool faved) => faved
    ? _favCol().doc(p.id).delete()
    : _favCol().doc(p.id).set({
        ...p.toMap(),
        'memo': '',
        'rating': 0,
        'at': FieldValue.serverTimestamp(),
      });

Widget _img(String url, {double? height}) {
  Widget ph() => Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.teal.shade100, Colors.cyan.shade50]),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.landscape, size: 44, color: Colors.teal.shade300),
      );
  if (url.isEmpty) return ph();
  return Image.network(
    url.replaceFirst('http://', 'https://'),
    fit: BoxFit.cover,
    width: double.infinity,
    height: height,
    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
    errorBuilder: (_, __, ___) => ph(),
  );
}

void _showDetail(BuildContext context, Place p, bool faved) {
  showDialog(
    context: context,
    builder: (c) => Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            _img(p.image, height: 260),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (types[p.typeId] != null)
                  Chip(
                    label: Text(types[p.typeId]!),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.teal.shade50,
                  ),
                const SizedBox(height: 8),
                Text(p.title, style: Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.place, size: 18, color: Colors.teal),
                  const SizedBox(width: 4),
                  Expanded(child: Text(p.addr)),
                ]),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: () => Navigator.pop(c), child: const Text('닫기')),
                ),
              ]),
            ),
          ]),
        ),
      ),
    ),
  );
}

class PlaceCard extends StatelessWidget {
  final Place place;
  final bool faved;
  final Widget? extra;
  final VoidCallback onTap;
  const PlaceCard({super.key, required this.place, required this.faved, required this.onTap, this.extra});

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Stack(fit: StackFit.expand, children: [
                _img(place.image),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: Icon(faved ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                      onPressed: () => _toggleFav(place, faved),
                    ),
                  ),
                ),
                if (types[place.typeId] != null)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                      child: Text(types[place.typeId]!, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(place.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(place.addr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                if (extra != null) ...[const SizedBox(height: 6), extra!],
              ]),
            ),
          ]),
        ),
      );
}

const _grid = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 300,
  childAspectRatio: 0.85,
  mainAxisSpacing: 14,
  crossAxisSpacing: 14,
);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
          builder: (c, s) => Text(
            '${s.data?.data()?['name'] ?? user.displayName ?? user.email}님의 여행',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          IconButton(
            tooltip: '로그아웃',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: _tab == 0 ? const SearchTab() : const FavoriteTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: '탐색'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: '마이페이지'),
        ],
      ),
    );
  }
}

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});
  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final TextEditingController _kw = TextEditingController();
  String _area = '', _type = '', _theme = '';
  late Future<List<Place>> _future = _load();

  final Map<String, String> _themeMap = {
    'all': '전체 추천',
    '12': '📍 관광지',
    '15': '🎉 축제/행사',
    '32': '🏨 숙박',
    '39': '🍴 맛집',
  };

  Future<List<Place>> _load() => fetchPlaces(keyword: _kw.text, area: _area, type: _type);

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

    Widget _chips(Map<String, String> m, String sel, void Function(String) onSel, {bool dark = false}) => SizedBox(
        height: 42,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: m.entries
              .map((e) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        e.value,
                        overflow: TextOverflow.ellipsis, // 글자가 길면 ... 처리
                        maxLines: 1,
                      ),
                      labelStyle: const TextStyle(fontSize: 13), // 글자 크기 살짝 축소
                      selected: sel == e.key,
                      onSelected: (bool selected) {
                        onSel(e.key);
                      },
                    ),
                  ))
              .toList(),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          decoration: const BoxDecoration(
            color: Colors.teal,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('어디로 떠나볼까요?', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  controller: _kw,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: '키워드 검색 (예: 해변, 한옥)',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: _refresh),
                  ),
                  onSubmitted: (_) => _refresh(),
                ),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _chips(_themeMap, _theme, (v) {
          setState(() {
            _theme = v;
            if (v != 'all') {
              _type = v;
              _kw.clear();
            } else {
              _type = '';
            }
          });
          _refresh();
        }),
        _chips(areas, _area, (v) {
          setState(() => _area = v);
          _refresh();
        }),
        _chips(types, _type, (v) {
          setState(() => _type = v);
          _refresh();
        }),
        const SizedBox(height: 6),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _favCol().snapshots(),
            builder: (c, favSnap) {
              final favIds = favSnap.data?.docs.map((d) => d.id).toSet() ?? <String>{};
              return FutureBuilder<List<Place>>(
                future: _future,
                builder: (c, s) {
                  if (s.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (s.hasError) {
                    return Center(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText('불러오기 실패: ${s.error}')));
                  }
                  final list = s.data!;
                  if (list.isEmpty) return const Center(child: Text('검색 결과가 없습니다.'));
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: _grid,
                    itemCount: list.length,
                    itemBuilder: (c, i) {
                      final p = list[i];
                      final f = favIds.contains(p.id);
                      return PlaceCard(place: p, faved: f, onTap: () => _showDetail(context, p, f));
                    },
                  );
                },
              );
            },
          ),
        ),
      ]);
}


class FavoriteTab extends StatelessWidget {
  const FavoriteTab({super.key});

  Future<void> _edit(BuildContext context, String id, Map<String, dynamic> d) async {
    final memo = TextEditingController(text: d['memo'] ?? '');
    int rating = (d['rating'] ?? 0) as int;
    await showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(d['title']),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  icon: Icon(i < rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 32),
                  onPressed: () => setS(() => rating = i + 1),
                ),
              ),
            ),
            TextField(controller: memo, decoration: const InputDecoration(labelText: '한줄 메모', border: OutlineInputBorder())),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('취소')),
            FilledButton(
              onPressed: () async {
                await _favCol().doc(id).update({'memo': memo.text.trim(), 'rating': rating});
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _favCol().orderBy('at', descending: true).snapshots(),
        builder: (c, s) {
          if (s.hasError) return Center(child: Text('오류: ${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final docs = s.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('찜한 장소가 없어요.\n탐색 탭에서 ♥를 눌러보세요!', textAlign: TextAlign.center));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: _grid,
            itemCount: docs.length,
            itemBuilder: (c, i) {
              final doc = docs[i];
              final d = doc.data();
              final rating = (d['rating'] ?? 0) as int;
              final memo = '${d['memo'] ?? ''}';
              return PlaceCard(
                place: Place.fromDoc(d),
                faved: true,
                onTap: () => _edit(context, doc.id, d),
                extra: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: List.generate(5, (k) => Icon(k < rating ? Icons.star : Icons.star_border, size: 16, color: Colors.amber))),
                  Text(memo.isEmpty ? '눌러서 메모 작성' : memo,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.teal)),
                ]),
              );
            },
          );
        },
      );
}
