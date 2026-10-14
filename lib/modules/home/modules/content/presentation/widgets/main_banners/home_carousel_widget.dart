import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/banner_carousel_widget.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/extra_info_banner_widget.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/title_component.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_image_carousel.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:contentful_api/core/enum/banner_size.dart';
import 'package:contentful_api/core/enum/size_banner.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:contentful_api/modules/content/data/models/banner_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class _ParametersCarouselBuild {
  final String? title;
  final SizeBanners? sizeBanners;
  final BannerSize bannerSize;
  final List<BannerModel> listBanners;
  final bool itsAloneBanner;
  final bool autoPlay;

  _ParametersCarouselBuild({
    this.title,
    this.sizeBanners,
    required this.bannerSize,
    required this.listBanners,
    this.itsAloneBanner = false,
    this.autoPlay = false,
  });
}

class HomeCarouselWidget extends StatelessWidget {
  final String? title;
  final SizeBanners? sizeCarousel;
  final BannerSize bannerSize;
  final List<BannerModel> listBanners;
  final bool autoPlay;

  const HomeCarouselWidget({
    super.key,
    required this.title,
    required this.sizeCarousel,
    required this.listBanners,
    required this.bannerSize,
    required this.autoPlay,
  });

  @override
  Widget build(BuildContext context) {
    final params = _ParametersCarouselBuild(
      bannerSize: bannerSize,
      listBanners: listBanners,
      itsAloneBanner: itsAloneBanner,
      sizeBanners: sizeCarousel,
      title: title,
      autoPlay: autoPlay,
    );

    switch (sizeCarousel) {
      case SizeBanners.G:
        return _BuildSizeGCarouselWidget(parameters: params);
      case SizeBanners.M:
        return _BuildSizeMCarouselWidget(parameters: params);
      case SizeBanners.M2:
        return _BuildSizeM2CarouselWidget(parameters: params);
      case SizeBanners.P:
        return _BuildSizePCarouselWidget(parameters: params);
      case SizeBanners.P2:
        return _BuildSizeP2CarouselWidget(parameters: params);
      default:
        return const SizedBox.shrink();
    }
  }

  bool get itsAloneBanner => listBanners.length == 1;
}

