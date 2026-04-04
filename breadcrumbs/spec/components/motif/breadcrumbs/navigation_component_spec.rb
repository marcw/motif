# typed: false
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Motif::Breadcrumbs::NavigationComponent, type: :component do
  def build_trail(*items)
    trail = Motif::Breadcrumbs::Trail.new
    items.each { |text, href| trail.push(text, href) }
    trail
  end

  it "renders a nav element with aria-label" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail))

    expect(page).to have_css('nav[aria-label="Breadcrumb"]')
  end

  it "renders a ul with li items" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail))

    expect(page).to have_css("nav > ul > li", count: 2)
  end

  it "renders links for non-current crumbs" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail))

    expect(page).to have_css('a[href="/"]', text: "Home")
  end

  it "renders the last crumb as span (not a link)" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail))

    expect(page).to have_css("li > span", text: "Posts")
    expect(page).to have_no_css('a[href="/posts"]')
  end

  it "adds aria-current to the last crumb by default" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail))

    expect(page).to have_css('li[aria-current="page"]', text: "Posts")
  end

  it "omits aria-current when aria_current_on_last is false" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, aria_current_on_last: false))

    expect(page).to have_no_css("[aria-current]")
  end

  it "applies custom html_class" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, html_class: "breadcrumbs text-xs mb-4"))

    expect(page).to have_css("nav.breadcrumbs.text-xs.mb-4")
  end

  it "does not render when trail has fewer crumbs than min_crumbs" do
    trail = build_trail([ "Home", "/" ])
    render_inline(described_class.new(trail: trail, min_crumbs: 2))

    expect(page.text).to be_empty
  end

  it "renders when trail meets min_crumbs threshold" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, min_crumbs: 2))

    expect(page).to have_css("nav")
  end

  it "does not render an empty trail" do
    trail = Motif::Breadcrumbs::Trail.new
    render_inline(described_class.new(trail: trail))

    expect(page.text).to be_empty
  end

  it "forwards link_class to crumb links" do
    trail = build_trail([ "Home", "/" ], [ "Posts", "/posts" ])
    render_inline(described_class.new(trail: trail, link_class: "underline hover:text-primary"))

    expect(page).to have_css('a.underline[href="/"]', text: "Home")
  end
end
