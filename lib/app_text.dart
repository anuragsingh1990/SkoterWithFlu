import 'package:flutter/material.dart';

/// A utility class providing common typography styles used across projects:
/// 1. Heading: 18sp, semibold weight (w600)
/// 2. SubHeading: 14sp, medium weight (w500)
/// 3. Label: 12sp, medium weight (w500)
/// 4. Other text: 12sp, normal/regular weight (w400)
class AppText {
  // 1. Heading: 18sp, semibold weight
  static Widget heading(
    String text, {
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    FontWeight? fontWeight,
  }) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: 18,
        fontWeight: fontWeight ?? FontWeight.w600,
        color: color,
      ),
    );
  }

  // 2. SubHeading: 14sp, medium weight
  static Widget subHeading(
    String text, {
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    FontWeight? fontWeight,
  }) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: 14,
        fontWeight: fontWeight ?? FontWeight.w500,
        color: color,
      ),
    );
  }

  // 3. Label: 12sp, medium weight
  static Widget label(
    String text, {
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    FontWeight? fontWeight,
  }) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: 12,
        fontWeight: fontWeight ?? FontWeight.w500,
        color: color,
      ),
    );
  }

  // 4. Other text: 12sp, normal weight
  static Widget other(
    String text, {
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    FontWeight? fontWeight,
  }) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: 12,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
      ),
    );
  }

  // Reusable TextStyle constants for direct use in TextStyle properties
  static const TextStyle headingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle subHeadingStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle labelStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle otherStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
}
