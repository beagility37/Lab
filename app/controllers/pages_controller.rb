class PagesController < ApplicationController
  def home
    @current_time = Time.current
  end

  def about
  end

  def contact
  end
end
