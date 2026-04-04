# typed: false
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Motif::Breadcrumbs::JsonLdComponent, type: :component do
  def build_trail(*items)
    trail = Motif::Breadcrumbs::Trail.new
    items.each { |text, href| trail.push(text, href) }
    trail
  end

  def parsed_json_ld
    JSON.parse(page.find('script[type="application/ld+json"]', visible: :all).text(:all))
  end

  it "renders a script tag with application/ld+json type" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    expect(page).to have_css('script[type="application/ld+json"]', visible: :all)
  end

  it "includes schema.org context and BreadcrumbList type" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = parsed_json_ld

    expect(json["@context"]).to eq("https://schema.org")
    expect(json["@type"]).to eq("BreadcrumbList")
  end

  it "numbers positions starting at 1" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    positions = parsed_json_ld["itemListElement"].map { |item| item["position"] }

    expect(positions).to eq([ 1, 2 ])
  end

  it "builds absolute URLs from base_url and href" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = parsed_json_ld

    expect(json["itemListElement"][0]["item"]).to eq("https://example.com/")
    expect(json["itemListElement"][1]["item"]).to eq("https://example.com/posts")
  end

  it "uses current_url when crumb has no href" do
    trail = build_trail([ "Home", "/" ], [ "Current Page", nil ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    json = parsed_json_ld

    expect(json["itemListElement"][1]["item"]).to eq("https://example.com/posts/hello")
  end

  it "does not render when trail has 1 or fewer crumbs" do
    trail = build_trail([ "Home", "/" ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com", current_url: "https://example.com/posts/hello"))

    expect(page.text).to be_empty
  end

  it "strips trailing slash from base_url" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, base_url: "https://example.com/", current_url: "https://example.com/posts/hello"))

    json = parsed_json_ld

    expect(json["itemListElement"][0]["item"]).to eq("https://example.com/")
  end
end
