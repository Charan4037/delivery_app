import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/language/domain/models/language_model.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';

/// One language in the list: a round flag, the name and a green tick on the chosen one. The chosen card gets a soft green fill
/// and a green border.
class LanguageCardWidget extends StatelessWidget {
  final LanguageModel languageModel;
  final LocalizationController localizationController;
  final int index;
  final bool fromBottomSheet;
  const LanguageCardWidget({super.key, required this.languageModel, required this.localizationController, required this.index, this.fromBottomSheet = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isSelected = localizationController.selectedLanguageIndex == index;
    final BorderRadius radius = BorderRadius.circular(18);
    final Color selectedBg = t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4);
    /// inside a sheet (white) the cards are the soft page colour so they still stand out
    final Color background = isSelected ? selectedBg : (fromBottomSheet && !t.dark ? t.page : t.card);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true, selected: isSelected, label: languageModel.languageName,
        child: Material(
          color: background, borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () {
              if(fromBottomSheet){
                localizationController.setLanguage(Locale(
                  AppConstants.languages[index].languageCode!,
                  AppConstants.languages[index].countryCode,
                ), fromBottomSheet: fromBottomSheet);
              }
              localizationController.setSelectLanguageIndex(index);
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: background, borderRadius: radius,
                border: Border.all(color: isSelected ? t.brand : t.cardBorder, width: isSelected ? 1.6 : 1),
                boxShadow: isSelected || fromBottomSheet ? null : t.cardShadow,
              ),
              child: Row(children: [

                ClipOval(child: Image.asset(languageModel.imageUrl!, width: 36, height: 36, cacheWidth: 72, cacheHeight: 72, fit: BoxFit.cover)),
                const SizedBox(width: 14),

                Expanded(child: Text(
                  languageModel.languageName!, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 16, height: 1.25, color: t.text),
                )),
                const SizedBox(width: 10),

                isSelected ? Icon(Icons.check_circle_rounded, color: t.brand, size: 26) : Container(
                  height: 24, width: 24,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.neutralTileBorder, width: 1.6)),
                ),

              ]),
            ),
          ),
        ),
      ),
    );
  }
}
