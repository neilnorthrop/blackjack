class HomeController < ApplicationController
  def index
    render :index
  end

  def random_name
    name = Faker::Name.first_name

    render json: name
  end
end
