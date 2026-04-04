# typed: false
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Motif::Breadcrumbs::Trail do
  subject(:trail) { described_class.new }

  describe "#push" do
    it "adds a crumb with text and href" do
      trail.push("Home", "/")

      expect(trail.size).to eq(1)
      expect(trail.last.text).to eq("Home")
      expect(trail.last.href).to eq("/")
    end

    it "adds a crumb with text only" do
      trail.push("Current Page")

      expect(trail.last.text).to eq("Current Page")
      expect(trail.last.href).to be_nil
    end

    it "adds a crumb with text, href, and icon" do
      trail.push("Settings", "/settings", "gear")

      expect(trail.last.icon).to eq("gear")
    end

    it "expands a segment into multiple crumbs" do
      segment = Class.new(Motif::Breadcrumbs::Segment) do
        def to_crumbs
          [ crumb("Workspaces", "/workspaces"), crumb("My Workspace", "/workspaces/1") ]
        end
      end

      trail.push(segment.new)

      expect(trail.size).to eq(2)
      expect(trail.crumbs.first.text).to eq("Workspaces")
      expect(trail.last.text).to eq("My Workspace")
    end
  end

  describe "#pop" do
    it "removes and returns the last crumb" do
      trail.push("Home", "/")
      trail.push("About", "/about")

      popped = trail.pop

      expect(popped.text).to eq("About")
      expect(trail.size).to eq(1)
    end

    it "returns nil when empty" do
      expect(trail.pop).to be_nil
    end
  end

  describe "#size" do
    it "returns 0 for a new trail" do
      expect(trail.size).to eq(0)
    end

    it "returns the number of crumbs" do
      trail.push("Home", "/")
      trail.push("About", "/about")

      expect(trail.size).to eq(2)
    end
  end

  describe "#any?" do
    it "returns false when empty" do
      expect(trail.any?).to be false
    end

    it "returns true when crumbs exist" do
      trail.push("Home", "/")

      expect(trail.any?).to be true
    end
  end

  describe "#empty?" do
    it "returns true when empty" do
      expect(trail.empty?).to be true
    end

    it "returns false when crumbs exist" do
      trail.push("Home", "/")

      expect(trail.empty?).to be false
    end
  end

  describe "#last" do
    it "returns nil when empty" do
      expect(trail.last).to be_nil
    end

    it "returns the last crumb" do
      trail.push("Home", "/")
      trail.push("About", "/about")

      expect(trail.last.text).to eq("About")
    end
  end

  describe "#[]" do
    it "returns the crumb at the given index" do
      trail.push("Home", "/")
      trail.push("About", "/about")

      expect(trail[0].text).to eq("Home")
      expect(trail[1].text).to eq("About")
    end

    it "returns nil for out-of-bounds index" do
      expect(trail[0]).to be_nil
    end
  end

  describe "#each" do
    it "iterates over crumbs" do
      trail.push("Home", "/")
      trail.push("About", "/about")

      expect(trail.map(&:text)).to eq([ "Home", "About" ])
    end
  end

  describe "#crumbs" do
    it "returns the raw array" do
      trail.push("Home", "/")

      expect(trail.crumbs).to be_an(Array)
      expect(trail.crumbs.first).to be_a(Motif::Breadcrumbs::Crumb)
    end
  end
end
