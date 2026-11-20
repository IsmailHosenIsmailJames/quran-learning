import "dart:convert";
import "dart:io";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("Noorani Qaida Curriculum Verification", () {
    test("tracks_index.json registers all 13 Noorani lessons", () {
      final file = File("assets/qaida/tracks_index.json");
      expect(file.existsSync(), isTrue);

      final List<dynamic> tracks = jsonDecode(file.readAsStringSync());
      final nooraniTrack = tracks.firstWhere((t) => t["trackId"] == "noorani");

      expect(nooraniTrack["totalLessons"], 13);
      final List<dynamic> fileNames = nooraniTrack["lessonFileNames"];
      expect(fileNames.length, 13);
      for (int i = 1; i <= 13; i++) {
        final expected = "lesson_${i.toString().padLeft(2, '0')}.json";
        expect(fileNames.contains(expected), isTrue,
            reason: "Missing $expected in lessonFileNames");
      }
    });

    test("All 13 lesson JSON files are valid and well-structured", () {
      for (int i = 1; i <= 13; i++) {
        final fileName =
            "assets/qaida/noorani/lesson_${i.toString().padLeft(2, '0')}.json";
        final file = File(fileName);
        expect(file.existsSync(), isTrue, reason: "$fileName does not exist");

        final Map<String, dynamic> data = jsonDecode(file.readAsStringSync());
        expect(data["lessonId"], isNotEmpty);
        expect(data["order"], i);
        expect(data["titleBn"], isNotEmpty);
        expect(data["lessonType"], isNotEmpty);

        final List<dynamic> items = data["items"];
        expect(items, isNotEmpty,
            reason: "$fileName must have at least one item");

        for (final item in items) {
          expect(item["itemId"], isNotEmpty);
          expect(item["arabicIndopak"], isNotEmpty);
          expect(item["arabicUthmani"], isNotEmpty);
          expect(item["transliterationBn"], isNotEmpty);
          expect(item["displayOrder"], isNotNull);
        }
      }
    });
  });
}
