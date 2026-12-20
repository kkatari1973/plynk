class ReviewsController < ApplicationController
  before_action :set_review, only: [ :show, :edit, :update, :destroy ]
  before_action :require_review_owner, only: [ :edit, :update, :destroy ]

  def index
    @reviews = Review.visible_to(Current.user)
                     .includes(:user, item: :category)
                     .newest_first
  end

  def show
    unless @review.readable_by?(Current.user)
      head :forbidden
    end
  end

  def new
    @review = Review.new
    @categories = Category.active
    @selected_category = Category.find_by(slug: params[:category])
  end

  def book_search
    query = params[:q].to_s.strip
    results = OpenLibrary.search(query)
    render json: results
  end

  def movie_search
    query = params[:q].to_s.strip
    results = Tmdb.search(query)
    render json: results
  end

  def movie_details
    result = Tmdb.details(params[:id])

    if result
      render json: result
    else
      head :not_found
    end
  end

  def restaurant_search
    results = OpenStreetMap.search(
      name: params[:name],
      city: params[:city],
      postal_code: params[:postal_code],
      country: params[:country]
    )

    render json: results
  end

  def create
    @review = Review.new(review_params.except(
      :category_id,
      :item_title,
      :item_creator,
      :item_description,
      :item_url,
      :item_external_id,
      :item_external_source,
      :item_release_year,
      :item_address,
      :item_cuisine,
      :item_phone
    ))

    @review.user = Current.user
    @categories = Category.active

    category = Category.active.find_by(id: review_params[:category_id])

    unless category
      @review.errors.add(:base, "Please choose an active category.")
      @selected_category = nil
      return render :new, status: :unprocessable_entity
    end

    item = Item.find_or_initialize_by(
      category: category,
      title: review_params[:item_title].to_s.strip
    )

    item.assign_attributes(
      creator: review_params[:item_creator],
      description: review_params[:item_description],
      url: review_params[:item_url],
      external_id: review_params[:item_external_id],
      external_source: review_params[:item_external_source],
      release_year: review_params[:item_release_year],
      address: review_params[:item_address],
      cuisine: review_params[:item_cuisine],
      phone: review_params[:item_phone]
    )

    @selected_category = category

    ActiveRecord::Base.transaction do
      item.save!
      @review.item = item
      @review.save!
    end

    redirect_to category_path(category.slug),
                notice: "Your recommendation has been added!"

  rescue ActiveRecord::RecordInvalid => error
    @review.errors.add(:base, error.record.errors.full_messages.to_sentence)
    render :new, status: :unprocessable_entity
  end

  def edit
    @categories = Category.active
  end

  def update
    if @review.update(review_params.except(
      :category_id,
      :item_title,
      :item_creator,
      :item_description,
      :item_url,
      :item_external_id,
      :item_external_source,
      :item_release_year
    ))
      redirect_to review_path(@review),
                  notice: "Review updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @review.destroy
    redirect_to root_path, notice: "Review deleted."
  end

  private

  def set_review
    @review = Review.visible_to(Current.user).find(params[:id])
  end

  def require_review_owner
    return if @review.user_id == Current.user.id

    head :forbidden
  end

  def review_params
    params.require(:recommendation).permit(
      :category_id,
      :item_title,
      :item_creator,
      :item_description,
      :item_url,
      :item_external_id,
      :item_external_source,
      :item_release_year,
      :item_address,
      :item_cuisine,
      :item_phone,
      :rating,
      :body
    )
  end
end
