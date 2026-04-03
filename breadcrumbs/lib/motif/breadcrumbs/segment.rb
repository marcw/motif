# typed: strict
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class Segment
      extend T::Sig
      extend T::Helpers
      abstract!

      sig { abstract.returns(T::Array[Crumb]) }
      def to_crumbs; end

      private

      sig { params(text: String, href: T.nilable(String), icon: T.nilable(String)).returns(Crumb) }
      def crumb(text, href = nil, icon = nil)
        Crumb.new(text: text, href: href, icon: icon)
      end
    end
  end
end
