# typed: false
# frozen_string_literal: true

require "test_helper"

class Motif::Breadcrumbs::CrumbComponentTest < ActiveSupport::TestCase
  test "renders a link when href is present" do
    render_inline(Motif::Breadcrumbs::CrumbComponent.new(text: "Home", href: "/"))

    assert_selector 'a[href="/"]', text: "Home"
  end

  test "renders a span when href is nil" do
    render_inline(Motif::Breadcrumbs::CrumbComponent.new(text: "Current Page"))

    assert_selector "span", text: "Current Page"
    assert_no_selector "a"
  end

  test "adds aria-current when current is true" do
    render_inline(Motif::Breadcrumbs::CrumbComponent.new(text: "Current", current: true))

    assert_selector 'li[aria-current="page"]'
  end

  test "does not add aria-current when current is false" do
    render_inline(Motif::Breadcrumbs::CrumbComponent.new(text: "Home", href: "/"))

    assert_no_selector "[aria-current]"
  end

  test "renders icon slot when provided" do
    render_inline(Motif::Breadcrumbs::CrumbComponent.new(text: "Home", href: "/")) do |c|
      c.with_icon { "<svg>icon</svg>".html_safe }
    end

    assert_selector "svg", text: "icon"
  end

  test "does not render icon when slot is not provided" do
    render_inline(Motif::Breadcrumbs::CrumbComponent.new(text: "Home", href: "/"))

    assert_no_selector "svg"
  end
end
