class RecipeAnalyzer
  def initialize(recipe)
    @recipe = recipe
  end

  def complexity_score
    base_score = case @recipe.difficulty
                 when 'easy' then 1
                 when 'medium' then 2
                 when 'hard' then 3
                 when 'expert' then 4
                 else 0
                 end

    ingredient_factor = (@recipe.ingredient_count * 0.1).round(2)
    time_factor = (@recipe.total_time / 60.0).round(2)

    (base_score + ingredient_factor + time_factor).round(2)
  end

  def time_category
    return 'quick' if @recipe.total_time < 30
    return 'medium' if @recipe.total_time < 120
    return 'long' if @recipe.total_time < 360

    'very_long'
  end

  def ingredient_categories
    @recipe.ingredients.group_by(&:category)
  end

  def suitable_for_batch_cooking?
    @recipe.total_time > 180 && @recipe.ingredient_count > 5
  end

  def estimated_portions
    case @recipe.stock.stock_type
    when 'chicken', 'beef'
      @recipe.total_time > 240 ? 8 : 4
    when 'vegetable'
      6
    when 'seafood'
      4
    else
      5
    end
  end
end
