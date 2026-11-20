import "package:flutter_test/flutter_test.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";

void main() {
  group("Qaida Vocabulary & Makhraj Management Tests", () {
    test("MakhrajPreset contains exactly 17 authentic presets", () {
      final presets = MakhrajPreset.authentic17Presets;
      expect(presets.length, 17);

      for (int i = 0; i < 17; i++) {
        final p = presets[i];
        expect(p.id, i + 1);
        expect(p.numberBn, isNotEmpty);
        expect(p.zoneKey, isIn(["jauf", "halq", "lisan", "shafatan", "khaishum"]));
        expect(p.zoneNameBn, isNotEmpty);
        expect(p.titleBn, isNotEmpty);
        expect(p.guideBn, isNotEmpty);
      }
    });

    test("MakhrajPreset serialization and deserialization works correctly", () {
      const preset = MakhrajPreset(
        id: 5,
        numberBn: "৫",
        zoneKey: "lisan",
        zoneNameBn: "লিসান (জিহ্বা)",
        letters: "ق",
        titleBn: "মাখরাজ ৫: জিহ্বার গোড়া ও নরম তালু",
        titleEn: "Makhraj 5: Deep tongue root & soft palate",
        guideBn: "জিহ্বার গোড়া তার বরাবর ওপরের নরম তালুর সাথে লাগিয়ে ক্বফ (ق) উচ্চারিত হয়।",
        guideEn: "Tongue root touches the opposite upper soft palate.",
      );

      final json = preset.toJson();
      expect(json["id"], 5);
      expect(json["letters"], "ق");

      final reconstructed = MakhrajPreset.fromJson(json);
      expect(reconstructed.id, 5);
      expect(reconstructed.titleBn, preset.titleBn);
      expect(reconstructed.guideBn, preset.guideBn);
      expect(reconstructed.zoneKey, "lisan");
    });

    test("QaidaItem supports isCustom flag and MakhrajInfo", () {
      const makhraj = MakhrajInfo(
        zoneKey: "lisan",
        titleBn: "মাখরাজ ৫: জিহ্বার গোড়া ও নরম তালু",
        guideBn: "জিহ্বার গোড়া তার বরাবর ওপরের নরম তালুর সাথে লাগিয়ে ক্বফ (ق) উচ্চারিত হয়।",
      );

      const item = QaidaItem(
        itemId: "custom_item_01",
        arabicIndopak: "قَالَ",
        arabicUthmani: "قَالَ",
        transliterationBn: "ক্ব-লা",
        transliterationEn: "Qaala",
        tajweedTag: "heavy",
        makhraj: makhraj,
        displayOrder: 950,
        isCustom: true,
      );

      expect(item.isCustom, isTrue);
      expect(item.makhraj, isNotNull);
      expect(item.makhraj!.titleBn, contains("মাখরাজ ৫"));
      expect(item.tajweedTag, "heavy");

      final json = item.toJson();
      expect(json["itemId"], "custom_item_01");
      expect(json["isCustom"], isTrue);

      final reconstructed = QaidaItem.fromJson(json);
      expect(reconstructed.itemId, "custom_item_01");
      expect(reconstructed.isCustom, isTrue);
      expect(reconstructed.makhraj?.titleBn, item.makhraj?.titleBn);
    });

    test("Curriculum merging correctly merges base items and custom items in order", () {
      const baseLesson = QaidaLesson(
        lessonId: "lesson_01",
        trackId: "noorani",
        order: 1,
        titleEn: "Isolated Letters",
        titleBn: "একক হরফ",
        items: [
          QaidaItem(
            itemId: "item_01",
            arabicIndopak: "ا",
            arabicUthmani: "ا",
            transliterationBn: "আলিফ",
            transliterationEn: "Alif",
            displayOrder: 1,
          ),
          QaidaItem(
            itemId: "item_02",
            arabicIndopak: "ب",
            arabicUthmani: "ب",
            transliterationBn: "বা",
            transliterationEn: "Baa",
            displayOrder: 2,
          ),
        ],
      );

      final customItems = [
        const QaidaItem(
          itemId: "custom_99",
          arabicIndopak: "كِتَابٌ",
          arabicUthmani: "كِتَٰبٌ",
          transliterationBn: "কিতাবুন",
          transliterationEn: "Kitaabun",
          displayOrder: 3,
          isCustom: true,
        ),
      ];

      // Merging logic
      final Map<String, QaidaItem> itemMap = {};
      for (final item in baseLesson.items) {
        itemMap[item.itemId] = item;
      }
      for (final item in customItems) {
        itemMap[item.itemId] = item;
      }
      final mergedItems = itemMap.values.toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

      final mergedLesson = baseLesson.copyWith(items: mergedItems);

      expect(mergedLesson.items.length, 3);
      expect(mergedLesson.items.last.itemId, "custom_99");
      expect(mergedLesson.items.last.arabicIndopak, "كِتَابٌ");
      expect(mergedLesson.items.last.isCustom, isTrue);
    });
  });
}
