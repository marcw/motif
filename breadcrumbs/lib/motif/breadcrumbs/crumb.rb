# typed: strict
# frozen_string_literal: true

module Motif
  module Breadcrumbs
    class Crumb < T::Struct
      const :text, String
      const :href, T.nilable(String)
      const :icon, T.nilable(String)
    end
  end
end
