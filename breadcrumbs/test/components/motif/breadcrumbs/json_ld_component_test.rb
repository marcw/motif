# typed: false
# frozen_string_literal: true

require "test_helper"

class Motif::Breadcrumbs::JsonLdComponentTest < ActiveSupport::TestCase
  private def build_trail(*items)
    trail = Motif::Breadcrumbs::Trail.new
    items.each { |text, href| trail.push(text, href) }
    trail
  end

  test "renders a script tag with application/ld+json type" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    assert_selector 'script[type="application/ld+json"]', visible: :all
  end

  test "includes schema.org context and BreadcrumbList type" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = JSON.parse(page.find('script[type="application/ld+json"]', visible: :all).text(:all))

    assert_equal "https://schema.org", json["@context"]
    assert_equal "BreadcrumbList", json["@type"]
  end

  test "numbers positions starting at 1" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = JSON.parse(page.find('script[type="application/ld+json"]', visible: :all).text(:all))
    positions = json["itemListElement"].map { |item| item["position"] }

    assert_equal [ 1, 2 ], positions
  end

  test "builds absolute URLs from base_url and href" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = JSON.parse(page.find('script[type="application/ld+json"]', visible: :all).text(:all))

    assert_equal "https://example.com/", json["itemListElement"][0]["item"]
    assert_equal "https://example.com/posts", json["itemListElement"][1]["item"]
  end

  test "uses current_url when crumb has no href" do
    trail = build_trail([ "Home", "/" ], [ "Current Page", nil ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = JSON.parse(page.find('script[type="application/ld+json"]', visible: :all).text(:all))

    assert_equal "https://example.com/posts/hello", json["itemListElement"][1]["item"]
  end

  test "does not render when trail has 1 or fewer crumbs" do
    trail = build_trail([ "Home", "/" ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    assert_empty page.text
  end

  test "strips trailing slash from base_url" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(Motif::Breadcrumbs::JsonLdComponent.new(trail: trail, base_url: "https://example.com/", current_url: "https://example.com/posts/hello"))

    json = JSON.parse(page.find('script[type="application/ld+json"]', visible: :all).text(:all))

    assert_equal "https://example.com/", json["itemListElement"][0]["item"]
  end
end
