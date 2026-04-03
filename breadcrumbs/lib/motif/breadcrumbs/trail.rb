# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class Trail
      extend T::Sig
      include Enumerable

      sig { returns(T::Array[Crumb]) }
      attr_reader :crumbs

      sig { void }
      def initialize
        @crumbs = T.let([], T::Array[Crumb])
      end

      sig { params(text_or_segment: T.any(String, Segment), href: T.nilable(String), icon: T.nilable(String)).void }
      def push(text_or_segment, href = nil, icon = nil)
        if text_or_segment.respond_to?(:to_crumbs)
          @crumbs.concat(text_or_segment.to_crumbs)
        else
          @crumbs.push(Crumb.new(text: text_or_segment, href: href, icon: icon))
        end
      end

      sig { returns(T.nilable(Crumb)) }
      def pop
        @crumbs.pop
      end

      def each(&block)
        @crumbs.each(&block)
      end

      sig { returns(Integer) }
      def size
        @crumbs.size
      end

      sig { returns(T::Boolean) }
      def any?
        @crumbs.any?
      end

      sig { returns(T::Boolean) }
      def empty?
        @crumbs.empty?
      end

      sig { returns(T.nilable(Crumb)) }
      def last
        @crumbs.last
      end

      sig { params(index: Integer).returns(T.nilable(Crumb)) }
      def [](index)
        @crumbs[index]
      end
    end
  end
end
