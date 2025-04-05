import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/database_helper.dart';
import '../service/loading_service.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();

  double _rollingDuration = 3; // 기본 3초

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rollingDuration = prefs.getDouble('rolling_duration') ?? 3;
    });
  }

  Future<void> _updateRollingDuration(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('rolling_duration', value);
  }

  Future<void> _clearHistory() async {
    try {
      await LoadingService.withLoading(() async {
        await dbHelper.clearSelectedMenuHistory();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('검색 기록이 삭제되었습니다.')),
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('검색 기록 삭제 중 오류가 발생했습니다: ${e.toString()}')),
        );
      }
      print('검색 기록 삭제 오류: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "점심메뉴 추출 시간",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black
                    ),
                  ),
                  SizedBox(height: 8),
                  Slider(
                    value: _rollingDuration,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: "${_rollingDuration.toStringAsFixed(0)}초",
                    activeColor: Colors.black,
                    thumbColor: Colors.black,
                    onChanged: (value) {
                      setState(() {
                        _rollingDuration = value;
                      });
                    },
                    onChangeEnd: (value) async {
                      await _updateRollingDuration(value);
                    },
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        "검색 전체 기록 지우기",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black
                        ),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: () {
                          _clearHistory();
                        },
                        child: Container(
                          height: 48,
                          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black,
                          ),
                          child: Center(
                            child: Text(
                              "지우기",
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // 하단 버전 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "v 0.1.0",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.withAlpha(128),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "문의 : jaehyuk.dev@gmail.com",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.withAlpha(128),
                    ),
                  )
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}