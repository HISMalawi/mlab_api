# frozen_string_literal: true

module Api
  module V1
    class MailLogsController < ApplicationController
      skip_before_action :authorize_request, only: :delivery_status
      before_action :authorize_nlims_callback, only: :delivery_status

      def delivery_status
        mail_log = MailLog.find(params[:id])
        status = params[:status].to_s

        unless %w[sent failed].include?(status)
          return render json: { error: 'status must be sent or failed' }, status: :unprocessable_entity
        end

        unless mail_log.status == 'queued'
          return render json: { error: "Cannot update a #{mail_log.status} mail log" }, status: :unprocessable_entity
        end

        delivered_at = Time.iso8601(params.require(:delivered_at))
        attributes = { status: }

        if status == 'sent'
          attributes.merge!(sent_at: delivered_at, error_message: nil)
        else
          attributes.merge!(failed_at: delivered_at, error_message: params[:error_message])
        end

        mail_log.update!(attributes)
        render json: mail_log, status: :ok
      rescue ArgumentError
        render json: { error: 'delivered_at must be a valid ISO-8601 timestamp' }, status: :unprocessable_entity
      end

      def retry_delivery
        mail_log = MailLog.find(params[:id])
        Nlims::ExpiredStockWriteOffNotificationService.retry(mail_log)

        render json: mail_log, status: :ok
      end

      private

      def authorize_nlims_callback
        expected_token = nlims_config['callback_token'].to_s
        supplied_token = request.headers['token'].to_s

        return if expected_token.present? &&
                  supplied_token.bytesize == expected_token.bytesize &&
                  ActiveSupport::SecurityUtils.secure_compare(supplied_token, expected_token)

        render json: { error: 'Invalid or missing NLIMS token' }, status: :unauthorized
      end

      def nlims_config
        @nlims_config ||= YAML.load_file(Rails.root.join('config/application.yml')).fetch('nlims_service')
      end
    end
  end
end