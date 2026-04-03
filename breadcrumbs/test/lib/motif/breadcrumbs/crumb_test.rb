# typed: false
# frozen_string_literal: true

require "test_helper"

class Motif::Breadcrumbs::CrumbTest < ActiveSupport::TestCase
  test "creates a crumb with text, href, and icon" do
    crumb = Motif::Breadcrumbs::Crumb.new(text: "Home", href: "/", icon: "home")

    assert_equal "Home", crumb.text
    assert_equal "/", crumb.href
    assert_equal "home", crumb.icon
  end

  test "defaults href and icon to nil" do
    crumb = Motif::Breadcrumbs::Crumb.new(text: "Current Page")

    assert_nil crumb.href
    assert_nil crumb.icon
  end
end
