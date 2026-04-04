# typed: strict
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class Segment
      #: -> void
      def initialize
        raise "#{self.class} is abstract and cannot be instantiated directly" if instance_of?(Segment)
      end

      #: -> Array[Crumb]
      def to_crumbs
        raise NotImplementedError
      end

      private

      #: (String, ?String?, ?String?) -> Crumb
      def crumb(text, href = nil, icon = nil)
        Crumb.new(text: text, href: href, icon: icon)
      end
    end
  end
end
