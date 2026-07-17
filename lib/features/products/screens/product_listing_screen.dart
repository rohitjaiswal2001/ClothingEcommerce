import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';

import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/cart_icon_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lafetch_wordmark.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/storm_background.dart';
import '../providers/product_provider.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid_shimmer.dart';

class ProductListingScreen extends StatelessWidget {
  const ProductListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StormBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          centerTitle: false,
          title: const Padding(
            padding: EdgeInsets.only(left: 8),
            child: LaFetchWordmark(height: 28),
          ),
          actions: const <Widget>[CartIconButton()],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Consumer<ProductProvider>(
                builder: (BuildContext context, ProductProvider provider, _) {
                  if (provider.status == LoadStatus.failure) {
                    return ErrorView(
                      message: provider.errorMessage,
                      onRetry: provider.loadProducts,
                    );
                  }

                  // Show full loading view only on initial load when categories are empty
                  if (provider.categories.isEmpty && provider.status == LoadStatus.loading) {
                    return const _LoadingView();
                  }

                  if (provider.status == LoadStatus.initial) {
                    return const _LoadingView();
                  }

                  return _CatalogueView(provider: provider);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _PlpHeader(),
        SizedBox(height: 16),
        Expanded(child: ProductGridShimmer()),
      ],
    );
  }
}

class _CatalogueView extends StatelessWidget {
  const _CatalogueView({required this.provider});

  final ProductProvider provider;

  @override
  Widget build(BuildContext context) {
    final bool isLoading = provider.status == LoadStatus.loading;

    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.surface,
      onRefresh: provider.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (!isLoading &&
              scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 250) {
            provider.loadMore();
          }
          return false;
        },
        child: AnimationLimiter(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              const SliverToBoxAdapter(child: _PlpHeader()),
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyCategoryBarDelegate(
                  child: CategoryFilterBar(
                    categories: provider.categories,
                    selectedCategory: provider.selectedCategory,
                    onSelected: provider.selectCategory,
                    categoryCounts: provider.categoryCounts,
                    totalCount: provider.totalProductCount,
                  ),
                ),
              ),
              if (isLoading)
                const SliverProductGridShimmer()
              else if (provider.products.isEmpty)
                const SliverFillRemaining(
                  key: ValueKey<String>('empty_state'),
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Nothing here yet',
                    subtitle:
                        'No products found in this category. Try another filter.',
                  ),
                )
              else
                SliverPadding(
                  key: ValueKey<String?>(provider.selectedCategory),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisExtent: 300,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) =>
                          AnimationConfiguration.staggeredGrid(
                            position: index,
                            columnCount: 2,
                            duration: const Duration(milliseconds: 375),
                            child: ScaleAnimation(
                              scale: 0.94,
                              child: FadeInAnimation(
                                child: ProductCard(
                                  product: provider.products[index],
                                ),
                              ),
                            ),
                          ),
                      childCount: provider.products.length,
                    ),
                  ),
                ),
              if (!isLoading && provider.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 32, top: 8),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StickyCategoryBarDelegate extends SliverPersistentHeaderDelegate {
  _StickyCategoryBarDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 62.0;

  @override
  double get maxExtent => 62.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: child,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyCategoryBarDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}

class _PlpHeader extends StatelessWidget {
  const _PlpHeader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SectionHeader(
        title: 'Shop the',
        accent: 'Drop',
        subtitle: 'Discover handpicked pieces from the store',
      ),
    );
  }
}
