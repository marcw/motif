# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class Trail
      include Enumerable

      #: Array[Crumb]
      attr_reader :crumbs

      #: -> void
      def initialize
        @crumbs = [] #: Array[Crumb]
      end

      #: (String | Segment, ?String?, ?String?) -> void
      def push(text_or_segment, href = nil, icon = nil)
        if text_or_segment.respond_to?(:to_crumbs)
          @crumbs.concat(text_or_segment.to_crumbs)
        else
          @crumbs.push(Crumb.new(text: text_or_segment, href: href, icon: icon))
        end
      end

      #: -> Crumb?
      def pop
        @crumbs.pop
      end

      def each(&block)
        @crumbs.each(&block)
      end

      #: -> Integer
      def size
        @crumbs.size
      end

      #: -> bool
      def any?
        @crumbs.any?
      end

      #: -> bool
      def empty?
        @crumbs.empty?
      end

      #: -> Crumb?
      def last
        @crumbs.last
      end

      #: (Integer) -> Crumb?
      def [](index)
        @crumbs[index]
      end
    end
  end
end
