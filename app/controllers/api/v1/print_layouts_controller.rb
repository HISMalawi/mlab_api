# frozen_string_literal: true

module Api
  module V1
    class PrintLayoutsController < ApplicationController
      before_action :set_print_layout, only: [:show, :update, :destroy]

      def index
        @print_layouts = PrintLayout.all
        render json: @print_layouts
      end

      def show
        render json: @print_layout
      end

      def create
        @print_layout = PrintLayout.new(print_layout_params)
        if @print_layout.save
          render json: @print_layout, status: :created
        else
          render json: @print_layout.errors, status: :unprocessable_entity
        end
      end

      def update
        if @print_layout.update(print_layout_params)
          render json: @print_layout
        else
          render json: @print_layout.errors, status: :unprocessable_entity
        end
      end

      def destroy
        @print_layout.void(params.require(:voided_reason))
        render json: { message: 'Print layout deleted successfully' }
      end

      private

      def set_print_layout
        @print_layout = PrintLayout.find(params[:id])
      end

      def print_layout_params
        params.require(:print_layout).permit(
          :name,
          :layout_type,
          :template_config,
          :target_test_type,
          :is_default
        )
      end
    end
  end
end