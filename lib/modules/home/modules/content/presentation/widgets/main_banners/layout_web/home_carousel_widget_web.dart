import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/positioned_pagination_carousel.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/extra_info_banner_widget.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/layout_web/banner_carousel_widget_web.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/layout_web/extra_info_banner_widget_web.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/title_component.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_image_carousel.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:contentful_api/core/enum/banner_size.dart';
import 'package:contentful_api/core/enum/size_banner.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:contentful_api/modules/content/data/models/banner_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class _ParametersCarouselBuildWeb {
  final String? title;
  final SizeBanners? sizeBanners;
  final BannerSizeWeb bannerSize;
  final List<BannerModel> listBanners;
  final bool itsAloneBanner;
  final bool autoPlay;

  _ParametersCarouselBuildWeb({
    this.title,
    this.sizeBanners,
    required this.bannerSize,
    required this.listBanners,
    this.itsAloneBanner = false,
    this.autoPlay = false,
  });
}

class HomeCarouselWidgetWeb extends StatelessWidget {
  final String? title;
  final SizeBanners? sizeCarousel;
  final BannerSizeWeb bannerSize;
  final List<BannerModel> listBanners;
  final bool autoPlay;

  const HomeCarouselWidgetWeb({
    super.key,
    required this.title,
    required this.sizeCarousel,
    required this.listBanners,
    required this.bannerSize,
    required this.autoPlay,
  });

  @override
  Widget build(BuildContext context) {
    final params = _ParametersCarouselBuildWeb(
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
  final _ParametersCarouselBuildWeb parameters;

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
            TitleComponents(
              title: parameters.title!,
              fontSize: 25,
              titleAlign: MainAxisAlignment.center,
            ),
          SizedBox(
            width: 1434,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CarouselSlider(
                  carouselController: sliderController,
                  options: CarouselOptions(
                    enlargeFactor: 1.0,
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
                    return BannerCarouselWidgetWeb(
                      banner: banner,
                    );
                  }).toList(),
                ),
                if (!parameters.itsAloneBanner)
                  PositionedPaginationCarousel(
                    typePaginationCarousel: TypePaginationCarousel.left,
                    onTap: sliderController.previousPage,
                  ),
                if (!parameters.itsAloneBanner)
                  PositionedPaginationCarousel(
                    typePaginationCarousel: TypePaginationCarousel.right,
                    onTap: sliderController.nextPage,
                  ),
              ],
            ),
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
  final _ParametersCarouselBuildWeb parameters;

  const _BuildSizeMCarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    int extentSize = 145;

    if (isRemoveExtentSize()) {
      extentSize = 20;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(
              title: parameters.title!,
              fontSize: 25,
              titleAlign: MainAxisAlignment.center,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
            ),
            child: SizedBox(
              height: parameters.bannerSize.imgHeight + extentSize,
              child: BlocProvider(
                create: (context) => PaginationCarouselCubit(context: context),
                child: BlocBuilder<PaginationCarouselCubit,
                    PaginationCarouselState>(builder: (context, state) {
                  final cubit = context.read<PaginationCarouselCubit>();
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      ListView.separated(
                        scrollDirection: Axis.horizontal,
                        controller: cubit.scrollController,
                        shrinkWrap: true,
                        itemCount: parameters.listBanners.length,
                        separatorBuilder: (context, index) => const Gap(16),
                        itemBuilder: (context, index) {
                          Widget? extraInfos;
                          final banner = parameters.listBanners[index];
                          extraInfos = ExtraInfoBannerWidgetWeb(
                            title: banner.titleExtraInfo,
                            description: banner.descriptionExtraInfo,
                            titleButton: banner.titleButton,
                            redirect: RedirectModel(
                              destination: banner.destination,
                              destinationValue: banner.destinationValue,
                            ),
                            width: parameters.bannerSize.imgWidth,
                          );

                          return _GapStardAndEndList(
                            bannerCarouselWidgetWeb: BannerCarouselWidgetWeb(
                              banner: banner,
                              borderRadius: true,
                              bannerSize: parameters.bannerSize,
                              extraInfos: extraInfos,
                              customShimmer: BaseShimmer(
                                height: parameters.bannerSize.imgHeight,
                                width: parameters.bannerSize.imgWidth,
                                borderRadius: 16,
                              ),
                            ),
                            index: index,
                            length: parameters.listBanners.length,
                          );
                        },
                      ),
                      if (cubit.isNextPageVisible)
                        PositionedPaginationCarousel(
                          typePaginationCarousel: TypePaginationCarousel.right,
                          onLongPress: () => cubit.onLongPressToMove(
                            typeMove: TypeMove.toRight,
                          ),
                          onTap: () => cubit.onTapJumpScroll(
                            context: context,
                          ),
                        ),
                      if (cubit.isPreviusPageVisible)
                        PositionedPaginationCarousel(
                          typePaginationCarousel: TypePaginationCarousel.left,
                          onLongPress: () => cubit.onLongPressToMove(
                            typeMove: TypeMove.toLeft,
                          ),
                          onTap: () => cubit.onTapJumpScroll(
                            context: context,
                            nextPage: false,
                          ),
                        ),
                    ],
                  );
                }),
              ),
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
  final _ParametersCarouselBuildWeb parameters;

