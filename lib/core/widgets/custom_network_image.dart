import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';

class CustomNetworkImage extends StatelessWidget {
  const CustomNetworkImage({
    super.key,
    this.height,
    required this.image,
    this.fit,
    this.width,
    this.semanticLabel,
  });
  final double? width;
  final double? height;
  final String image;
  final BoxFit? fit;

  /// Read by screen readers. Null: the image is decorative and skipped.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final picture = CachedNetworkImage(
      imageUrl: image,
      width: width ?? double.infinity,
      height: height?.h,
      fit: fit ?? BoxFit.contain,
      placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(
        color: Constants.brand600,
      )),
      errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.error)),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: picture)
        : Semantics(
            image: true, label: label, child: ExcludeSemantics(child: picture));
  }
}
