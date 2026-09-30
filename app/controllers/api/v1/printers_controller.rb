module Api
  module V1
    class PrintersController < ApplicationController
      before_action :set_printer, only: [:show, :update, :destroy]
    
      def index
        @printers = Printer.all
        if params[:printer_type].present?
          if params[:printer_type] == 'thermal'
            @printers = @printers.where(printer_type: %w[thermal_80mm thermal_110mm])
          elsif params[:printer_type] == 'laser'
            @printers = @printers.where(printer_type: 'laser')
          else
            @printers = @printers.where(printer_type: params[:printer_type])
          end
        end
        @printers = @printers.where(location: params[:location]) if params[:location].present?
        render json: @printers
      end
      
      def show
        render json: @printer
      end
    
def create
    @printer = Printer.unscoped.find_or_create_by!(name: printer_params[:name])
    @printer.update(voided: 0, voided_reason: nil, **printer_params.to_h)
    render json: @printer, status: :created
  end
    
      def update
        @printer.update!(printer_params)
        render json: @printer
      end
    
      def destroy
        @printer.void(params.require(:voided_reason))
        render json: {message: MessageService::RECORD_DELETED}
      end
    
      private
    
      def set_printer
        @printer = Printer.find(params[:id])
      end

      def printer_params
        params.permit(
          :name, 
          :description, 
          :printer_type,
          :paper_width,
          :is_adhesive,
          :ip_address,
          :port,
          :location,
          :voided_reason
        )
      end
    end
  end
end
