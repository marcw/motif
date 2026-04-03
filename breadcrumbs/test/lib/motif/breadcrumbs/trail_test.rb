# typed: false
# frozen_string_literal: true

require "test_helper"

class Motif::Breadcrumbs::TrailTest < ActiveSupport::TestCase
  setup do
    @trail = Motif::Breadcrumbs::Trail.new
  end

  test "push adds a crumb with text and href" do
    @trail.push("Home", "/")

    assert_equal 1, @trail.size
    assert_equal "Home", @trail.last.text
    assert_equal "/", @trail.last.href
  end

  test "push adds a crumb with text only" do
    @trail.push("Current Page")

    assert_equal "Current Page", @trail.last.text
    assert_nil @trail.last.href
  end

  test "push adds a crumb with text, href, and icon" do
    @trail.push("Settings", "/settings", "gear")

    assert_equal "gear", @trail.last.icon
  end

  test "push expands a segment into multiple crumbs" do
    segment = Class.new(Motif::Breadcrumbs::Segment) do
      def to_crumbs
        [ crumb("Workspaces", "/workspaces"), crumb("My Workspace", "/workspaces/1") ]
      end
    end

    @trail.push(segment.new)

    assert_equal 2, @trail.size
    assert_equal "Workspaces", @trail.crumbs.first.text
    assert_equal "My Workspace", @trail.last.text
  end

  test "pop removes and returns the last crumb" do
    @trail.push("Home", "/")
    @trail.push("About", "/about")

    popped = @trail.pop

    assert_equal "About", popped.text
    assert_equal 1, @trail.size
  end

  test "pop returns nil when empty" do
    assert_nil @trail.pop
  end

  test "size returns 0 for a new trail" do
    assert_equal 0, @trail.size
  end

  test "size returns the number of crumbs" do
    @trail.push("Home", "/")
    @trail.push("About", "/about")

    assert_equal 2, @trail.size
  end

  test "any? returns false when empty" do
    refute @trail.any?
  end

  test "any? returns true when crumbs exist" do
    @trail.push("Home", "/")

    assert @trail.any?
  end

  test "empty? returns true when empty" do
    assert @trail.empty?
  end

  test "empty? returns false when crumbs exist" do
    @trail.push("Home", "/")

    refute @trail.empty?
  end

  test "last returns nil when empty" do
    assert_nil @trail.last
  end

  test "last returns the last crumb" do
    @trail.push("Home", "/")
    @trail.push("About", "/about")

    assert_equal "About", @trail.last.text
  end

  test "[] returns the crumb at the given index" do
    @trail.push("Home", "/")
    @trail.push("About", "/about")

    assert_equal "Home", @trail[0].text
    assert_equal "About", @trail[1].text
  end

  test "[] returns nil for out-of-bounds index" do
    assert_nil @trail[0]
  end

  test "each iterates over crumbs" do
    @trail.push("Home", "/")
    @trail.push("About", "/about")

    assert_equal [ "Home", "About" ], @trail.map(&:text)
  end

  test "crumbs returns the raw array" do
    @trail.push("Home", "/")

    assert_kind_of Array, @trail.crumbs
    assert_kind_of Motif::Breadcrumbs::Crumb, @trail.crumbs.first
  end
end
