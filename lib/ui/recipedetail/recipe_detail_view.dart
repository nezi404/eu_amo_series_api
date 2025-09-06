import 'package:app4_receitas/di/service_locator.dart';
import 'package:app4_receitas/ui/recipedetail/recipe_detail_view_model.dart';
import 'package:app4_receitas/ui/widgets/recipe_row_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class RecipeDetailView extends StatefulWidget {
  const RecipeDetailView({super.key, required this.id});

  final String id;

  @override
  State<RecipeDetailView> createState() => _RecipeDetailViewState();
}

class _RecipeDetailViewState extends State<RecipeDetailView> with SingleTickerProviderStateMixin{

  final viewModel = getIt<RecipeDetailViewModel>();

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    )
    ..addStatusListener((listener) {
      if(listener == AnimationStatus.completed) {
        _animationController.reverse();
      }
    });

    // tween trabalha com valores entre 50 e 200 em double
    _animation = CurvedAnimation(parent: _animationController, curve: Curves.bounceIn)
    ..addStatusListener((listener) {
      if(listener == AnimationStatus.completed) {
        _animationController.reverse();
      }
    });

    _animation.addListener(() => setState(() {}));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.loadRecipe(widget.id);
    });    
  }
    @override
    void dispose() {
      _animationController.dispose();
      super.dispose();
    }


  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
      if(viewModel.isLoading){
        return Center(
          child: SizedBox(
            height: 96,
            width: 96,
            child: CircularProgressIndicator(strokeWidth: 12),
          ),
        );
      }

      if (viewModel.errorMessage! != '') {
        return Center(
          child: Container(
            padding: EdgeInsets.all(32),
            child: Column(
              spacing: 32,
              children: [
                Text(
                  'Erro: ${viewModel.errorMessage}',
                  style: TextStyle(fontSize: 24),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.go('/');
                  },
                  child: Text('VOLTAR ⬅️'),
                ),
              ],
            ),
          ),
        );
      }

    final recipe = viewModel.recipe!;
      return Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                Image.network(
                    recipe.image!,
                    height: 400,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) =>
                        loadingProgress == null
                        ? child
                        : Center(
                            child: CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                    errorBuilder: (context, child, stackTrace) => Container(
                      height: 400,
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.primary,
                      child: Icon(Icons.error),
                    ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(recipe.name),
                      Row(mainAxisAlignment : MainAxisAlignment.center,
                        children: [
                          ElevatedButton(onPressed: () => context.go('/'),
                          child: Text("VOLTAR ⬅️"),
                          ),
                          Obx(() {
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: animation, 
                                  child: child,
                                  );
                              },
                              child: ElevatedButton(
                                key: ValueKey<bool>(viewModel.isFavorite),
                                onPressed: () {  
                                  viewModel.toggleFavorite();
                                  _animationController.forward();
                                  },
                                  child: Text(viewModel.isFavorite
                                  ? "DESFAVORITAR 💔"
                                  : "FAVORITAR ❤️")
                              ),
                            );
                          }),
                      ],),
                      const SizedBox(height: 16,),
                      RecipesRowDetails(recipe: recipe),
                      const SizedBox(height: 16),
                      recipe.ingredients.isNotEmpty 
                      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                      
                        Text("Ingredientes:"),
                        const SizedBox(height: 8,),
                        Text(recipe.ingredients.join('\n'))
                      ],)
                      : Text("Nenhum ingrediente listado"),
                      const SizedBox(height: 16),
                      recipe.instructions.isNotEmpty 
                      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text("Instrução:"),
                        const SizedBox(height: 8,),
                        Text(recipe.ingredients.join('\n'))
                      ],)
                      : Text("Nenhuma instrução encontrada para essa receita!"),
                    ],)
                ),
          ],
        ),
        ),
        Positioned.fill(child: Center(
                  child: FadeTransition(
                    opacity: _animation, 
                    child: ScaleTransition(
                      scale: Tween(begin: 0.0, end: 1.0).animate(_animation),
                      child: Obx(() {return Icon(viewModel.isFavorite 
                      ? Icons.favorite 
                      : Icons.heart_broken,
                      color: viewModel.isFavorite ? Colors.amber : Colors.grey,
                      size: 200,
                    );}
                  )),
                  ),
                ),
              ),
        ]
      );
    });
  }
  
}