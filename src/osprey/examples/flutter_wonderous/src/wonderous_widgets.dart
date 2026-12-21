// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousWidgets

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';

/// Reusable bordered rounded container shared across all Wonderous panels and pills.
Widget framedBox({
  required int bg,
  required int border,
  required double radius,
  required Widget child,
  double padH = 12.0,
  double padV = 10.0,
  double borderWidth = 1.0,
  double? width,
  double? height,
  Alignment? alignment,
}) => Container(
  width: width, height: height, alignment: alignment,
  padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius), border: Border.all(color: border, width: borderWidth)),
  child: child,
);

/// Shared dark gold-bordered era/year badge used on both the hero arch and timeline cards.
Widget eraBadge(String label, double width, double radius, int bg, int fg, {double? height, double padV = 5.0}) => framedBox(
  width: width, height: height, alignment: Alignment.center,
  bg: bg, border: AppColors.accent1, radius: radius, padH: 6.0, padV: padV,
  child: Text(label, style: wonderStyle(11.0, fg, weight: 500, letterSpacing: 0.5)),
);

/// Compact styled pill label (wrapped in `GestureDetector` by `AppState`).
Widget wonderPillView(String label, bool active, int activeBg, int activeFg, int idleFg) => framedBox(
  bg: active ? activeBg : AppColors.panelDark, border: active ? activeBg : AppColors.borderGold,
  radius: 18.0, padH: 12.0, padV: 7.0,
  child: Text(label, style: wonderStyle(12.0, active ? activeFg : idleFg, weight: 500, letterSpacing: 0.5)),
);

/// Gold-accented primary call-to-action pill with subtle elevation.
Widget wonderPrimaryCtaView(String label, IconData icon) => Card(
  color: AppColors.accent1, elevation: 2.0, margin: EdgeInsets.zero,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
  child: Padding(
    padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
    child: Row(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, spacing: 8.0,
      children: [Text(label, style: wonderStyle(14.0, AppColors.black, weight: 700)), Icon(icon, size: 18.0, color: AppColors.black)],
    ),
  ),
);

/// Stacked two-line text column used inside cards and tiles.
Widget textStack(String top, TextStyle topStyle, String bottom, TextStyle bottomStyle, {bool wrap = false, double gap = 2.0}) => Column(
  mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: gap,
  children: [
    Text(top, style: topStyle, softWrap: wrap, overflow: wrap ? null : TextOverflow.ellipsis),
    Text(bottom, style: bottomStyle, softWrap: wrap, overflow: wrap ? null : TextOverflow.ellipsis),
  ],
);

/// Shared icon + title + subtitle + trailing card for discovery, artifacts, and collectibles.
Widget iconListCard({
  required Widget leading,
  required String topText,
  required TextStyle topStyle,
  required String bottomText,
  required TextStyle bottomStyle,
  required Widget trailing,
  required int bg,
  required int border,
  double radius = 12.0,
}) => framedBox(
  bg: bg, border: border, radius: radius,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center, spacing: 10.0,
    children: [leading, Expanded(child: textStack(topText, topStyle, bottomText, bottomStyle)), trailing],
  ),
);

/// Single fact stat tile used in the Editorial facts strip.
Widget factBox(String label, String value) => Expanded(
  child: framedBox(
    bg: AppColors.creamCard, border: AppColors.accent2, radius: 12.0, padH: 10.0,
    child: textStack(label, wonderEyebrowStyle(AppColors.caption), value, wonderStyle(12.0, AppColors.black, weight: 700), gap: 3.0),
  ),
);

/// Signature Wonderous pull quote card with terracotta border.
Widget quoteCard(String quote, String author) => framedBox(
  bg: AppColors.creamCard, border: AppColors.accent1, borderWidth: 1.5, radius: 14.0, padH: 14.0, padV: 14.0,
  child: textStack('"$quote"', wonderStyle(14.0, AppColors.black, weight: 700, height: 1.3), '- $author', wonderStyle(11.0, AppColors.accent3, weight: 500), wrap: true, gap: 6.0),
);

