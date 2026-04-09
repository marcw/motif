# Motif::Breadcrumbs

Breadcrumb trail management for Rails applications.

Provides a typed data model, ViewComponents for rendering, schema.org JSON-LD
structured data, and a composable Segment pattern for encapsulating complex
breadcrumb logic.

## Installation

Add to your `Gemfile`:

```ruby
gem "motif-breadcrumbs"
```

Run `bundle install`.

## Quick Start

### 1. Include the controller concern

```ruby
class ApplicationController < ActionController::Base
  include Motif::Breadcrumbs::Controller

  # if needed, override initialize_breadcrumbs to add a default crumb
  def initialize_breadcrumbs
    super
    breadcrumbs.push("Home", root_path)
  end
end
```

The concern provides:
- `@breadcrumbs` — a `Motif::Breadcrumbs::Trail` initialized before each action
- `breadcrumbs` — a helper method available in controllers and views

### 2. Push crumbs in your controllers

```ruby
class PostsController < ApplicationController
  def index
    breadcrumbs.push("Posts", posts_path)
  end

  def show
    @post = Post.find(params[:id])
    breadcrumbs.push("Posts", posts_path)
    breadcrumbs.push(@post.title)
  end
end
```

### 3. Render in your layout

```erb
<%# app/views/layouts/application.html.erb %>
<head>
  <%= render Motif::Breadcrumbs::JsonLdComponent.new(
    trail: breadcrumbs,
    base_url: root_url,
    current_url: request.original_url
  ) %>
</head>
<body>
  <%= render Motif::Breadcrumbs::NavigationComponent.new(
    trail: breadcrumbs,
    html_class: "breadcrumbs text-sm"
  ) %>
  <%= yield %>
</body>
```

## Core Concepts

### Trail

`Motif::Breadcrumbs::Trail` is the core data structure — an ordered stack of
crumbs. It includes `Enumerable` and provides `push`, `pop`, `size`, `any?`,
`empty?`, `each`, `last`, and `[]`.

```ruby
trail = Motif::Breadcrumbs::Trail.new
trail.push("Home", "/")
trail.push("Posts", "/posts")
trail.push("My Post")                       # no href = current page
trail.push("Settings", "/settings", "gear") # with icon identifier

trail.size  # => 4
trail.last  # => Crumb(text: "Settings", href: "/settings", icon: "gear")
trail.map(&:text) # => ["Home", "Posts", "My Post", "Settings"]
```

Trail does **not** include Rails URL helpers. It is a pure data structure with
no dependency on routing.

### Crumb

`Motif::Breadcrumbs::Crumb` is a Sorbet `T::Struct` with three fields:

| Field  | Type              | Description                        |
|--------|-------------------|------------------------------------|
| `text` | `String`          | Display text for the breadcrumb    |
| `href` | `String?`         | URL path (nil for the current page)|
| `icon` | `String?`         | Icon identifier (app-interpreted)  |

```ruby
crumb = Motif::Breadcrumbs::Crumb.new(text: "Home", href: "/", icon: "home")
crumb.text # => "Home"
crumb.href # => "/"
crumb.icon # => "home"
```

### Segment

`Motif::Breadcrumbs::Segment` is an abstract base class for encapsulating
reusable breadcrumb-building logic. A Segment is a self-contained object that
produces an array of `Crumb` structs via `to_crumbs`.

Segments can be pushed directly onto a trail — `Trail#push` detects objects that
respond to `to_crumbs` and expands them automatically:

```ruby
breadcrumbs.push("Home", root_path)
breadcrumbs.push(Motif::Breadcrumbs::WorkspaceCrumbs.new(workspace: @workspace))
breadcrumbs.push("Settings", settings_path)
```

This makes complex multi-crumb logic **encapsulated**, **testable**, and
**composable**.

## Creating Segments

### Directory convention

Place your segments in `app/motif/breadcrumbs/`. Rails treats `app/motif` as a
Zeitwerk autoload root, so the `motif` directory name is stripped from the
namespace. Files map to `Breadcrumbs::*`:

