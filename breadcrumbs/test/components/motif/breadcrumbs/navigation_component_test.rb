# typed: false
# frozen_string_literal: true

require "test_helper"

class Motif::Breadcrumbs::NavigationComponentTest < ActiveSupport::TestCase
  private def build_trail(*items)
    trail = Motif::Breadcrumbs::Trail.new
    items.each { |text, href| trail.push(text, href) }
    trail
  end

  test "renders a nav element with aria-label" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail))

    assert_selector 'nav[aria-label="Breadcrumb"]'
  end

  test "renders a ul with li items" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail))

    assert_selector "nav > ul > li", count: 2
  end

  test "renders links for non-current crumbs" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail))

    assert_selector 'a[href="/"]', text: "Home"
  end

  test "renders the last crumb as span (not a link)" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail))

    assert_selector "li > span", text: "Posts"
    assert_no_selector 'a[href="/posts"]'
  end

  test "adds aria-current to the last crumb by default" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail))

    assert_selector 'li[aria-current="page"]', text: "Posts"
  end

  test "omits aria-current when aria_current_on_last is false" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail, aria_current_on_last: false))

    assert_no_selector "[aria-current]"
  end

  test "applies custom html_class" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail, html_class: "breadcrumbs text-xs mb-4"))

    assert_selector "nav.breadcrumbs.text-xs.mb-4"
  end

  test "does not render when trail has fewer crumbs than min_crumbs" do
    trail = build_trail([ "Home", "/" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail, min_crumbs: 2))

    assert_empty page.text
  end

  test "renders when trail meets min_crumbs threshold" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail, min_crumbs: 2))

    assert_selector "nav"
  end

  test "does not render an empty trail" do
    trail = Motif::Breadcrumbs::Trail.new
    render_inline(Motif::Breadcrumbs::NavigationComponent.new(trail: trail))

    assert_empty page.text
  end
end