  const _BuildSizeM2CarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(
              title: parameters.title!,
              fontSize: 25,
              titleAlign: MainAxisAlignment.center,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
            ),
            child: SizedBox(
              height: parameters.bannerSize.imgHeight,
              child: BlocProvider(
                create: (context) => PaginationCarouselCubit(context: context),
                child: BlocBuilder<PaginationCarouselCubit,
                    PaginationCarouselState>(
                  builder: (context, state) {
                    final cubit = context.read<PaginationCarouselCubit>();

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        ListView.separated(
                          controller: cubit.scrollController,
                          itemCount: parameters.listBanners.length,
                          separatorBuilder: (context, index) => const Gap(12),
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return _GapStardAndEndList(
                              bannerCarouselWidgetWeb: BannerCarouselWidgetWeb(
                                banner: parameters.listBanners[index],
                                borderRadius: true,
                                bannerSize: parameters.bannerSize,
                                fit: BoxFit.fill,
                                customShimmer: BaseShimmer(
                                  height: parameters.bannerSize.imgHeight,
                                  width: parameters.bannerSize.imgWidth,
                                  borderRadius: 16,
                                ),
                              ),
                              index: index,
                              length: parameters.listBanners.length,
                            );
                          },
                        ),
                        if (cubit.isNextPageVisible)
                          PositionedPaginationCarousel(
                            typePaginationCarousel:
                                TypePaginationCarousel.right,
                            onLongPress: () => cubit.onLongPressToMove(
                              typeMove: TypeMove.toRight,
                            ),
                            onTap: () => cubit.onTapJumpScroll(
                              context: context,
                            ),
                          ),
                        if (cubit.isPreviusPageVisible)
                          PositionedPaginationCarousel(
                            typePaginationCarousel: TypePaginationCarousel.left,
                            onLongPress: () => cubit.onLongPressToMove(
                              typeMove: TypeMove.toLeft,
                            ),
                            onTap: () => cubit.onTapJumpScroll(
                              context: context,
                              nextPage: false,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildSizePCarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuildWeb parameters;

  const _BuildSizePCarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(
              title: parameters.title!,
              fontSize: 25,
              titleAlign: MainAxisAlignment.center,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
            ),
            child: SizedBox(
              height: parameters.bannerSize.imgHeight,
              child: BlocProvider(
                create: (context) => PaginationCarouselCubit(context: context),
                child: BlocBuilder<PaginationCarouselCubit,
                    PaginationCarouselState>(builder: (context, state) {
                  final cubit = context.read<PaginationCarouselCubit>();
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      ListView.separated(
                        scrollDirection: Axis.horizontal,
                        controller: cubit.scrollController,
                        shrinkWrap: true,
                        itemCount: parameters.listBanners.length,
                        separatorBuilder: (context, index) => const Gap(12),
                        itemBuilder: (context, index) {
                          return _GapStardAndEndList(
                            bannerCarouselWidgetWeb: BannerCarouselWidgetWeb(
                              banner: parameters.listBanners[index],
                              borderRadius: true,
                              bannerSize: parameters.bannerSize,
                              fit: BoxFit.fill,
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
                              margin: 4,
                              customShimmer: BaseShimmer(
                                height: parameters.bannerSize.imgHeight,
                                width: parameters.bannerSize.imgWidth,
                                borderRadius: 16,
                              ),
                            ),
                            index: index,
                            length: parameters.listBanners.length,
                          );
                        },
                      ),
                      if (cubit.isNextPageVisible)
                        PositionedPaginationCarousel(
                          typePaginationCarousel: TypePaginationCarousel.right,
                          onLongPress: () => cubit.onLongPressToMove(
                            typeMove: TypeMove.toRight,
                          ),
                          onTap: () => cubit.onTapJumpScroll(context: context),
                        ),
                      if (cubit.isPreviusPageVisible)
                        PositionedPaginationCarousel(
                          typePaginationCarousel: TypePaginationCarousel.left,
                          onLongPress: () => cubit.onLongPressToMove(
                            typeMove: TypeMove.toLeft,
                          ),
                          onTap: () => cubit.onTapJumpScroll(
                            context: context,
                            nextPage: false,
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildSizeP2CarouselWidget extends StatelessWidget {
  final _ParametersCarouselBuildWeb parameters;

  const _BuildSizeP2CarouselWidget({
    required this.parameters,
  });

  @override
  Widget build(BuildContext context) {
    const double extentSize = 33;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          if (parameters.title != null)
            TitleComponents(
              title: parameters.title!,
              fontSize: 25,
              titleAlign: MainAxisAlignment.center,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
            ),
            child: SizedBox(
              height: parameters.bannerSize.imgHeight + extentSize,
              child: BlocProvider(
                create: (context) {
                  return PaginationCarouselCubit(context: context);
                },
                child: BlocBuilder<PaginationCarouselCubit,
                    PaginationCarouselState>(
                  builder: (context, state) {
                    final cubit = context.read<PaginationCarouselCubit>();
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        ListView.separated(
                          scrollDirection: Axis.horizontal,
                          controller: cubit.scrollController,
                          shrinkWrap: true,
                          itemCount: parameters.listBanners.length,
                          separatorBuilder: (context, index) => const Gap(12),
                          itemBuilder: (context, index) {
                            final banner = parameters.listBanners[index];
                            Widget? extraInfos;

                            if (banner.availableExtraTitle) {
                              extraInfos = ExtraInfoBannerWidget(
                                title: banner.titleExtraInfo!,
                              );
                            }
                            return _GapStardAndEndList(
                                bannerCarouselWidgetWeb:
                                    BannerCarouselWidgetWeb(
                                  banner: banner,
                                  borderRadius: true,
                                  extraInfos: extraInfos,
                                  bannerSize: parameters.bannerSize,
                                  customShimmer: BaseShimmer(
                                    height: parameters.bannerSize.imgHeight,
                                    width: parameters.bannerSize.imgWidth,
                                    borderRadius: 16,
                                  ),
                                ),
                                index: index,
                                length: parameters.listBanners.length);
                          },
                        ),
                        if (cubit.isNextPageVisible)
                          PositionedPaginationCarousel(
                            typePaginationCarousel:
                                TypePaginationCarousel.right,
                            onLongPress: () => cubit.onLongPressToMove(
                              typeMove: TypeMove.toRight,
                            ),
                            onTap: () =>
                                cubit.onTapJumpScroll(context: context),
                          ),
                        if (cubit.isPreviusPageVisible)
                          PositionedPaginationCarousel(
                            typePaginationCarousel: TypePaginationCarousel.left,
                            onLongPress: () => cubit.onLongPressToMove(
                              typeMove: TypeMove.toLeft,
                            ),
                            onTap: () => cubit.onTapJumpScroll(
                              context: context,
                              nextPage: false,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GapStardAndEndList extends StatelessWidget {
  final BannerCarouselWidgetWeb bannerCarouselWidgetWeb;
  final int index;
  final int length;

  const _GapStardAndEndList({
    required this.bannerCarouselWidgetWeb,
    required this.index,
    required this.length,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index == 0) const Gap(18),
        bannerCarouselWidgetWeb,
        if (index == length - 1) const Gap(18),
      ],
    );
  }
}
