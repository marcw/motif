# typed: false
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Motif::Breadcrumbs::Crumb do
  it "creates a crumb with text, href, and icon" do
    crumb = described_class.new(text: "Home", href: "/", icon: "home")

    expect(crumb.text).to eq("Home")
    expect(crumb.href).to eq("/")
    expect(crumb.icon).to eq("home")
  end

  it "defaults href and icon to nil" do
    crumb = described_class.new(text: "Current Page")

    expect(crumb.href).to be_nil
    expect(crumb.icon).to be_nil
  end
end
