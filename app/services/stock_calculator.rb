class StockCalculator
  def initialize(stock)
    @stock = stock
  end

  def days_of_supply(daily_usage)
    return 0 if daily_usage <= 0
    (@stock.quantity / daily_usage).floor
  end

  def reorder_point(lead_time_days, daily_usage, safety_stock = 5)
    (lead_time_days * daily_usage) + safety_stock
  end

  def value_assessment
    return "worthless" if @stock.quantity == 0
    return "low_value" if @stock.quantity < 10
    return "medium_value" if @stock.quantity < 50
    "high_value"
  end

  def cost_per_unit(total_cost)
    return 0 if @stock.quantity == 0
    total_cost / @stock.quantity
  end

  def expiration_risk_level
    expired_count = @stock.expired_batches.count
    total_count = @stock.stock_batches.count

    return "no_risk" if total_count == 0

    risk_percentage = (expired_count.to_f / total_count) * 100

    return "low_risk" if risk_percentage < 10
    return "medium_risk" if risk_percentage < 30
    "high_risk"
  end
end
