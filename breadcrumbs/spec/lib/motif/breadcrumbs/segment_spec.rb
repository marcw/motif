# typed: false
# frozen_string_literal: true

require "rails_helper"

RSpec.describe Motif::Breadcrumbs::Segment do
  it "cannot be instantiated directly" do
    expect { described_class.new }.to raise_error(RuntimeError, /abstract/)
  end

  context "with a concrete subclass" do
    let(:segment_class) do
      Class.new(described_class) do
        def initialize(name: nil)
          @name = name
        end

        def to_crumbs
          [ crumb("Section", "/section"), crumb(@name, "/section/#{@name.downcase}") ]
        end
      end
    end

    it "returns an array of Crumb structs" do
      crumbs = segment_class.new(name: "Details").to_crumbs

      expect(crumbs.size).to eq(2)
      crumbs.each { |c| expect(c).to be_a(Motif::Breadcrumbs::Crumb) }
    end

    it "builds crumbs with the factory method" do
      crumbs = segment_class.new(name: "Details").to_crumbs

      expect(crumbs.first.text).to eq("Section")
      expect(crumbs.first.href).to eq("/section")
      expect(crumbs.last.text).to eq("Details")
    end
  end

  it "supports icon in the crumb factory" do
    segment_class = Class.new(described_class) do
      def to_crumbs
        [ crumb("Home", "/", "home") ]
      end
    end

    expect(segment_class.new.to_crumbs.first.icon).to eq("home")
  end
end
