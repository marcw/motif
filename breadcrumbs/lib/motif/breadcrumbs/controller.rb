# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    module Controller
      extend ActiveSupport::Concern

      included do
        before_action :initialize_breadcrumbs
        helper_method :breadcrumbs
      end

      def initialize_breadcrumbs
        @breadcrumbs = Trail.new
      end

      def breadcrumbs
        @breadcrumbs
      end
    end
  end
end
