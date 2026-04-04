# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class CrumbComponent < ViewComponent::Base
      renders_one :icon

      #: (text: String, ?href: String?, ?icon: String?, ?current: bool) -> void
      def initialize(text:, href: nil, icon: nil, current: false)
        @text = text
        @href = href
        @icon = icon
        @current = current
      end
    end
  end
end
