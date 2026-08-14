import 'package:freezed_annotation/freezed_annotation.dart';

part 'content_segment.freezed.dart';

@freezed
sealed class ContentSegment with _$ContentSegment {
  const factory ContentSegment.text({
    required String text,
  }) = TextSegment;

  const factory ContentSegment.image({
    required String url,
    required String altText,
  }) = ImageSegment;

  const factory ContentSegment.link({
    required String url,
    required String text,
  }) = LinkSegment;
}
