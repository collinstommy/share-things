# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Laravel 12 application using the Livewire starter kit, built for a recipe sharing system. The project is designed to receive recipe URLs via Telegram bot, scrape recipe content, and present them in a web interface for couples to manage their recipes.

## Key Technologies

- **Backend**: Laravel 12 with PHP 8.2+
- **Frontend**: Livewire (class-based components), Flux UI components, Alpine.js, Tailwind CSS v4
- **Database**: SQLite (database/database.sqlite)
- **Testing**: Pest PHP
- **Build Tools**: Vite, Node.js
- **Package Management**: Composer (PHP), npm (Node.js)

## Essential Commands

### Development
```bash
# Start full development environment (server, queue, logs, vite)
composer dev

# Alternative individual commands:
php artisan serve          # Start Laravel server
npm run dev                # Start Vite development server
php artisan queue:listen   # Start queue worker
php artisan pail          # View application logs
```

### Database
```bash
php artisan migrate              # Run migrations
php artisan migrate:fresh --seed # Fresh migration with seeders
```

### Testing
```bash
composer test           # Run all tests (clears config first)
php artisan test        # Direct artisan test command
php artisan test --filter=FeatureName  # Run specific test
```

### Code Quality
```bash
./vendor/bin/pint       # Laravel Pint code formatter
```

### Asset Building
```bash
npm run build          # Build assets for production
npm run dev            # Development build with watching
```

## Architecture

### MVC Structure
- **Models**: Standard Eloquent models in `app/Models/`
- **Controllers**: HTTP controllers in `app/Http/Controllers/`, including Auth namespace
- **Livewire Components**: Full-page and nested components in `app/Livewire/`

### Livewire Component Architecture
- **Class-based components** (not Volt/function-based)
- Components organized by feature: `Auth/`, `Settings/`, `Actions/`
- Blade views in `resources/views/livewire/` mirror component structure
- Uses Flux UI component library for consistent interface elements

### Authentication System
- Laravel Breeze-style auth with Livewire components
- Email verification supported
- Settings pages: Profile, Password, Appearance
- Auth routes in separate `routes/auth.php`

### Frontend Stack
- **Tailwind CSS v4** with Vite plugin
- **Alpine.js** for JavaScript interactions
- **Flux UI** components for consistent design system
- Responsive, mobile-friendly design

### Project-Specific Features
Based on `spec/recipe-share.md`, this will implement:
- Telegram bot integration for receiving recipe URLs
- Recipe scraping and parsing (JSON-LD, microdata)
- Recipe management with status tracking (want to cook, cooked)
- Queue jobs for background processing

### Testing Structure
- **Pest PHP** testing framework
- Feature tests in `tests/Feature/` (Auth, Settings, Dashboard)
- Unit tests in `tests/Unit/`
- Test database uses SQLite in-memory