class _BuildSizeGCarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuild parameters;

  const _BuildSizeGCarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    int indexCarousel = 0;
    final sliderController = CarouselSliderController();
    final cubit = context.read<HomeContentCubit>();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(title: parameters.title!),
          CarouselSlider(
            carouselController: sliderController,
            options: CarouselOptions(
              aspectRatio: parameters.bannerSize.imgAspectRatio,
              enlargeCenterPage: true,
              autoPlay: parameters.autoPlay,
              autoPlayInterval: const Duration(seconds: 8),
              enableInfiniteScroll: !parameters.itsAloneBanner,
              viewportFraction: 1.0,
              onPageChanged: (index, reason) => {
                indexCarousel = cubit.onPageChangedCarousel(index),
              },
            ),
            items: parameters.listBanners.map((banner) {
              return BannerCarouselWidget(
                banner: banner,
              );
            }).toList(),
          ),
          if (!parameters.itsAloneBanner)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: BlocBuilder<HomeContentCubit, HomeContentState>(
                builder: (context, state) {
                  return ImageCarouselIndicator(
                    itemIndex: indexCarousel,
                    length: parameters.listBanners.length,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _BuildSizeMCarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuild parameters;

  const _BuildSizeMCarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    int indexCarousel = 0;
    final sliderController = CarouselSliderController();
    final cubit = context.read<HomeContentCubit>();
    double heightSizeExtraInfoM = 230;
    const double widthSizeExtraInfoM = 105;

    if (isRemoveExtentSize()) {
      heightSizeExtraInfoM = 40;
    }

    final double imgAspectRatio =
        (widthSizeExtraInfoM + parameters.bannerSize.imgWidth) /
            (heightSizeExtraInfoM + parameters.bannerSize.imgHeight);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(title: parameters.title!),
          CarouselSlider(
            carouselController: sliderController,
            options: CarouselOptions(
              aspectRatio: imgAspectRatio,
              viewportFraction: 0.89,
              autoPlay: parameters.autoPlay,
              autoPlayInterval: const Duration(seconds: 8),
              enableInfiniteScroll: !parameters.itsAloneBanner,
              onPageChanged: (index, reason) => {
                indexCarousel = cubit.onPageChangedCarousel(index),
              },
            ),
            items: parameters.listBanners.map((banner) {
              Widget? extraInfos;

              extraInfos = ExtraInfoBannerWidget(
                title: banner.titleExtraInfo,
                description: banner.descriptionExtraInfo,
                titleButton: banner.titleButton,
                redirect: RedirectModel(
                  destination: banner.destination,
                  destinationValue: banner.destinationValue,
                ),
              );

              return BannerCarouselWidget(
                banner: banner,
                borderRadius: true,
                extraInfos: extraInfos,
                margin: 8,
                customShimmer: BaseShimmer(
                  height: parameters.bannerSize.imgHeight,
                  width: parameters.bannerSize.imgWidth,
                  borderRadius: 16,
                ),
              );
            }).toList(),
          ),
          if (!parameters.itsAloneBanner)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: BlocBuilder<HomeContentCubit, HomeContentState>(
                builder: (context, state) {
                  return ImageCarouselIndicator(
                    itemIndex: indexCarousel,
                    length: parameters.listBanners.length,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  bool isRemoveExtentSize() {
    bool removeExtentSize = false;

    for (final banner in parameters.listBanners) {
      if (!banner.extraInfoIsEmpty) {
        removeExtentSize = false;
        break;
      } else {
        removeExtentSize = true;
      }
    }

    return removeExtentSize;
  }
}

class _BuildSizeM2CarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuild parameters;

  const _BuildSizeM2CarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    int indexCarousel = 0;
    final sliderController = CarouselSliderController();
    final cubit = context.read<HomeContentCubit>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(title: parameters.title!),
          CarouselSlider(
            carouselController: sliderController,
            options: CarouselOptions(
              aspectRatio: parameters.bannerSize.imgAspectRatio,
              viewportFraction: 1,
              autoPlay: parameters.autoPlay,
              autoPlayInterval: const Duration(seconds: 8),
              enableInfiniteScroll: !parameters.itsAloneBanner,
              enlargeCenterPage: true,
              onPageChanged: (index, reason) => {
                indexCarousel = cubit.onPageChangedCarousel(index),
              },
            ),
            items: parameters.listBanners.map((banner) {
              return BannerCarouselWidget(
                banner: banner,
                borderRadius: true,
                customShimmer: BaseShimmer(
                  height: parameters.bannerSize.imgHeight,
                  width: parameters.bannerSize.imgWidth,
                  borderRadius: 16,
                ),
              );
            }).toList(),
          ),
          if (!parameters.itsAloneBanner)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: BlocBuilder<HomeContentCubit, HomeContentState>(
                builder: (context, state) {
                  return ImageCarouselIndicator(
                    itemIndex: indexCarousel,
                    length: parameters.listBanners.length,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _BuildSizePCarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuild parameters;

  const _BuildSizePCarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    int indexCarousel = 0;
    final sliderController = CarouselSliderController();
    final cubit = context.read<HomeContentCubit>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(title: parameters.title!),
          CarouselSlider.builder(
              carouselController: sliderController,
              options: CarouselOptions(
                aspectRatio: parameters.bannerSize.imgAspectRatio * 2,
                enlargeCenterPage: false,
                viewportFraction: 0.92,
                autoPlay: parameters.autoPlay,
                autoPlayInterval: const Duration(seconds: 8),
                enableInfiniteScroll: !parameters.itsAloneBanner,
                onPageChanged: (index, reason) => {
                  indexCarousel = cubit.onPageChangedCarousel(index),
                },
              ),
              itemCount: (parameters.listBanners.length / 2).round(),
              itemBuilder: (context, index, realIndex) {
                final int first = index * 2;
                final int second = first + 1;

                return Row(
                  children: [first, second].map((idx) {
                    return Expanded(
                      child: BannerCarouselWidget(
                        banner: parameters.listBanners[idx],
                        borderRadius: true,
                        bannerSize: parameters.bannerSize,
                        boxDecoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                          ),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(16),
                          ),
                        ),
                        margin: 10,
                      ),
                    );
                  }).toList(),
                );
              }),
          if (!parameters.itsAloneBanner)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: BlocBuilder<HomeContentCubit, HomeContentState>(
                builder: (context, state) {
                  return ImageCarouselIndicator(
                    itemIndex: indexCarousel,
                    length: parameters.listBanners
                        .getRange(
                          0,
                          (parameters.listBanners.length /
                                  parameters.bannerSize.bannersPerSlide)
                              .round(),
                        )
                        .length,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _BuildSizeP2CarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuild parameters;

  const _BuildSizeP2CarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    int indexCarousel = 0;
    final sliderController = CarouselSliderController();
    final cubit = context.read<HomeContentCubit>();

    const double hightSizeExtraInfoM = 24;
    const double widthSizeExtraInfoM = 0;

    final double imgAspectRatio =
        (widthSizeExtraInfoM + parameters.bannerSize.imgWidth) /
            (hightSizeExtraInfoM + parameters.bannerSize.imgHeight);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(title: parameters.title!),
          CarouselSlider(
            carouselController: sliderController,
            options: CarouselOptions(
              aspectRatio: imgAspectRatio,
              viewportFraction: 0.89,
              autoPlay: parameters.autoPlay,
              autoPlayInterval: const Duration(seconds: 8),
              enableInfiniteScroll: !parameters.itsAloneBanner,
              onPageChanged: (index, reason) => {
                indexCarousel = cubit.onPageChangedCarousel(index),
              },
            ),
            items: parameters.listBanners.map((banner) {
              Widget? extraInfos;

              if (banner.availableExtraTitle) {
                extraInfos = ExtraInfoBannerWidget(
                  title: banner.titleExtraInfo!,
                );
              }

              return BannerCarouselWidget(
                banner: banner,
                borderRadius: true,
                extraInfos: extraInfos,
                bannerSize: parameters.bannerSize,
                customShimmer: BaseShimmer(
                  height: parameters.bannerSize.imgHeight,
                  width: parameters.bannerSize.imgWidth,
                  borderRadius: 16,
                ),
              );
            }).toList(),
          ),
          if (!parameters.itsAloneBanner)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: BlocBuilder<HomeContentCubit, HomeContentState>(
                builder: (context, state) {
                  return ImageCarouselIndicator(
                    itemIndex: indexCarousel,
                    length: parameters.listBanners.length,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
