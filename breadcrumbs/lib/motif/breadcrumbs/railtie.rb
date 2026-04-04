# typed: false
require "rails/railtie"

module Motif
  module Breadcrumbs
    class Railtie < ::Rails::Railtie
      config.after_initialize do
        require "motif/breadcrumbs/components/navigation_component"
        require "motif/breadcrumbs/components/crumb_component"
        require "motif/breadcrumbs/components/json_ld_component"
      end
    end
  end
end
