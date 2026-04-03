# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class NavigationComponent < ViewComponent::Base
      extend T::Sig

      sig do
        params(
          trail: Trail,
          html_class: String,
          aria_current_on_last: T::Boolean,
          min_crumbs: Integer
        ).void
      end
      def initialize(trail:, html_class: "breadcrumbs text-sm", aria_current_on_last: true, min_crumbs: 2)
        @trail = trail
        @html_class = html_class
        @aria_current_on_last = aria_current_on_last
        @min_crumbs = min_crumbs
      end

      sig { returns(T::Boolean) }
      def render?
        @trail.size >= @min_crumbs
      end
    end
  end
end
