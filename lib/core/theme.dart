
import 'package:flutter/material.dart';

const kGreen = Color(0xFF2B6A2F);
const kBg = Color(0xFFF7F9F7);
const kBannerBg = Color(0xFFDDEEDD);
const kChipBg = Color(0xFFEFF1EF);
const kPillBg = Color(0xFFEAEDEA);
const kTextDark = Color(0xFF1A1C1A);
const kTextMuted = Color(0xFF5F665F);

ThemeData buildAppTheme() => ThemeData(
      useMaterial3: true,
      colorSchemeSeed: kGreen,
      scaffoldBackgroundColor: kBg,
    );
