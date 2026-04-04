# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class CrumbComponent < ViewComponent::Base
      renders_one :icon

      #: (text: String, ?href: String?, ?icon: String?, ?current: bool, ?icon_renderer: ^(String) -> String | nil, ?link_class: String?) -> void
      def initialize(text:, href: nil, icon: nil, current: false, icon_renderer: nil, link_class: nil)
        @text = text
        @href = href
        @icon = icon
        @current = current
        @icon_renderer = icon_renderer
        @link_class = link_class
      end

      #: -> String?
      def rendered_icon
        return unless @icon.present? && @icon_renderer

        @icon_renderer.call(@icon)
      end
    end
  end
end