```
app/motif/breadcrumbs/application_segment.rb  → Breadcrumbs::ApplicationSegment
app/motif/breadcrumbs/workspace_crumbs.rb     → Breadcrumbs::WorkspaceCrumbs
app/motif/breadcrumbs/foo/bar_crumbs.rb       → Breadcrumbs::Foo::BarCrumbs
```

Segments inherit from `Motif::Breadcrumbs::Segment` using the fully qualified
name.

### ApplicationSegment

Create an app-level base class that includes Rails URL helpers. This mirrors the
`ApplicationRecord` / `ApplicationController` pattern:

```ruby
# app/motif/breadcrumbs/application_segment.rb
module Breadcrumbs
  class ApplicationSegment < Motif::Breadcrumbs::Segment
    # Route helpers are included at runtime via `send` to avoid Sorbet
    # error 4002 (dynamic constant in `include`).
    send(:include, Rails.application.routes.url_helpers)
  end
end
```

### Writing a segment

Subclass `ApplicationSegment`, accept dependencies via `initialize`, and
implement `to_crumbs` returning an array of `Crumb` structs. Use the `crumb`
factory method for convenience:

```ruby
# app/motif/breadcrumbs/workspace_crumbs.rb
module Breadcrumbs
  class WorkspaceCrumbs < ApplicationSegment
    def initialize(workspace:)
      @workspace = workspace
    end

    def to_crumbs
      [crumb("Workspaces", workspaces_path),
       crumb(@workspace.name, workspace_path(@workspace))]
    end
  end
end
```

### Composing segments

Segments can include other segments by concatenating their `to_crumbs` output:

```ruby
# app/motif/breadcrumbs/github/repository_crumbs.rb
module Breadcrumbs
  class Github::RepositoryCrumbs < ApplicationSegment
    def initialize(repository:, user: nil)
      @repository = repository
      @user = user
    end

    def to_crumbs
      crumbs = []
      if @user && (workspace = shared_workspace)
        crumbs.concat(Breadcrumbs::WorkspaceCrumbs.new(workspace: workspace).to_crumbs)
        crumbs << crumb("GitHub", github_installations_path)
      end
      crumbs << crumb(@repository.full_name, github_repository_path(@repository))
      crumbs
    end

    private

    def shared_workspace
      workspaces = @repository.common_workspaces_with(user: @user)
      workspaces.first if workspaces.size == 1
    end
  end
end
```

### Testing segments

Segments are independently testable — no controller or request context needed:

```ruby
RSpec.describe Breadcrumbs::Github::RepositoryCrumbs do
  let(:repository) { create(:github_repository) }

  it "includes repository name" do
    crumbs = described_class.new(repository: repository).to_crumbs

    expect(crumbs.last.text).to eq(repository.full_name)
  end

  it "includes workspace segment for single-workspace users" do
    user = create(:user_with_workspace)
    crumbs = described_class.new(repository: repository, user: user).to_crumbs

    expect(crumbs.first.text).to eq("Workspaces")
  end
end
```

## View Components

### NavigationComponent

Renders the breadcrumb trail as a `<nav>` element with semantic HTML.

```ruby
Motif::Breadcrumbs::NavigationComponent.new(
  trail: breadcrumbs,
  html_class: "breadcrumbs text-sm",   # CSS classes on <nav> (default)
  aria_current_on_last: true,          # aria-current="page" on last crumb (default)
  min_crumbs: 2,                       # minimum crumbs to render (default)
  icon_renderer: nil                   # optional lambda for icon rendering (default: nil)
)
```

Output structure:

```html
<nav class="breadcrumbs text-sm" aria-label="Breadcrumb">
  <ul>
    <li><a href="/">Home</a></li>
    <li><a href="/posts">Posts</a></li>
    <li aria-current="page"><span>My Post</span></li>
  </ul>
</nav>
```

The component uses the DaisyUI `.breadcrumbs` class by default. Override
`html_class` to customize styling per layout:

```erb
<%# Public layout %>
<%= render Motif::Breadcrumbs::NavigationComponent.new(
  trail: breadcrumbs,
  html_class: "px-4 breadcrumbs text-sm font-light text-base-content/65"
) %>

<%# Admin layout %>
<%= render Motif::Breadcrumbs::NavigationComponent.new(
  trail: breadcrumbs,
  html_class: "breadcrumbs text-sm",
  min_crumbs: 1
) %>
```

