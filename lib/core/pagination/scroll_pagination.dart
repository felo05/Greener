import 'package:material_ui/material_ui.dart';

/// Distance from the bottom (in logical pixels) at which the next page loads.
const double kPaginationTriggerExtent = 300;

/// True when [controller] is within [kPaginationTriggerExtent] of the end, or
/// when the content is too short to scroll at all (so the next page must be
/// requested without waiting for a scroll event).
bool shouldLoadNextPage(ScrollController controller) {
  if (!controller.hasClients) return false;
  final position = controller.position;
  if (!position.hasContentDimensions) return false;
  return position.maxScrollExtent - position.pixels <= kPaginationTriggerExtent;
}
