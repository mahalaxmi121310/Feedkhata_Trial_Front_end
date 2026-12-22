# Feedkhata

Cattle Feed Shop Management app (Flutter). Online-first, single shop, single owner.

## Getting started

```bash
flutter pub get
flutter run
```

Sign in against the API in `AppConfig.baseUrl`.

## Folder structure

```
lib/
  core/
    config/       # AppConfig (baseUrl, environment)
    constants/    # User-facing strings
    errors/       # AppException hierarchy
    network/      # Dio client, token storage, error mapper
    router/       # go_router + bottom navigation shell
    theme/        # Material 3 light/dark themes, spacing, colors
    utils/        # Currency/date formatters, logger
    widgets/      # Shared UI building blocks
  features/
    auth/
    dashboard/
    customers/
    suppliers/
    products/
    sales/
    purchases/
    payments/
    books/
    reports/
    settings/
      ├── data/           # API repositories
      ├── domain/         # Models, repository interfaces
      └── presentation/   # Screens, widgets, providers
```

Each feature follows: **model → repository interface → API repository → provider → screen**.

Widgets never call Dio directly — they use Riverpod providers → repositories.

Set `environment` in `lib/core/config/app_config.dart` to `AppEnvironment.dev` or `AppEnvironment.prod` for the matching `baseUrl`.

## Navigation

| Route | Screen |
|-------|--------|
| `/login` | Login (placeholder) |
| `/home` | Home tab |
| `/sales` | Sales tab |
| `/purchases` | Purchases tab |
| `/stock` | Stock tab |
| `/more` | More menu |
| `/more/customers` | Customers |
| `/more/suppliers` | Suppliers |
| `/more/books` | Books |
| `/more/reports` | Reports |
| `/more/settings` | Settings (theme mode) |

Unauthenticated users are redirected to `/login`.
