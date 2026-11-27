import "dart:io";
import "package:image/image.dart" as img;
import "package:path/path.dart" as p;

void main() {
  final dir = Directory(p.join("brand", "qa"));
  stdout.writeln("dir exists: ${dir.existsSync()}");
  for (final entity in dir.listSync()) {
    stdout.writeln("found ${entity.path}");
    if (entity is! File) continue;
    final name = p.basename(entity.path);
    if (!name.endsWith(".png") || name.startsWith("preview_")) continue;
    final bytes = entity.readAsBytesSync();
    stdout.writeln("bytes ${bytes.length}");
    final decoded = img.decodePng(bytes) ?? img.decodeImage(bytes);
    if (decoded == null) {
      stdout.writeln("decode failed");
      continue;
    }
    final small = img.copyResize(decoded, width: 540);
    final outPath = p.join(dir.path, "preview_${p.basenameWithoutExtension(name)}.jpg");
    File(outPath).writeAsBytesSync(img.encodeJpg(small, quality: 70));
    stdout.writeln("wrote $outPath ${decoded.width}x${decoded.height}");
  }
}
