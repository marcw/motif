# typed: false
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class JsonLdComponent < ViewComponent::Base
      extend T::Sig

      sig { params(trail: Trail, base_url: String, current_url: String).void }
      def initialize(trail:, base_url:, current_url:)
        @trail = trail
        @base_url = base_url.chomp("/")
        @current_url = current_url
      end

      sig { returns(T::Boolean) }
      def render?
        @trail.size > 1
      end

      private

      sig { returns(String) }
      def json_ld
        items = @trail.each_with_index.map do |crumb, idx|
          item = {
            "@type" => "ListItem",
            "position" => idx + 1,
            "name" => crumb.text
          }
          item["item"] = crumb.href.present? ? "#{@base_url}#{crumb.href}" : @current_url
          item
        end

        {
          "@context" => "https://schema.org",
          "@type" => "BreadcrumbList",
          "itemListElement" => items
        }.to_json
      end
    end
  end
end
