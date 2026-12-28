# frozen_string_literal: true

class SettingsController < ApplicationController
  before_action do
    authorize!(:read, :profile)
  end

  def index; end
end
