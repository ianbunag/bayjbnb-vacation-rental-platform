# BAYJbnb — Vacation Rental Platform

A decoupled full-stack, multi-cloud booking platform built with React, Express, MySQL 8.4, Firebase Auth, AWS ECS Fargate, and Terraform for customer reservations, host listing management, and administrative moderation.

> **Context:** Graduate Engineering Project — **CMPE-202: Software Systems Engineering** (Fall 2026)  
> **Builders:** [Bryce Takaha](https://github.com/BryTak1), [Alexander Barbieri](https://github.com/nonsense-factory), [Yinlong (Eric) Mi](https://github.com/mylcd), & [John Ian Buñag](https://github.com/ianbunag)  
> **Architecture:** [DIAGRAMS.md](./docs/DIAGRAMS.md) | **Design Decisions:** [DESIGN_DECISIONS.md](./docs/DESIGN_DECISIONS.md)

The platform enforces role-based access control across Customer, Host, and Admin portals, supporting Google Maps search, concurrency-safe reservations for 1–14 night stays, two-tier availability scheduling, first-in, first-out listing approvals, and 30/60/90-day analytics dashboards. Infrastructure is provisioned with Terraform and Ansible across AWS, Google Cloud Platform, and Cloudflare, with containerized continuous integration and deployment via GitHub Actions.

---

## Project Board

Track completed tasks and sprint boards on the [GitHub Project Board — Completed Tasks](https://github.com/users/ianbunag/projects/4/views/8).

---

## Overview & Key Features

- **Unified Authentication & Role Onboarding:** Supports Google Single Sign-On (SSO) and email/password authentication via Firebase Authentication. First-time users complete onboarding by selecting `customer` or `host`; backend validation rejects self-assigned `admin` privileges.
- **Customer Portal:** Multi-criteria rental search (dates, 1–14 night stay duration, check-in arrival time, up to 50 guests, address/city/state/ZIP via Google Places autocomplete, and immediate availability filtering), interactive split-screen Google Maps view, detailed listing pages with photo carousels and ratings, concurrency-safe booking creation, self-service cancellation for upcoming stays, and one-time verified post-stay reviews (1–5 stars, up to 2,000 characters).
- **Host Portal:** Create, inspect, edit, copy-as-new, and soft-delete property listings with up to 10 JPEG/PNG/WebP photos (max 5 MB each, stored as `LONGBLOB` in MySQL 8.4), two-tier availability scheduling (recurring weekly defaults and date-specific Available/Blocked overrides), a searchable/filterable portfolio directory with removal attribution, and a 30/60/90-day analytics dashboard broken down by ZIP code with paginated current and upcoming stays.
- **Admin Portal:** First-in, first-out (FIFO) pending listing approvals queue with photo preview and approve/reject actions, platform-wide listing management with inspection modal and confirmed soft-deletion, and a 30/60/90-day analytics dashboard filterable by ZIP code and host with a sortable cancellation audit table.

---

## Architecture & Process Flow

![BAYJbnb Deployment Diagram](./docs/deployment-diagram.png)

The frontend React 19 Single Page Application (SPA) built with Vite 8 and Material UI (MUI) 9 communicates over HTTPS JSON APIs with an independent Express 5 backend powered by Node.js 26, Knex.js, and MySQL 8.4. Client requests authenticate with Firebase ID tokens attached as `Authorization: Bearer` headers and verified locally in the backend using Google's public x509 certificates (RS256) with zero server-side session stores. Production runs static frontend assets on Amazon S3 behind Amazon CloudFront and backend API containers on AWS ECS Fargate behind an Application Load Balancer (ALB) connected to Amazon RDS (MySQL 8.4), while Staging runs containerized services on a single EC2 host routed behind the shared ALB for private VPC ingress.

Role-specific Unified Modeling Language (UML) component diagrams are available in [DIAGRAMS.md](./docs/DIAGRAMS.md) ([Admin](./docs/component-diagrams/admin.png), [Customer](./docs/component-diagrams/customer.png), and [Host](./docs/component-diagrams/host.png)).

---

## Local Quick Start

### Prerequisites

- **Docker** with Docker Compose, **or**
- **Node.js `v26+`** with `npm` and **MySQL `8.4`**

### 1. Clone the repository

```bash
git clone https://github.com/ianbunag/bayjbnb-vacation-rental-platform.git
cd bayjbnb-vacation-rental-platform
```

### 2. Start containers (Docker)

```bash
docker compose build
docker compose up -d
docker exec -it app sh
```

### 3. Configure and start the backend (`http://localhost:3001`)

```bash
cd backend
cp .env.example .env
npm install
npm run db:migrate:all
npm run dev
```

### 4. Start the frontend (`http://localhost:3000`)

In a second terminal (or container shell):

```bash
cd frontend
cp .env.example .env
npm install
npm run dev
```

---

## Verification (Testing, Linting & Security)

Run unit/service tests and ESLint checks independently inside `backend/` and `frontend/`:

```bash
# Backend
cd backend && npm test && npm run lint

# Frontend
cd frontend && npm test && npm run lint
```

---

## Cloud & Remote Deployment

Cloud infrastructure is defined declaratively with Terraform (`~> 1.16.0`) and automated via GitHub Actions, GitHub Container Registry (GHCR), and Ansible. For complete environment architecture, setup steps, and URLs, see:

- [High-Level Infrastructure Overview](./docs/HIGH_LEVEL_INFRASTRUCTURE_OVERVIEW.md)
- [Production Environment Guide](./docs/PRODUCTION_ENVIRONMENT.md)
- [Staging Environment Guide](./docs/STAGING_ENVIRONMENT.md)
- [Infrastructure Setup & Manual Prerequisites](./INFRASTRUCTURE.md)

---

## Implementation Patterns

- **URL-Driven Navigation & Local Component State:** The application avoids global client-side state stores (such as Redux or Zustand); data refreshes on navigation and page actions, while local React `useState` hooks handle transient UI interactions such as forms, filters, pagination, modals, and carousels.
- **HTTP Verbs:** Use appropriate HTTP methods for API requests:
  - `GET`: Retrieve a resource (read-only).
  - `POST`: Create a new resource.
  - `PUT`: Replace an entire resource.
  - `PATCH`: Partially update an existing resource.
  - `DELETE`: Remove a resource.
- **Naming Conventions:**
  - **Files & directories:** `kebab-case` / dash-case (e.g., `user-profile.tsx`, `auth-service.ts`).
  - **React components:** `PascalCase` (e.g., `UserProfile`, `ListingCard`).
  - **Functions & methods:** `camelCase` (e.g., `fetchListingById`, `formatCurrency`).

---

## Team BAYJ & Contributions

| Name | Role | GitHub URL | Email |
| :--- | :--- | :--- | :--- |
| **B**ryce Takaha | Software Engineer (Customer) | [BryTak1](https://github.com/BryTak1) | bryce.takaha@sjsu.edu |
| **A**lexander Barbieri | Software Engineer (Admin) | [nonsense-factory](https://github.com/nonsense-factory) | alexander.barbieri@sjsu.edu |
| **Y**inlong Mi | Software Engineer (Host) | [mylcd](https://github.com/mylcd) | yinlong.mi@sjsu.edu |
| **J**ohn Ian Buñag | Software Engineer (Foundation / Cloud) | [ianbunag](https://github.com/ianbunag) | johnian.bunag@sjsu.edu |

### Areas of Contribution

- **Bryce Takaha:** Owned the end-to-end Customer rental discovery, booking, and review experience, from initial architecture and schema design to frontend and API implementation.
  - **Architecture & Data Modeling:** Designed the Customer UML component diagram and Customer database schema.
  - **Rental Discovery & Details:** Implemented the Customer Rentals search page and Listing Details page.
  - **Bookings & Reviews:** Built the Customer Bookings page and worked on Add Review functionality.
- **Alexander Barbieri:** Owned platform moderation and administrative analytics, enabling administrators to review listings and monitor marketplace metrics.
  - **Architecture & Data Modeling:** Designed the Admin UML component diagram and Admin database schema.
  - **Analytics & Moderation:** Implemented the Admin Analytics Dashboard, worked on the Admin Approvals Queue, and collaborated on Admin Listings Management.
- **Yinlong (Eric) Mi:** Owned the Host property lifecycle and analytics workflows, covering listing creation, editing, deletion, availability scheduling, and host metrics.
  - **Architecture & Data Modeling:** Designed the Host UML component diagram and Host database schema (including listing availability and validations), and reviewed overlapping Admin schema definitions.
  - **Listing Management:** Implemented the Create Listing page with backend API integration, Host Listing Details, Edit Listing page, Delete Listing API, and listing availability configuration.
  - **Host Analytics:** Worked on the Host Dashboard and Analytics.
- **John Ian Buñag:** Owned repository scaffolding, cloud infrastructure, authentication, shared UI/API foundations, and Scrum project documentation.
  - **Infrastructure & Database:** Scaffolded the repository and application framework, containerized MySQL with schema migrations and seeding, and provisioned AWS staging and auto-scaled production infrastructure via Terraform.
  - **Authentication & Shared Foundations:** Implemented Google SSO login, unified registration, RBAC middlewares, the public landing page, global navigation bar, and 404/403 error handlers.
  - **Cross-Domain Support & Cleanup:** Integrated Google Maps address search and map rendering into Customer pages, collaborated on Admin Listings Management, and removed boilerplate example code.
  - **Documentation & Scrum Facilitation:** Created wireframes and deployment diagrams, maintained project documentation, and managed Sprint wrap-ups.

---

## Documentation & Sprint History

- [Project Writeup](./docs/PROJECT_WRITEUP.md)
- [Design Decisions](./docs/DESIGN_DECISIONS.md)
- [Diagrams](./docs/DIAGRAMS.md)
- [Wireframes & Features](./docs/WIREFRAMES_AND_FEATURES.md)
- [XP Core Values (Simplicity & Respect)](./docs/JOURNAL.md#xp-core-values-simplicity--respect)
- [Completed Tasks](https://github.com/users/ianbunag/projects/4/views/8)

<details>
<summary>Sprint #1–#6 Journals, Boards & Burndown Charts</summary>

- **Sprint #1 (09/14–09/27):** [Journal](./docs/JOURNAL.md#sprint-1-0914-0927) | [Sprint board](https://github.com/users/ianbunag/projects/4/views/2) | [Burndown chart](./docs/burndown-charts/sprint-1.png)
- **Sprint #2 (09/28–10/11):** [Journal](./docs/JOURNAL.md#sprint-2-0928-1011) | [Sprint board](https://github.com/users/ianbunag/projects/4/views/3) | [Burndown chart](./docs/burndown-charts/sprint-2.png)
- **Sprint #3 (10/12–10/25):** [Journal](./docs/JOURNAL.md#sprint-3-1012-1025) | [Sprint board](https://github.com/users/ianbunag/projects/4/views/4) | [Burndown chart](./docs/burndown-charts/sprint-3.png)
- **Sprint #4 (10/26–11/08):** [Journal](./docs/JOURNAL.md#sprint-4-1026-1108) | [Sprint board](https://github.com/users/ianbunag/projects/4/views/5) | [Burndown chart](./docs/burndown-charts/sprint-4.png)
- **Sprint #5 (11/09–11/22):** [Journal](./docs/JOURNAL.md#sprint-5-1109-1122) | [Sprint board](https://github.com/users/ianbunag/projects/4/views/6) | [Burndown chart](./docs/burndown-charts/sprint-5.png)
- **Sprint #6 (11/23–12/06):** [Journal](./docs/JOURNAL.md#sprint-6-1123-1206) | [Sprint board](https://github.com/users/ianbunag/projects/4/views/7) | [Burndown chart](./docs/burndown-charts/sprint-6.png)

</details>

---

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for local development workflow details and [INFRASTRUCTURE.md](./INFRASTRUCTURE.md) for manual cloud prerequisites.
