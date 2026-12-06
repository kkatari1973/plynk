# Graph Report - plynk  (2026-12-07)

## Corpus Check
- Corpus is ~18,173 words - fits in a single context window. You may not need a graph.

## Summary
- 607 nodes · 631 edges · 120 communities (26 shown, 94 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 4 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Catalog, Reviews & Search
- Authentication & Sessions
- Admin, Profiles & Invitations
- CI Workflow
- Models & Friendship Rules
- Kamal Deployment
- Solid Queue Config
- Stimulus Search Controllers
- Action Cable Config
- Invitation Fixtures
- Item Fixtures
- Solid Cache Config
- Category Fixtures
- Review Fixtures
- TMDB Movie API
- OpenStreetMap Restaurant API
- Cable DB Config
- Cache DB Config
- Queue DB Config
- Friendship Fixtures
- Primary DB Config
- Dependabot Config
- Active Storage Config
- CI Postgres Service
- Database Defaults
- Development DB
- Test DB
- Recurring Jobs
- Rails App Config
- Password Reset Tests
- Profile Tests
- Application Helper
- Profiles Helper
- Application Job
- En
- 20261108181200 Create Users
- 20261108181201 Create Sessions
- 20261108181245 Create Categories
- 20261108181246 Create Items
- 20261108181247 Create Reviews
- 20261108181256 Create Friendships
- 20261108181406 Add Name To Users
- 20261115154811 Add Admin To Users
- 20261121215459 Create Friend Invitations
- 20261129003738 Add External Reference To
- .Rubocop
- Categories Controller Test
- Friendships Controller Test
- Home Controller Test
- Invitations Controller Test
- Items Controller Test
- Reviews Controller Test
- Sessions Controller Test
- Friend Invitation Mailer Test
- Category Test
- Friend Invitation Test
- Friendship Test
- Item Test
- Review Test
- User Test
- Open Library Test
- Open Street Map Test
- Tmdb Test
- Test Helper
- Categories Helper
- Friendships Helper
- Home Helper
- Invitations Helper
- Items Helper
- Reviews Helper
- Bundler-Audit

## God Nodes (most connected - your core abstractions)
1. `Current` - 26 edges
2. `ReviewsController` - 16 edges
3. `ApplicationController` - 14 edges
4. `Category` - 12 edges
5. `Review` - 11 edges
6. `User` - 11 edges
7. `with` - 10 edges
8. `Admin::CategoriesController` - 10 edges
9. `Authentication` - 10 edges
10. `ApplicationRecord` - 9 edges

## Surprising Connections (you probably didn't know these)
- `Admin::BaseController` --inherits--> `ApplicationController`  [EXTRACTED]
  app/controllers/admin/base_controller.rb → app/controllers/application_controller.rb
- `CategoriesController` --inherits--> `ApplicationController`  [EXTRACTED]
  app/controllers/categories_controller.rb → app/controllers/application_controller.rb
- `FriendshipsController` --inherits--> `ApplicationController`  [EXTRACTED]
  app/controllers/friendships_controller.rb → app/controllers/application_controller.rb
- `HomeController` --inherits--> `ApplicationController`  [EXTRACTED]
  app/controllers/home_controller.rb → app/controllers/application_controller.rb
- `InvitationsController` --inherits--> `ApplicationController`  [EXTRACTED]
  app/controllers/invitations_controller.rb → app/controllers/application_controller.rb

## Import Cycles
- None detected.

## Communities (120 total, 94 thin omitted)

### Community 0 - "Catalog, Reviews & Search"
Cohesion: 0.05
Nodes (10): Admin, Admin::CategoriesController, CategoriesController, HomeController, ItemsController, ReviewsController, Category, Item (+2 more)

### Community 1 - "Authentication & Sessions"
Cohesion: 0.07
Nodes (7): ApplicationController, Authentication, PasswordsController, RegistrationsController, SessionsController, User, PasswordsMailerPreview

### Community 2 - "Admin, Profiles & Invitations"
Cohesion: 0.06
Nodes (11): Admin, Admin::BaseController, FriendshipsController, InvitationsController, ProfilesController, ApplicationMailer, FriendInvitationMailer, PasswordsMailer (+3 more)

### Community 3 - "CI Workflow"
Cohesion: 0.07
Nodes (36): DATABASE_URL, DEPENDENCIES_HASH, RAILS_ENV, RUBOCOP_CACHE_ROOT, jobs, lint, scan_js, scan_ruby (+28 more)

### Community 4 - "Models & Friendship Rules"
Cohesion: 0.10
Nodes (6): ApplicationCable, ApplicationCable::Connection, ApplicationRecord, FriendInvitation, Friendship, Session

### Community 5 - "Kamal Deployment"
Cohesion: 0.10
Nodes (19): aliases, console, dbc, logs, shell, asset_path, builder, arch (+11 more)

### Community 6 - "Solid Queue Config"
Cohesion: 0.21
Nodes (18): default, dispatchers, workers, development, dispatchers, workers, batch_size, polling_interval (+10 more)

### Community 7 - "Stimulus Search Controllers"
Cohesion: 0.14
Nodes (10): application, search(), select(), change(), connect(), update(), search(), select() (+2 more)

### Community 8 - "Action Cable Config"
Cohesion: 0.14
Nodes (13): database, writing, development, adapter, production, adapter, connects_to, message_retention (+5 more)

### Community 9 - "Invitation Fixtures"
Cohesion: 0.15
Nodes (12): one, accepted_at, email, expires_at, token_digest, user, two, accepted_at (+4 more)

### Community 10 - "Item Fixtures"
Cohesion: 0.15
Nodes (12): one, category, creator, description, details, title, two, category (+4 more)

### Community 11 - "Solid Cache Config"
Cohesion: 0.26
Nodes (11): default, store_options, development, store_options, production, database, store_options, max_size (+3 more)

### Community 12 - "Category Fixtures"
Cohesion: 0.18
Nodes (10): one, active, description, name, slug, two, active, description (+2 more)

### Community 13 - "Review Fixtures"
Cohesion: 0.18
Nodes (10): one, body, item, rating, user, two, body, item (+2 more)

### Community 16 - "Cable DB Config"
Cohesion: 0.22
Nodes (9): adapter, database, encoding, host, max_connections, migrations_paths, password, username (+1 more)

### Community 17 - "Cache DB Config"
Cohesion: 0.22
Nodes (9): adapter, database, encoding, host, max_connections, migrations_paths, password, username (+1 more)

### Community 18 - "Queue DB Config"
Cohesion: 0.22
Nodes (9): queue, adapter, database, encoding, host, max_connections, migrations_paths, password (+1 more)

### Community 19 - "Friendship Fixtures"
Cohesion: 0.22
Nodes (8): one, friend, status, user, two, friend, status, user

### Community 20 - "Primary DB Config"
Cohesion: 0.25
Nodes (8): adapter, database, encoding, host, max_connections, password, username, primary

### Community 21 - "Dependabot Config"
Cohesion: 0.25
Nodes (7): interval, updates, directory, open-pull-requests-limit, package-ecosystem, schedule, version

### Community 22 - "Active Storage Config"
Cohesion: 0.29
Nodes (6): local, root, service, test, root, service

### Community 23 - "CI Postgres Service"
Cohesion: 0.29
Nodes (7): POSTGRES_PASSWORD, POSTGRES_USER, env, image, options, ports, postgres

### Community 24 - "Database Defaults"
Cohesion: 0.33
Nodes (5): default, adapter, encoding, max_connections, production

### Community 26 - "Development DB"
Cohesion: 0.40
Nodes (5): development, adapter, database, encoding, max_connections

### Community 27 - "Test DB"
Cohesion: 0.40
Nodes (5): test, adapter, database, encoding, max_connections

### Community 28 - "Recurring Jobs"
Cohesion: 0.40
Nodes (4): command, schedule, production, clear_solid_queue_finished_jobs

## Knowledge Gaps
- **94 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ReviewsController` connect `Catalog, Reviews & Search` to `Authentication & Sessions`, `TMDB Movie API`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Should `Catalog, Reviews & Search` be split into smaller, more focused modules?**
  _Cohesion score 0.050072568940493466 - nodes in this community are weakly interconnected._
- **Why does `ApplicationController` connect `Authentication & Sessions` to `Catalog, Reviews & Search`, `Admin, Profiles & Invitations`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Should `Authentication & Sessions` be split into smaller, more focused modules?**
  _Cohesion score 0.07051282051282051 - nodes in this community are weakly interconnected._
- **Why does `Current` connect `Admin, Profiles & Invitations` to `Catalog, Reviews & Search`, `Authentication & Sessions`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Should `Admin, Profiles & Invitations` be split into smaller, more focused modules?**
  _Cohesion score 0.0620782726045884 - nodes in this community are weakly interconnected._
- **Should `CI Workflow` be split into smaller, more focused modules?**
  _Cohesion score 0.07357357357357357 - nodes in this community are weakly interconnected._