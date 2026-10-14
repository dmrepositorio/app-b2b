enum BannerSize {
  small,
  medium,
  large;

  double get imgHeight => 180;
  double get imgWidth => double.infinity;
  double get imgAspectRatio => 16 / 9;
  int get bannersPerSlide => 1;
}

enum BannerSizeWeb {
  small,
  medium,
  large;

  double get imgHeight => 220;
  double get imgWidth => double.infinity;
  double get imgAspectRatio => 16 / 9;
  int get bannersPerSlide => 1;
}
