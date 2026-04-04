version = File.read(File.expand_path("../MOTIF_VERSION", __dir__)).strip

Gem::Specification.new do |spec|
  spec.name        = "motif-breadcrumbs"
  spec.version     = version
  spec.authors     = [ "Marc Weistroff" ]
  spec.email       = [ "marc@weistroff.net" ]
  spec.homepage    = "https://github.com/marcw/motif"
  spec.summary     = "Breadcrumb trails for Rails applications"
  spec.description = "A Rails Engine providing breadcrumb trail management, ViewComponents for rendering, and schema.org JSON-LD structured data."
  spec.license     = "MIT"

  # Prevent pushing this gem to RubyGems.org. To allow pushes either set the "allowed_push_host"
  # to allow pushing to a single host or delete this section to allow pushing to any host.
  spec.metadata["allowed_push_host"] = "TODO: Set to 'http://mygemserver.com'"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/marcw/motif"
  spec.metadata["changelog_uri"] = "https://github.com/marcw/motif/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.0.3"
  spec.add_dependency "view_component", ">= 3.12"

  spec.add_development_dependency "rspec-rails", "~> 7.0"
  spec.add_development_dependency "capybara"
end
