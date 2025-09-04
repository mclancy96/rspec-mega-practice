class StocksController < ApplicationController
  before_action :set_stock, only: %i[show edit update destroy low_stock_alert]

  def index
    @stocks = Stock.all
    @stocks = @stocks.by_type(params[:type]) if params[:type].present?
    @stocks = @stocks.where('name LIKE ?', "%#{params[:search]}%") if params[:search].present?

    case params[:sort]
    when 'name'
      @stocks = @stocks.order(:name)
    when 'type'
      @stocks = @stocks.order(:stock_type)
    when 'quantity'
      @stocks = @stocks.order(:quantity)
    end
  end

  def show
    @reviews = @stock.reviews.includes(:stock)
  end

  def new
    @stock = Stock.new
  end

  def create
    @stock = Stock.new(stock_params)

    if @stock.save
      redirect_to @stock, notice: 'Stock was successfully created.'
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @stock.update(stock_params)
      redirect_to @stock, notice: 'Stock was successfully updated.'
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @stock.destroy
    redirect_to stocks_url, notice: 'Stock was successfully deleted.'
  end

  def search
    @stocks = Stock.where('name ILIKE ?', "%#{params[:q]}%")
    render :index
  end

  def low_stock
    @stocks = Stock.low_stock
    render :index
  end

  def low_stock_alert
    if @stock.low_stock?
      render json: { alert: true, message: "#{@stock.name} is running low!" }
    else
      render json: { alert: false, message: "#{@stock.name} stock levels are fine" }
    end
  end

  private

  def set_stock
    @stock = Stock.find(params[:id])
  end

  def stock_params
    params.require(:stock).permit(:name, :stock_type, :description, :quantity, :unit, :created_by_id)
  end
end
