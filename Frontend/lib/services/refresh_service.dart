import 'dart:async';

class RefreshService {
  static final RefreshService _instance = RefreshService._internal();
  factory RefreshService() => _instance;
  RefreshService._internal();

  final StreamController<String> _refreshController = StreamController<String>.broadcast();
  
  Stream<String> get refreshStream => _refreshController.stream;

  void refreshExpenses() {
    _refreshController.add('expenses');
  }

  void refreshGroups() {
    _refreshController.add('groups');
  }

  void refreshActivities() {
    _refreshController.add('activities');
  }

  void refreshHome() {
    _refreshController.add('home');
  }

  void refreshAll() {
    _refreshController.add('all');
  }

  void dispose() {
    _refreshController.close();
  }
}