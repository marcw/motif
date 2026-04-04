# typed: false
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Motif::Breadcrumbs::CrumbComponent, type: :component do
  it "renders a link when href is present" do
    render_inline(described_class.new(text: "Home", href: "/"))

    expect(page).to have_css('a[href="/"]', text: "Home")
  end

  it "renders a span when href is nil" do
    render_inline(described_class.new(text: "Current Page"))

    expect(page).to have_css("span", text: "Current Page")
    expect(page).to have_no_css("a")
  end

  it "adds aria-current when current is true" do
    render_inline(described_class.new(text: "Current", current: true))

    expect(page).to have_css('li[aria-current="page"]')
  end

  it "does not add aria-current when current is false" do
    render_inline(described_class.new(text: "Home", href: "/"))

    expect(page).to have_no_css("[aria-current]")
  end

  it "renders icon slot when provided" do
    render_inline(described_class.new(text: "Home", href: "/")) do |c|
      c.with_icon { "<svg>icon</svg>".html_safe }
    end

    expect(page).to have_css("svg", text: "icon")
  end

  it "does not render icon when slot is not provided" do
    render_inline(described_class.new(text: "Home", href: "/"))

    expect(page).to have_no_css("svg")
  end

  it "applies link_class to the anchor element" do
    render_inline(described_class.new(text: "Home", href: "/", link_class: "underline hover:text-primary"))

    expect(page).to have_css('a.underline[href="/"]', text: "Home")
  end

  it "does not add class attribute to anchor when link_class is nil" do
    render_inline(described_class.new(text: "Home", href: "/"))

    expect(page).to have_no_css("a[class]")
  end
end
