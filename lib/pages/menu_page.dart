import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:http/http.dart' as http;
import 'package:tupu_food/api.dart';
import 'package:tupu_food/pages/error_page.dart';
import 'package:tupu_food/settings.dart';
import 'package:tupu_food/pages/home_page.dart';
import 'package:tupu_food/pages/login.dart';
import 'package:tupu_food/optimized_wrap.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  DateTime selectedDate = DateTime.now();
  bool _initialized = false;
  bool _hasError = false;
  String _errorMessage = 'Error fetching menu';
  late List<Meal> menu;

  void fetchMenu() async {
    try {
      menu = await getMenu(date: selectedDate, cookie: Settings().cookie ?? '');
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
      return;
    }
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
    fetchMenu();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return ErrorPage(message: _errorMessage);
    }
    if (!_initialized) {
      return const Center(
        child: CircularProgressIndicator(year2023: false),
      );
    }
    String humanReadableDate = '';
    switch (selectedDate.weekday) {
      case 1:
        humanReadableDate = 'Monday';
        break;
      case 2:
        humanReadableDate = 'Tuesday';
        break;
      case 3:
        humanReadableDate = 'Wednesday';
        break;
      case 4:
        humanReadableDate = 'Thursday';
        break;
      case 5:
        humanReadableDate = 'Friday';
        break;
      case 6:
        humanReadableDate = 'Saturday';
        break;
      case 7:
        humanReadableDate = 'Sunday';
        break;
    }
    switch (selectedDate.month) {
      case 1:
        humanReadableDate += ', January';
        break;
      case 2:
        humanReadableDate += ', February';
        break;
      case 3:
        humanReadableDate += ', March';
        break;
      case 4:
        humanReadableDate += ', April';
        break;
      case 5:
        humanReadableDate += ', May';
        break;
      case 6:
        humanReadableDate += ', June';
        break;
      case 7:
        humanReadableDate += ', July';
        break;
      case 8:
        humanReadableDate += ', August';
        break;
      case 9:
        humanReadableDate += ', September';
        break;
      case 10:
        humanReadableDate += ', October';
        break;
      case 11:
        humanReadableDate += ', November';
        break;
      case 12:
        humanReadableDate += ', December';
        break;
    }
    humanReadableDate += ' ${selectedDate.day}';

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () {
                    showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: selectedDate,
                    ).then((value) {
                      if (value != null) {
                        setState(() {
                          selectedDate = value;
                          _initialized = false;
                          fetchMenu();
                        });
                      }
                    });
                  },
                  label: Text(humanReadableDate),
                  icon: const Icon(Symbols.calendar_month, opticalSize: 24),
                ),
                ...menu.map(
                  (meal) {
                    return MealCard(
                      meal: meal.type,
                      dishNamesAndDescriptions: meal.dishes
                        .where((dish) => dish.type != DishType.side)
                        .map((dish) => (dish.name, dish.description))
                        .toList(),
                      sides: meal.dishes
                          .where((dish) => dish.type == DishType.side)
                          .map((dish) => dish.name)
                          .toList(),
                      onPressed: () {
                        // Handle card press
                      },
                    );
                  },
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MealCard extends StatefulWidget {
  const MealCard({
    super.key,
    required this.meal,
    required this.dishNamesAndDescriptions,
    required this.sides,
    required this.onPressed,
  });

  final MealType meal;
  final List<(String, String)> dishNamesAndDescriptions;
  final List<String> sides;
  final VoidCallback onPressed;

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    late IconData mealIcon;
    switch (widget.meal) {
      case MealType.breakfast:
        mealIcon = Symbols.breakfast_dining;
        break;
      case MealType.lunch:
        mealIcon = Symbols.lunch_dining;
        break;
      case MealType.dinner:
        mealIcon = Symbols.dinner_dining;
        break;
      case MealType.brunch:
        mealIcon = Symbols.brunch_dining;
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
                    widget.meal.name.capitalize(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  icon: AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(Symbols.arrow_drop_down, opticalSize: 24),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.dishNamesAndDescriptions
                  .map(
                    (dishName) => DishCard(
                      dishName: dishName.$1,
                      dishDescription: dishName.$2,
                    ),
                  )
                  .toList(),
            ),
          ),
          // Sides section with animation
          AnimatedCrossFade(
            sizeCurve: Curves.easeInOut,
            firstChild: const SizedBox.shrink(),
            secondChild: widget.sides.isNotEmpty
                ? _buildSidesSection(context)
                : const SizedBox.shrink(),
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildSidesSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 16, right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              "Sides:",
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1,
            ),
          ),
          OptimizedWrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.sides.map((side) => _buildSideChip(side, context)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSideChip(String side, BuildContext context) {
    return DishChip(dishName: side, icon: Icon(
      Symbols.cookie,
      opticalSize: 24,
      color: Theme.of(context).colorScheme.onSecondaryContainer,
    ));
  }
}

class DishCard extends StatefulWidget {
  const DishCard({
    super.key,
    required this.dishName,
    required this.dishDescription,
  });

  final String dishName;
  final String dishDescription;

  @override
  State<DishCard> createState() => _DishCardState();
}

class _DishCardState extends State<DishCard> {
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
    return SizedBox(
      height: 72,
      child: Stack(
        children: [
          imageUrl != null
              ? Positioned.fill(
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.surfaceContainerHigh.withAlpha(230),
                      BlendMode.srcATop,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        placeholder: (context, url) => Container(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHigh,
                        ),
                        imageUrl: imageUrl!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 8.0,
                    bottom: 8.0,
                    left: 16.0,
                    right: 12.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      Text(
                        widget.dishName,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.dishDescription,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Symbols.star, opticalSize: 24),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ],
      ),
    );
  }
}
