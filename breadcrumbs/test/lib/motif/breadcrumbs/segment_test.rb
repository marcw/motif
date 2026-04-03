# typed: false
# frozen_string_literal: true

require "test_helper"

class Motif::Breadcrumbs::SegmentTest < ActiveSupport::TestCase
  test "cannot be instantiated directly" do
    error = assert_raises(RuntimeError) { Motif::Breadcrumbs::Segment.new }
    assert_match(/abstract/, error.message)
  end

  test "returns an array of Crumb structs" do
    segment_class = Class.new(Motif::Breadcrumbs::Segment) do
      def initialize(name:)
        @name = name
      end

      def to_crumbs
        [ crumb("Section", "/section"), crumb(@name, "/section/#{@name.downcase}") ]
      end
    end

    crumbs = segment_class.new(name: "Details").to_crumbs

    assert_equal 2, crumbs.size
    crumbs.each { |c| assert_kind_of Motif::Breadcrumbs::Crumb, c }
  end

  test "builds crumbs with the factory method" do
    segment_class = Class.new(Motif::Breadcrumbs::Segment) do
      def initialize(name:)
        @name = name
      end

      def to_crumbs
        [ crumb("Section", "/section"), crumb(@name, "/section/#{@name.downcase}") ]
      end
    end

    crumbs = segment_class.new(name: "Details").to_crumbs

    assert_equal "Section", crumbs.first.text
    assert_equal "/section", crumbs.first.href
    assert_equal "Details", crumbs.last.text
  end

  test "supports icon in the crumb factory" do
    segment_class = Class.new(Motif::Breadcrumbs::Segment) {
      def to_crumbs
        [ crumb("Home", "/", "home") ]
      end
    }

    assert_equal "home", segment_class.new.to_crumbs.first.icon
  end
end
