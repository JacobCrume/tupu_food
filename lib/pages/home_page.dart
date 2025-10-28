import 'dart:convert';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_arc_text/flutter_arc_text.dart';
import 'package:http/http.dart' as http;
import 'package:material_shapes/material_shapes.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:tupu_food/optimized_wrap.dart';
import 'package:tupu_food/settings.dart';
import 'package:tupu_food/api.dart';
import 'package:tupu_food/pages/login.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _initialized = false;
  bool _hasError = false;
  late List<Meal> menu;

  final ScrollController _scrollController = ScrollController();
  double _parallaxOffset = 0.0;

  void _onScroll() {
    setState(() {
      _parallaxOffset = _scrollController.hasClients
          ? _scrollController.offset * 0.2
          : 0.0;
    });
  }

  void init() async {
    menu = await getMenu(date: DateTime.now(), cookie: Settings().cookie ?? '');
    if (menu.isEmpty) {
      setState(() {
        _hasError = true;
      });
      return;
    }
    setState(() {
      _initialized = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    init();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(child: Text('Error fetching menu'));
    }
    if (!_initialized) {
      return const Center(child: CircularProgressIndicator(year2023: false));
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          controller: _scrollController,
          child: SafeArea(
            child: Column(
              children: [
                Stack(
                  children: [
                    // Slight parallax using the scroll controller offset multiplier
                    Center(
                      child: HeroItem(
                        meal: menu
                            .firstWhere((meal) => meal.type == MealType.dinner)
                            .type,
                        dishName: menu
                            .firstWhere((meal) => meal.type == MealType.dinner)
                            .dishes
                            .first
                            .name,
                        onPressed: () {},
                      ),
                    ),
                    // Floating action / avatar on top of the hero
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton.filledTonal(
                        onPressed: () {},
                        icon: Icon(
                          Symbols.account_circle_filled_rounded,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          opticalSize: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      spacing: 12,
                      children: [
                        ...menu.map((meal) {
                          return MiniMealCard(
                            meal: meal.type,
                            dishNames: meal.dishes
                                .map((dish) => dish.name)
                                .toList(),
                            onPressed: widget.onPressed,
                          );
                        }),
                        FilledButton(
                          onPressed: () {
                            Settings().qrCode = null;
                            Settings().cookie = null;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WelcomePage(),
                              ),
                            );
                          },
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HeroItem extends StatefulWidget {
  const HeroItem({
    super.key,
    required this.meal,
    required this.dishName,
    required this.onPressed,
  });

  final VoidCallback onPressed;
  final MealType meal;
  final String dishName;

  @override
  State<HeroItem> createState() => _HeroItemState();
}

class _HeroItemState extends State<HeroItem> {
  String? imageUrl;

  void getImageUrl(String mealName) async {
    final response = await http.get(
      Uri.parse(
        'https://unsplash.com/napi/search/photos?page=1&per_page=20&plus=none&query=$mealName',
      ),
    );
    if (response.statusCode == 200) {
      setState(() {
        imageUrl = jsonDecode(response.body)['results'][0]['urls']['regular'];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getImageUrl(widget.dishName);
  }

  @override
  Widget build(BuildContext context) {
    return imageUrl != null
        ? Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: 300,
              height: 300,
              child: Stack(
                children: [
                  Center(
                    child: SizedBox(
                      width: 260,
                      height: 260,
                      child: ClipPath(
                        clipper: ShapeBorderClipper(
                          shape: MaterialShapeBorder(
                            shape: MaterialShapes.clover8Leaf,
                          ),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  SizedBox.expand(
                    child: ArcText(
                      radius: 130,
                      text: "Tonight's Dinner",
                      textStyle: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                      startAngleAlignment: StartAngleAlignment.center,
                      placement: Placement.outside,
                      direction: Direction.clockwise,
                    ),
                  ),
                  SizedBox.expand(
                    child: ArcText(
                      radius: 130,
                      startAngle: pi,
                      text: 'Butter Chicken',
                      textStyle: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      startAngleAlignment: StartAngleAlignment.center,
                      placement: Placement.outside,
                      direction: Direction.counterClockwise,
                    ),
                  ),
                ],
              ),
            ),
          )
        : const SizedBox();
  }
}

class MiniMealCard extends StatelessWidget {
  const MiniMealCard({
    super.key,
    required this.meal,
    required this.dishNames,
    required this.onPressed,
  });

  final VoidCallback onPressed;
  final MealType meal;
  final List<String> dishNames;

  @override
  Widget build(BuildContext context) {
    late IconData mealIcon;
    late IconData dishIcon;
    switch (meal) {
      case MealType.breakfast:
        mealIcon = Symbols.breakfast_dining;
        dishIcon = Symbols.egg_alt;
        break;
      case MealType.lunch:
        mealIcon = Symbols.lunch_dining;
        dishIcon = Symbols.local_pizza;
        break;
      case MealType.dinner:
        mealIcon = Symbols.dinner_dining;
        dishIcon = Symbols.ramen_dining;
        break;
      case MealType.brunch:
        mealIcon = Symbols.brunch_dining;
        dishIcon = Symbols.bakery_dining;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 16.0,
              top: 4,
              bottom: 4,
              right: 8,
            ),
            child: Row(
              spacing: 12,
              children: [
                Icon(
                  mealIcon,
                  color: Theme.of(context).colorScheme.onSurface,
                  opticalSize: 24,
                ),
                Expanded(
                  child: Text(
                    meal.name.capitalize(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onPressed,
                  icon: const Icon(Symbols.chevron_right, opticalSize: 24),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
            child: OptimizedWrap(
              spacing: 8,
              runSpacing: 8,
              children: dishNames.map((dishName) {
                return DishChip(
                  dishName: dishName,
                  icon: Icon(
                    dishIcon,
                    opticalSize: 24,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class DishChip extends StatelessWidget {
  const DishChip({super.key, required this.dishName, required this.icon});

  final Icon icon;
  final String dishName;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // icon,
                // const SizedBox(width: 8),
                Text(
                  dishName,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
