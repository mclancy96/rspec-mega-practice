class Api::V1::StocksController < ApplicationController
  before_action :set_stock, only: [ :show ]

  def index
    @stocks = Stock.all
    @stocks = @stocks.by_type(params[:type]) if params[:type].present?

    render json: @stocks.map { |stock| stock_json(stock) }
  end

  def show
    render json: stock_json(@stock)
  end

  def statistics
    stats = {
      total_stocks: Stock.count,
      total_quantity: Stock.sum(:quantity),
      low_stock_count: Stock.low_stock.count,
      stock_types: Stock.group(:stock_type).count,
      average_rating: Review.average(:rating)&.round(2) || 0
    }

    render json: stats
  end

  private

  def set_stock
    @stock = Stock.find(params[:id])
  end

  def stock_json(stock)
    {
      id: stock.id,
      name: stock.name,
      stock_type: stock.stock_type,
      description: stock.description,
      quantity: stock.quantity,
      unit: stock.unit,
      low_stock: stock.low_stock?,
      average_rating: stock.average_rating,
      created_at: stock.created_at
    }
  end
end
