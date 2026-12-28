# frozen_string_literal: true

class SubmissionsFiltersController < ApplicationController
  ALLOWED_NAMES = %w[
    author
    folder
    completed_at
    status
    created_at
  ].freeze

  before_action do
    authorize!(:read, Submission)
  end

  def show
    return head :not_found unless ALLOWED_NAMES.include?(params[:name])

    render params[:name], layout: 'plain'
  end
end