The component does not render when the trail has fewer crumbs than `min_crumbs`.

### CrumbComponent

Renders a single breadcrumb item. Used internally by `NavigationComponent`, but
can be used directly for custom rendering.

```ruby
Motif::Breadcrumbs::CrumbComponent.new(
  text: "Home",        # display text (required)
  href: "/",           # URL (optional — <a> if present, <span> if nil)
  icon: "home",        # icon identifier (optional)
  current: false       # adds aria-current="page" (default: false)
)
```

#### Icon rendering

The `icon` field is an opaque string identifier. The gem does not depend on any
icon library — your app provides the rendering logic.

**Via `icon_renderer` (recommended):** Pass a lambda to `NavigationComponent`
that receives an icon name and returns HTML. The renderer is forwarded to each
`CrumbComponent` automatically:

```erb
<%= render Motif::Breadcrumbs::NavigationComponent.new(
  trail: breadcrumbs,
  icon_renderer: ->(name) { lucide_icon(name, class: "w-4 h-4") }
) %>
```

The lambda must return an `html_safe` string (most icon helpers do this).

**Via icon slot (full control):** For standalone `CrumbComponent` usage, the
`renders_one :icon` slot gives complete control over icon markup:

```erb
<%= render Motif::Breadcrumbs::CrumbComponent.new(text: "Home", href: "/") do |c| %>
  <% c.with_icon do %>
    <%= lucide_icon("home", class: "w-4 h-4") %>
  <% end %>
<% end %>
```

When both an icon slot and an `icon_renderer` are provided, the slot takes
priority.

### JsonLdComponent

Renders schema.org `BreadcrumbList` structured data as JSON-LD.

```ruby
Motif::Breadcrumbs::JsonLdComponent.new(
  trail: breadcrumbs,
  base_url: root_url,                  # absolute base URL for building full URLs
  current_url: request.original_url    # fallback URL for crumbs without href
)
```

Output:

```html
<script type="application/ld+json">
{"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[
  {"@type":"ListItem","position":1,"name":"Home","item":"https://example.com/"},
  {"@type":"ListItem","position":2,"name":"Posts","item":"https://example.com/posts"}
]}
</script>
```

The component does not render when the trail has 1 or fewer crumbs.

## Customization

### CSS classes

Pass `html_class` to `NavigationComponent` to customize the CSS classes on the
`<nav>` element. The default is `"breadcrumbs text-sm"` which uses DaisyUI's
breadcrumb styling.

### Template overrides

For deeper customization, subclass a component and provide your own sidecar
`.html.erb` template. ViewComponent resolves templates from the subclass
directory first:

```ruby
# app/components/app_breadcrumbs_nav.rb
class AppBreadcrumbsNav < Motif::Breadcrumbs::NavigationComponent
end
```

```erb
<%# app/components/app_breadcrumbs_nav.html.erb %>
<div class="my-custom-breadcrumbs">
  <%# your custom markup %>
</div>
```

### Icon rendering

Pass an `icon_renderer` lambda to `NavigationComponent` to integrate with your
icon library:

```erb
<%= render Motif::Breadcrumbs::NavigationComponent.new(
  trail: breadcrumbs,
  icon_renderer: ->(name) { heroicon(name, class: "w-4 h-4") }
) %>
```

The `CrumbComponent`'s `renders_one :icon` slot is also available for
fine-grained control when rendering crumbs individually.

## Sorbet

All core classes are typed (`# typed: true`) with Sorbet signatures.

After adding the gem to your app, generate RBIs:

```bash
bundle exec tapioca gems
bundle exec tapioca dsl
```

## Sponsoring

My work on this library is sponsored by [Harmonique Studio](https://harmonique.studio).

If you use Motif in your project, please consider [sponsoring me](https://github.com/sponsors/marcw). **Every bit helps!**

## Usage

motif-breadcrumbs is used in production in these projects:

- [harmonique.one](https://harmonique.one)
- [Temporio](https://temporiohq.com)

## License

MIT
