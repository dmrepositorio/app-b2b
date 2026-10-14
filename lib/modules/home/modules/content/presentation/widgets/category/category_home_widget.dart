import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/category/category_item_widget.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/utils/title_component.dart';
import 'package:contentful_api/core/enum/display_category.dart';
import 'package:contentful_api/modules/content/data/models/category_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class CategoryHomeWidget extends StatelessWidget {
  final String? title;
  final DisplayCategory? display;
  final List<CategoryItemModel> itemsCategory;
  const CategoryHomeWidget({
    super.key,
    required this.title,
    this.display = DisplayCategory.VERTICAL,
    required this.itemsCategory,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeContentCubit>();
    return BlocBuilder<HomeContentCubit, HomeContentState>(
      builder: (context, state) {
        return Column(
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TitleComponents(title: title!),
              ),
            _buildCategoriesItems(cubit),
            if (display == DisplayCategory.VERTICAL &&
                cubit.listCategoryFromContentFul > 8)
              GestureDetector(
                onTap: () => cubit.toggleSeeMoreCategories(),
                child: Center(
                  child: Text(
                    cubit.seeMoreCategory ? 'Ver menos' : 'Ver mais',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 18),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCategoriesItems(HomeContentCubit cubit) {
    switch (display ?? DisplayCategory.VERTICAL) {
      case DisplayCategory.HORIZONTAL:
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
          ),
          child: SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              separatorBuilder: (context, index) => const Gap(18),
              itemCount: itemsCategory.length,
              itemBuilder: (context, index) {
                return Row(
                  children: [
                    if (index == 0) const Gap(18),
                    CategoryItemWidget(
                      categoryItem: itemsCategory[index],
                    ),
                    if (index == itemsCategory.length - 1) const Gap(18),
                  ],
                );
              },
            ),
          ),
        );
      case DisplayCategory.VERTICAL:
        return Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                primary: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.69,
                ),
                shrinkWrap: true,
                padding: const EdgeInsets.all(10),
                itemCount: cubit.listCategoryLength,
                itemBuilder: (context, index) => CategoryItemWidget(
                  categoryItem: itemsCategory[index],
                ),
              ),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
