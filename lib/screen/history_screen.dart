import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/database_helper.dart';
import '../service/loading_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();

  List<Map<String, dynamic>> _menusHistory = []; // ✅ 최근 선택된 메뉴 리스트

  Future<void> _loadAllMenus() async {
    try {
      await LoadingService.withLoading(() async {
        List<Map<String, dynamic>> allMenus = await dbHelper.getAllMenus();
        if (mounted) {
          setState(() {
            _menusHistory = allMenus;
          });
        }
      });
    } catch (e) {
      print('메뉴 히스토리 로딩 오류: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('메뉴 히스토리 로딩 중 오류가 발생했습니다.')),
        );
      }
    }
  }

  Future<void> _deleteMenu(int id) async {
    await dbHelper.deleteSelectedMenu(id); // ✅ DB에서 삭제
    // 삭제 후 리스트 다시 로드 (LoadingService 내부에서)
    List<Map<String, dynamic>> allMenus = await dbHelper.getAllMenus();
    if (mounted) {
      setState(() {
        _menusHistory = allMenus;
      });
    }
  }

  Future<void> _launchNaverMap(String keyword) async {
    try {
      await LoadingService.withLoading(() async {
        final encodedKeyword = Uri.encodeComponent(keyword);
        final appSchemeUrl = "nmap://search?query=$encodedKeyword&appname=com.app.lunch_mate";
        final webUrl = "https://m.map.naver.com/search2/search.naver?query=$encodedKeyword";

        if (await canLaunchUrl(Uri.parse(appSchemeUrl))) {
          await launchUrl(Uri.parse(appSchemeUrl));
        } else {
          await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
        }
      });
    } catch (e) {
      print('네이버 지도 열기 오류: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('지도 앱 실행 중 오류가 발생했습니다.')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAllMenus();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    if (_menusHistory.isEmpty) {
      // 리스트가 비어있을 때 화면 전체를 차지하는 센터 위젯
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16),
            Text(
              "히스토리가 비어있습니다.",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    // 리스트가 있을 때 정상 표시
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 8),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16),
            padding: EdgeInsets.all(16),
            width: size.width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ..._menusHistory.map((menu) => Dismissible(
                  key: Key(menu['id'].toString()), // ✅ 각 항목에 고유 키 부여
                  direction: DismissDirection.endToStart, // ✅ 왼쪽으로 스와이프 시 삭제
                  background: Container(
                    color: Color(0xFFFF6B6B),
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.only(right: 20),
                    child: Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    _deleteMenu(menu['id']); // ✅ 삭제 함수 호출
                  },
                  child: Container(
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Color(0xFFF9FAFB),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(menu['name'], style: TextStyle(fontSize: 14, color: Colors.black)),
                            Text(DateFormat("yyyy-MM-dd HH:mm").format(DateTime.parse(menu['selected_at'])), style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                          ],
                        ),
                        GestureDetector(
                          onTap: () async => _launchNaverMap(menu['name']),
                          child: Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}