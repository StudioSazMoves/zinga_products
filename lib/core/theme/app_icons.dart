// lib/core/theme/app_icons.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Enterprise Iconography Dictionary
class AppIcons {
  const AppIcons._();

  // Navigation & Core
  static const IconData dashboard = CupertinoIcons.square_grid_2x2_fill;
  static const IconData settings = CupertinoIcons.settings;
  static const IconData inventory = Icons.inventory_2_outlined;
  static const IconData categories = CupertinoIcons.tags;

  // Actions
  static const IconData add = CupertinoIcons.add_circled_solid;
  static const IconData edit = CupertinoIcons.pencil_outline;
  static const IconData delete = CupertinoIcons.trash;
  static const IconData search = CupertinoIcons.search;
  static const IconData filter = Icons.filter_list_rounded;
  static const IconData sort = Icons.sort_rounded;

  // Status & Feedback
  static const IconData success = CupertinoIcons.checkmark_alt_circle_fill;
  static const IconData warning = CupertinoIcons.exclamationmark_triangle_fill;
  static const IconData error = CupertinoIcons.clear_fill;
  static const IconData info = CupertinoIcons.info_circle_fill;

  // Files & Media
  static const IconData image = CupertinoIcons.photo;
  static const IconData upload = CupertinoIcons.cloud_upload;
  static const IconData link = CupertinoIcons.link;
}