/// Editorial hidden artifact discovery banner.
Widget discoveryBannerView(CollectibleData item, bool found, Widget action) => iconListCard(
  leading: Icon(found ? Icons.star : Icons.auto_awesome, size: 22.0, color: AppColors.accent1),
  topText: 'FIELD DISCOVERY', topStyle: wonderEyebrowStyle(AppColors.accent1),
  bottomText: item.title, bottomStyle: wonderStyle(13.0, AppColors.offWhite, weight: 700),
  trailing: action, bg: AppColors.black, border: AppColors.accent1, radius: 14.0,
);

/// Featured artifact detail card in the museum Artifacts tab.
Widget artifactShowcaseView(ArtifactData item, int index, int total, Widget nextAction) => framedBox(
  bg: AppColors.greyStrong, border: AppColors.accent1, borderWidth: 1.2, radius: 16.0, padH: 14.0, padV: 14.0,
  child: Column(
    mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 8.0,
    children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${item.category} · ${item.date}', style: wonderEyebrowStyle(AppColors.accent1)),
        Text('${satAdd(index, 1)} / $total', style: wonderStyle(11.0, AppColors.accent2, weight: 500)),
      ]),
      textStack(item.title, wonderStyle(18.0, AppColors.offWhite, weight: 700), item.museum, wonderStyle(12.0, AppColors.accent2, weight: 500), wrap: true, gap: 4.0),
      Text(item.summary, style: wonderStyle(13.0, AppColors.offWhite, height: 1.42), softWrap: true),
      Align(alignment: Alignment.centerRight, child: nextAction),
    ],
  ),
);

/// Compact selectable artifact row below the showcase card.
Widget artifactTileView(ArtifactData item, bool active) => iconListCard(
  leading: Icon(Icons.museum, size: 18.0, color: active ? AppColors.accent1 : AppColors.greyMedium),
  topText: item.title, topStyle: wonderStyle(13.0, AppColors.offWhite, weight: 700),
  bottomText: '${item.date} · ${item.category}', bottomStyle: wonderStyle(11.0, AppColors.accent2, weight: 500),
  trailing: Icon(Icons.chevron_right, size: 18.0, color: AppColors.accent2),
  bg: active ? AppColors.panelDark : AppColors.greyStrong, border: active ? AppColors.accent1 : AppColors.panelDark,
);

/// Single milestone card along the vertical Timeline rail.
Widget timelineCard(TimelineEvent event) => framedBox(
  bg: AppColors.greyStrong, border: AppColors.panelDark, radius: 12.0, padV: 12.0,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start, spacing: 12.0,
    children: [
      eraBadge(event.year, 78.0, 8.0, AppColors.black, AppColors.accent1),
      Expanded(child: textStack(event.title, wonderStyle(14.0, AppColors.offWhite, weight: 700), event.detail, wonderStyle(12.0, AppColors.accent2, height: 1.38), wrap: true, gap: 3.0)),
    ],
  ),
);

/// Global era list row for jumping directly to any of the 8 Wonders.
Widget worldEraRowView(WonderData w, bool active) => framedBox(
  bg: active ? w.bgColor : AppColors.greyStrong, border: active ? AppColors.accent1 : AppColors.panelDark,
  radius: 10.0, padV: 8.0,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center, spacing: 10.0,
    children: [
      Container(width: 14.0, height: 14.0, decoration: BoxDecoration(color: w.fgColor, borderRadius: BorderRadius.circular(7.0))),
      Expanded(child: Text(w.title, style: wonderStyle(13.0, AppColors.offWhite, weight: 700), overflow: TextOverflow.ellipsis)),
      Text(w.era, style: wonderStyle(11.0, AppColors.accent1, weight: 500)),
    ],
  ),
);

/// Collectible item tile in the Collection tracker tab.
Widget collectibleCardView(CollectibleData item, bool found) => iconListCard(
  leading: Icon(found ? Icons.check_circle : Icons.star_border, size: 22.0, color: found ? AppColors.accent1 : AppColors.greyMedium),
  topText: item.title, topStyle: wonderStyle(13.0, AppColors.offWhite, weight: 700),
  bottomText: item.subtitle, bottomStyle: wonderStyle(11.0, AppColors.accent2),
  trailing: Text(found ? 'Found' : 'Discover', style: wonderStyle(11.0, found ? AppColors.accent1 : AppColors.accent2, weight: 500)),
  bg: found ? AppColors.panelDark : AppColors.greyStrong, border: found ? AppColors.accent1 : AppColors.panelDark,
);
