# frozen_string_literal: true

GEMS = %w[breadcrumbs].freeze

desc "Run Sorbet type check"
task :typecheck do
  puts "\n== Running Sorbet type check =="
  abort "Sorbet type check failed" unless system("bundle exec srb tc")
end

desc "Run specs for all gems"
task :spec do
  failures = []

  GEMS.each do |gem_dir|
    puts "\n== Running specs for #{gem_dir} =="
    unless system("cd #{gem_dir} && bundle exec rspec")
      failures << gem_dir
    end
  end

  abort "\nSpecs failed in: #{failures.join(', ')}" if failures.any?
  puts "\nAll specs passed!"
end

desc "Run all checks (typecheck + specs)"
task test: %i[typecheck spec]

task default: :test
