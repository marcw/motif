# typed: strict
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class Crumb
      #: String
      attr_reader :text

      #: String?
      attr_reader :href

      #: String?
      attr_reader :icon

      #: (text: String, ?href: String?, ?icon: String?) -> void
      def initialize(text:, href: nil, icon: nil)
        @text = text
        @href = href
        @icon = icon
      end
    end
  end
end
