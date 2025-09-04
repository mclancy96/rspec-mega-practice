class KitchenManager
  def initialize(kitchen, user = nil)
    @kitchen = kitchen
    @user = user
  end

  def utilization_percentage
    return 0 if @kitchen.capacity == 0

    ((@kitchen.total_stock_quantity.to_f / @kitchen.capacity) * 100).round(2)
  end

  def can_accommodate?(additional_quantity)
    (@kitchen.total_stock_quantity + additional_quantity) <= @kitchen.capacity
  end

  def space_available
    [@kitchen.capacity - @kitchen.total_stock_quantity, 0].max
  end

  def efficiency_rating
    utilization = utilization_percentage

    return 'underutilized' if utilization < 50
    return 'optimal' if utilization >= 50 && utilization <= 80
    return 'near_capacity' if utilization > 80 && utilization <= 100

    'over_capacity'
  end

  def expired_stock_percentage
    total_batches = @kitchen.stock_batches.count
    return 0 if total_batches == 0

    expired_batches = @kitchen.expired_stock_count
    ((expired_batches.to_f / total_batches) * 100).round(2)
  end

  def requires_attention?
    efficiency_rating == 'over_capacity' || expired_stock_percentage > 10
  end

  def stock_turnover_rate(period_days = 30)
    recent_batches = @kitchen.stock_batches
                             .where('production_date >= ?', period_days.days.ago)
                             .count

    return 0 if @kitchen.stock_batches.count == 0

    (recent_batches.to_f / @kitchen.stock_batches.count).round(2)
  end
end
