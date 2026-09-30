# frozen_string_literal: true

module Api
  module V1
    # Cross process controller Controller
    class PostCrossmatchProcessesController < ApplicationController
      def create
        post_crossmatch_process = PostCrossmatchProcessService.create_or_update_post_crossmatch_process(
          post_crossmatch_process_params
          )
        render json: post_crossmatch_process, status: :created
      end

      def pack_number_exist
        pack_number = params.require(:pack_number)
        alread_exist = PackNumberLog.pack_number_exist?(pack_number)
        render json: {
          pack_number_exist: alread_exist,
          next_suffix: PackNumberLog.next_pack_number_suffix(pack_number)
          }, status: :ok
      end

      private

      def post_crossmatch_process_params
        params.require(:post_crossmatch_process).permit(
          :facility_section_id,
          :test_id,
          :collected_by,
          :collection_date,
          :transfusion_outcome,
          :pack_number,
          :returned,
          :returned_by,
          :returned_date,
          :returned_reason
        )
      end
    end
  end
end
