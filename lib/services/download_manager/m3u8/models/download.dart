import 'package:mangayomi/models/manga.dart';

class DownloadComplete {}

class DownloadProgress {
  final int completed;
  final int total;
  bool isCompleted;
  ItemType itemType;

  DownloadProgress(
    this.completed,
    this.total,
    this.itemType, {
    this.isCompleted = false,
  });

  @override
  String toString() {
    return 'DownloadProgress(completed: $completed, total: $total, isCompleted: $isCompleted)';
  }
}
