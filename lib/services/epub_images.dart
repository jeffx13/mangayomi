import 'package:archive/archive_io.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:path/path.dart' as p;

const _imageExtensions = {'.jpg', '.jpeg', '.png', '.gif', '.svg', '.webp'};

/// The images of the EPUB at [epubPath] that [html] points to, matched by file
/// name, so a section does not pull in every image of the book.
List<EpubResource> epubImagesUsedBy(String epubPath, String html) {
  final input = InputFileStream(epubPath);
  try {
    final images = <EpubResource>[];
    for (final file in ZipDecoder().decodeStream(input).files) {
      final name = p.posix.basename(file.name);
      if (!file.isFile ||
          !_imageExtensions.contains(p.extension(name).toLowerCase()) ||
          !(html.contains(name) ||
              html.contains(name.replaceAll(' ', '%20')))) {
        continue;
      }
      images.add(EpubResource(name: file.name, content: file.content));
    }
    return images;
  } finally {
    input.closeSync();
  }
}
