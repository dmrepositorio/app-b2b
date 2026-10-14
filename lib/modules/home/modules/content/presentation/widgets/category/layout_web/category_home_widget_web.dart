import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/category/layout_web/category_item_widget_web.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/positioned_pagination_carousel.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/title_component.dart';
import 'package:contentful_api/modules/content/data/models/category_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class CategoryHomeWidgetWeb extends StatelessWidget {
  final String? title;
  final List<CategoryItemModel> itemsCategory;
  const CategoryHomeWidgetWeb({
    super.key,
    required this.title,
    required this.itemsCategory,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeContentCubit, HomeContentState>(
      builder: (context, state) {
        return Column(
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TitleComponents(
                  title: title!,
                  fontSize: 25,
                  titleAlign: MainAxisAlignment.center,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: SizedBox(
                height: 110,
                child: BlocProvider(
                  create: (context) =>
                      PaginationCarouselCubit(context: context),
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
                          physics: const ClampingScrollPhysics(),
                          separatorBuilder: (context, index) => const Gap(18),
                          itemCount: itemsCategory.length,
                          itemBuilder: (context, index) {
                            return Row(
                              children: [
                                if (index == 0) const Gap(18),
                                CategoryItemWidgetWeb(
                                  categoryItem: itemsCategory[index],
                                ),
                                if (index == itemsCategory.length - 1)
                                  const Gap(18),
                              ],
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
                            buttonSize: 35,
                            topPosition: 90 / 2,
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
                            topPosition: 90 / 2,
                            buttonSize: 35,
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
        );
      },
    );
  }
}
