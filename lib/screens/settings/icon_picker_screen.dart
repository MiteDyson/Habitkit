import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/themed_card.dart';

class IconPickerScreen extends StatelessWidget {
  final IconData selectedIcon;

  const IconPickerScreen({super.key, required this.selectedIcon});

  static const List<MapEntry<String, List<IconData>>> _categorizedIcons = [
    MapEntry('Activities', [
      LucideIcons.briefcase300, LucideIcons.radio300, LucideIcons.phone300, LucideIcons.shoppingCart300, 
      LucideIcons.anchor300, LucideIcons.armchair300, LucideIcons.luggage300, LucideIcons.bath300,
      LucideIcons.bed300, LucideIcons.bookOpen300, LucideIcons.code300, LucideIcons.braces300,
      LucideIcons.target300, LucideIcons.dices300, LucideIcons.gamepad2300, LucideIcons.headphones300,
      LucideIcons.sprout300, LucideIcons.tent300, LucideIcons.terminal300, LucideIcons.heartHandshake300,
      LucideIcons.wrench300, LucideIcons.mountain300, LucideIcons.flame300, LucideIcons.smartphone300,
      LucideIcons.newspaper300, LucideIcons.school300, LucideIcons.waves300, LucideIcons.brain300,
      LucideIcons.languages300, LucideIcons.ship300, LucideIcons.bike300, LucideIcons.hammer300,
      LucideIcons.cigarette300, LucideIcons.leaf300, LucideIcons.pill300, LucideIcons.umbrella300,
      LucideIcons.scale300, LucideIcons.flower2300, LucideIcons.settings300, LucideIcons.projector300,
      LucideIcons.mic300, LucideIcons.messageCircle300, LucideIcons.mapPin300, LucideIcons.plusSquare300,
      LucideIcons.monitorSmartphone300, LucideIcons.graduationCap300, LucideIcons.showerHead300, LucideIcons.droplet300,
      LucideIcons.stethoscope300, LucideIcons.microscope300, LucideIcons.partyPopper300, LucideIcons.users300,
      LucideIcons.baby300, LucideIcons.inbox300, LucideIcons.house300, LucideIcons.layoutGrid300,
      LucideIcons.users2300, LucideIcons.messageSquare300, LucideIcons.paintbrush300, LucideIcons.smile300,
      LucideIcons.washingMachine300, LucideIcons.glassWater300,
    ]),
    MapEntry('Sports', [
      LucideIcons.activity300, LucideIcons.award300, LucideIcons.bike300, LucideIcons.sailboat300,
      LucideIcons.target300, LucideIcons.heart300, LucideIcons.circle300, LucideIcons.dumbbell300,
      LucideIcons.footprints300, LucideIcons.personStanding300, LucideIcons.heartPulse300, LucideIcons.circle300,
      LucideIcons.circleDashed300, LucideIcons.circleDot300, LucideIcons.swords300, LucideIcons.club300,
    ]),
    MapEntry('Food and Beverages', [
      LucideIcons.apple300, LucideIcons.carrot300, LucideIcons.cherry300, LucideIcons.grape300,
      LucideIcons.citrus300, LucideIcons.banana300, LucideIcons.salad300, LucideIcons.croissant300,
      LucideIcons.cake300, LucideIcons.cookie300, LucideIcons.chefHat300, LucideIcons.beef300,
      LucideIcons.pizza300, LucideIcons.sandwich300, LucideIcons.soup300, LucideIcons.glassWater300,
      LucideIcons.cupSoda300, LucideIcons.beer300, LucideIcons.martini300, LucideIcons.wine300,
      LucideIcons.coffee300, LucideIcons.utensils300, LucideIcons.utensilsCrossed300,
    ]),
    MapEntry('Art', [
      LucideIcons.image300, LucideIcons.paintRoller300, LucideIcons.camera300, LucideIcons.paintbrush300,
      LucideIcons.palette300, LucideIcons.penTool300, LucideIcons.fileSignature300, LucideIcons.music300,
      LucideIcons.music2300, LucideIcons.music3300, LucideIcons.film300, LucideIcons.video300,
      LucideIcons.clapperboard300, LucideIcons.aperture300, LucideIcons.venetianMask300, LucideIcons.bookKey300,
      LucideIcons.listMusic300, LucideIcons.piano300, LucideIcons.guitar300, LucideIcons.drum300,
    ]),
    MapEntry('Financial', [
      LucideIcons.banknote300, LucideIcons.coins300, LucideIcons.briefcase300, LucideIcons.creditCard300,
      LucideIcons.dollarSign300, LucideIcons.euro300, LucideIcons.wallet300, LucideIcons.japaneseYen300,
      LucideIcons.poundSterling300, LucideIcons.bitcoin300, LucideIcons.indianRupee300, LucideIcons.pieChart300,
      LucideIcons.barChart300, LucideIcons.lineChart300, LucideIcons.trendingUp300, LucideIcons.piggyBank300,
      LucideIcons.scale300, LucideIcons.landmark300, LucideIcons.badgeDollarSign300,
    ]),
    MapEntry('Miscellaneous', [
      LucideIcons.loader300, LucideIcons.alarmClock300, LucideIcons.info300, LucideIcons.frown300,
      LucideIcons.smile300, LucideIcons.annoyed300, LucideIcons.meh300, LucideIcons.arrowDown300,
      LucideIcons.arrowLeft300, LucideIcons.arrowRight300, LucideIcons.arrowUp300, LucideIcons.atSign300,
      LucideIcons.bell300, LucideIcons.package300, LucideIcons.axe300, LucideIcons.trash300,
      LucideIcons.building300, LucideIcons.calendar300, LucideIcons.car300, LucideIcons.truck300,
      LucideIcons.checkCircle300, LucideIcons.clock300, LucideIcons.xCircle300, LucideIcons.cloudRain300,
      LucideIcons.cloudMoon300, LucideIcons.cloudSun300, LucideIcons.sun300, LucideIcons.moon300,
      LucideIcons.globe300, LucideIcons.leaf300, LucideIcons.trees300, LucideIcons.dog300,
      LucideIcons.cat300, LucideIcons.bug300, LucideIcons.settings300, LucideIcons.gem300,
      LucideIcons.ear300, LucideIcons.earOff300, LucideIcons.eye300, LucideIcons.fileText300,
      LucideIcons.lock300, LucideIcons.rocket300, LucideIcons.save300, LucideIcons.send300,
      LucideIcons.sliders300, LucideIcons.flame300,
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      LucideIcons.arrowLeft300,
                      size: 22,
                      color: isDark
                          ? const Color(0xFFaaaaaa)
                          : const Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Icon',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categorizedIcons.length,
                itemBuilder: (ctx, catIndex) {
                  final category = _categorizedIcons[catIndex];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (catIndex > 0) const SizedBox(height: 16),
                      Text(
                        category.key,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? const Color(0xFF888888)
                              : const Color(0xFF999999),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                        itemCount: category.value.length,
                        itemBuilder: (ctx, i) {
                          final icon = category.value[i];
                          final isSelected = icon == selectedIcon;
                          return GestureDetector(
                            onTap: () => Navigator.pop(context, icon),
                            child: ThemedCard(
                              color: isDark
                                  ? const Color(0xFF1a1a1a)
                                  : const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(8),
                              child: Center(
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: isSelected 
                                      ? AppTheme.purple 
                                      : (isDark
                                          ? const Color(0xFFaaaaaa)
                                          : const Color(0xFF666666)),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
