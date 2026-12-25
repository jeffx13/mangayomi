import 'package:flutter/foundation.dart';
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:re_editor/re_editor.dart';

/// One run of a source's function from the editor. It outlives the panel, which a
/// phone drops when another view shows.
class SourceTestRun extends ChangeNotifier {
  SourceTestRun(this.source, this.code);

  final Source? source;
  final CodeLineEditingController code;

  /// The function, by its place among the editor's.
  int serviceIndex = 0;
  int page = 1;
  String query = "";
  String url = "";
  String html = "";
  List<dynamic> filters = [];
  dynamic result;
  bool isLoading = false;
  String errorText = "";
  bool error = false;
  bool _disposed = false;

  void select(int index) {
    serviceIndex = index;
    notifyListeners();
  }

  void reset() {
    result = null;
    isLoading = false;
    error = false;
    errorText = "";
    filters = [];
    notifyListeners();
  }

  void _start() {
    result = null;
    isLoading = true;
    error = false;
    errorText = "";
    notifyListeners();
  }

  void _fail(Object e) {
    if (_disposed) return;
    error = true;
    errorText = e.toString();
    isLoading = false;
    notifyListeners();
  }

  void _done() {
    if (_disposed) return;
    isLoading = false;
    notifyListeners();
  }

  /// Saves the code, then runs the chosen function of the source with the
  /// inputs given.
  Future<void> execute(List<dynamic> filterList, String proxyServer) async {
    source?.sourceCode = code.text;
    if (source != null) await sourceRepository.save(source!);
    _start();
    if (source == null) return;
    try {
      Future<dynamic> Function(ExtensionService service)? serviceFunc;
      switch (serviceIndex) {
        case 0 || 1 || 2:
          final pages = await switch (serviceIndex) {
            0 => sourceWorkers.getPopular(
              source: source!,
              page: page,
              proxyServer: proxyServer,
            ),
            1 => sourceWorkers.getLatestUpdates(
              source: source!,
              page: page,
              proxyServer: proxyServer,
            ),
            _ => sourceWorkers.search(
              source: source!,
              query: query,
              page: page,
              filters: filterList,
              proxyServer: proxyServer,
            ),
          };
          result = pages!.toJson();
        case 3:
          final manga = await sourceWorkers.getDetail(
            source: source!,
            url: url,
            proxyServer: proxyServer,
          );
          result = manga.toJson();
        case 4:
          serviceFunc = (service) async => {
            "pages": (await service.getPageList(url))
                .map((e) => e.toJson())
                .toList(),
          };
        case 5:
          serviceFunc = (service) async =>
              (await service.getVideoList(url)).map((e) => e.toJson()).toList();
        case 6:
          serviceFunc = (service) => service.getHtmlContent("test", url);
        default:
          serviceFunc = (service) => service.cleanHtmlContent(html);
      }
      if (serviceFunc != null) {
        result = await withExtensionService(source!, proxyServer, serviceFunc);
      }
      _done();
    } catch (e) {
      _fail(e);
    }
  }

  /// Shows the pages [search] finds with the filters picked.
  Future<void> show(Future<MPages?> Function() search) async {
    if (_disposed) return;
    _start();
    try {
      final pages = await search();
      result = pages!.toJson();
      _done();
    } catch (e) {
      _fail(e);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
