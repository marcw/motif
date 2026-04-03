# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class CrumbComponent < ViewComponent::Base
      extend T::Sig

      renders_one :icon

      sig { params(text: String, href: T.nilable(String), icon: T.nilable(String), current: T::Boolean).void }
      def initialize(text:, href: nil, icon: nil, current: false)
        @text = text
        @href = href
        @icon = icon
        @current = current
      end
    end
  end
end
