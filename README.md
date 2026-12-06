# README

## System architecture

Plynk is a Rails 8.1 monolith: server-rendered views with Hotwire (Turbo + Stimulus via importmap), PostgreSQL for app data, lookups against Open Library, TMDB and OpenStreetMap, and the Solid trio (Cache, Queue, Cable) backed by their own Postgres databases. It ships as a Docker image deployed with Kamal.

```mermaid
flowchart LR
    Browser["Browser<br/>Turbo + Stimulus (importmap)<br/>book / movie / restaurant search"]

    subgraph Host["Kamal host · Docker image 'plynk'"]
        Thruster["Thruster<br/>HTTP proxy, asset caching"]
        subgraph Puma["Puma · Rails 8.1 app"]
            Auth["Authentication concern<br/>Sessions · Passwords · Registrations"]
            Public["Public controllers<br/>Home · Categories · Items · Reviews"]
            Social["Social controllers<br/>Friendships · Invitations · Profiles"]
            Admin["Admin namespace<br/>Admin::Categories (require_admin)"]
            Services["Lookup services<br/>OpenLibrary · Tmdb · OpenStreetMap"]
            Mailers["Mailers<br/>FriendInvitationMailer · PasswordsMailer"]
            Queue["Solid Queue workers<br/>(SOLID_QUEUE_IN_PUMA)"]
        end
        Storage[("Active Storage<br/>local disk")]
    end

    subgraph PG["PostgreSQL"]
        Primary[("plynk_production<br/>users, items, reviews, ...")]
        CacheDB[("plynk_production_cache<br/>Solid Cache")]
        QueueDB[("plynk_production_queue<br/>Solid Queue")]
        CableDB[("plynk_production_cable<br/>Solid Cable")]
    end

    SMTP["SMTP server"]

    subgraph Ext["External APIs"]
        OL["Open Library<br/>openlibrary.org"]
        TMDB["TMDB<br/>api.themoviedb.org"]
        OSM["OpenStreetMap<br/>Nominatim + Overpass"]
    end

    Browser -->|HTTPS| Thruster --> Puma
    Auth & Public & Social & Admin --> Primary
    Puma -.->|cache_store| CacheDB
    Puma -.->|ActionCable| CableDB
    Social -->|invite deliver_now| Mailers
    Auth -->|password reset deliver_later| QueueDB
    QueueDB --> Queue --> Mailers
    Mailers -->|delivery_method :smtp| SMTP
    Puma --- Storage
    Public -->|"/book_search, /movie_search, /restaurant_search"| Services
    Services --> OL & TMDB & OSM
```

### Data model

```mermaid
erDiagram
    USER ||--o{ SESSION : "signs in with"
    USER ||--o{ REVIEW : writes
    USER ||--o{ FRIENDSHIP : "sends (user_id)"
    USER ||--o{ FRIENDSHIP : "receives (friend_id)"
    USER ||--o{ FRIEND_INVITATION : sends
    CATEGORY ||--o{ ITEM : groups
    ITEM ||--o{ REVIEW : "is reviewed in"

    USER {
        string name
        string email_address
        string password_digest
        boolean admin
    }
    CATEGORY {
        string name
        string slug
        text description
        boolean active
    }
    ITEM {
        string title
        text description
        text details
        string url
        string external_source
        string external_id
    }
    REVIEW {
        integer rating "1..5"
        text body
    }
    FRIENDSHIP {
        string status "pending | accepted"
    }
    FRIEND_INVITATION {
        string email
        string token_digest
        datetime expires_at
        datetime accepted_at
    }
```

### Request flow

- **Auth:** `ApplicationController` includes the `Authentication` concern. It resumes the session from a signed cookie into `Current.session` / `Current.user`, and redirects to sign-in when there's no session.
- **Catalog:** categories group items; signed-in users write 1–5 star reviews on items (`/items/:item_id/reviews`), and `ReviewsController` restricts edits to the review's owner.
- **External lookups:** on the new-review form, Stimulus controllers (`book_search`, `movie_search`, `restaurant_search`) call JSON endpoints on `ReviewsController`. Those use the `OpenLibrary`, `Tmdb` (needs `Tmdb_READ_ACCESS_TOKEN`) and `OpenStreetMap` services to auto-fill the item. The item then stores `url`, `external_source` and `external_id`.
- **Social:** users invite friends by email (`FriendInvitationMailer`, sent immediately with `deliver_now`). When the invitee registers with the invitation token, `RegistrationsController` creates an accepted `Friendship` and marks the invitation accepted. Password-reset emails go through Solid Queue (`deliver_later`).
- **Admin:** `Admin::BaseController` gates `/admin/categories` behind `require_admin`.

The full code map is in [`graphify-out/GRAPH_REPORT.md`](graphify-out/GRAPH_REPORT.md) (open `graphify-out/graph.html` for the interactive graph).


This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
