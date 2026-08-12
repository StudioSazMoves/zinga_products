// lib/features/recipes/domain/validators/recipe_validator.dart

import '../models/recipe_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart';

/// Enterprise Business Logic Validator for Manufacturing Recipes and Formulas.
class RecipeValidator {
  const RecipeValidator._();

  static void validate(RecipeModel recipe) {
    final List<String> errors = [];

    if (recipe.recipeId.trim().isEmpty) {
      errors.add('Recipe ID cannot be empty.');
    }

    if (recipe.recipeCode.trim().isEmpty) {
      errors.add('Recipe Code is required for manufacturing traceability.');
    }

    if (recipe.recipeName.trim().isEmpty) {
      errors.add('Recipe Name is required.');
    }

    if (recipe.productId.trim().isEmpty) {
      errors.add('Associated Product ID is required.');
    }

    if (recipe.formula.ingredients.isEmpty) {
      errors.add('Recipe formula must contain at least one ingredient.');
    }

    for (final ingredient in recipe.formula.ingredients) {
      if (ingredient.ingredientName.trim().isEmpty) {
        errors.add('Ingredient name is missing.');
      }
      if (ingredient.requiredQuantity <= 0) {
        errors.add('Required quantity for ingredient "${ingredient.ingredientName}" must be greater than zero.');
      }
    }

    if (recipe.steps.isEmpty) {
      errors.add('Recipe must contain at least one manufacturing process step.');
    }

    for (final step in recipe.steps) {
      if (step.stepTitle.trim().isEmpty) {
        errors.add('Step title is missing for step number ${step.stepNumber}.');
      }
      if (step.instructions.trim().isEmpty) {
        errors.add('Instructions are required for step "${step.stepTitle}".');
      }
    }

    if (recipe.estimatedYieldQuantity <= 0) {
      errors.add('Estimated yield quantity must be greater than zero.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Recipe validation failed.',
        details: errors,
      );
    }
  }
}