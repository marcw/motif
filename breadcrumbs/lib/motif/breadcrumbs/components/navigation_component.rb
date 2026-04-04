# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class NavigationComponent < ViewComponent::Base
      #: (
      #|   trail: Trail,
      #|   ?html_class: String,
      #|   ?aria_current_on_last: bool,
      #|   ?min_crumbs: Integer,
      #|   ?icon_renderer: ^(String) -> String | nil,
      #|   ?link_class: String?
      #| ) -> void
      def initialize(trail:, html_class: "breadcrumbs text-sm", aria_current_on_last: true, min_crumbs: 2, icon_renderer: nil, link_class: nil)
        @trail = trail
        @html_class = html_class
        @aria_current_on_last = aria_current_on_last
        @min_crumbs = min_crumbs
        @icon_renderer = icon_renderer
        @link_class = link_class
      end

      #: -> bool
      def render?
        @trail.size >= @min_crumbs
      end
    end
  end
end
