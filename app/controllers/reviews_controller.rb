class ReviewsController < ApplicationController
  before_action :set_stock
  before_action :set_review, only: [ :show ]

  def index
    @reviews = @stock.reviews.includes(:stock)
  end

  def show
  end

  def new
    @review = @stock.reviews.build
  end

  def create
    @review = @stock.reviews.build(review_params)

    if @review.save
      redirect_to [ @stock, @review ], notice: "Review was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_stock
    @stock = Stock.find(params[:stock_id])
  end

  def set_review
    @review = @stock.reviews.find(params[:id])
  end

  def review_params
    params.require(:review).permit(:rating, :comment, :reviewer_name)
  end
end
