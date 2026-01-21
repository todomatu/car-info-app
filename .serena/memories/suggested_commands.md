# Important Commands for Development

## Server & Database
```bash
# Start development server
bin/rails server
bin/rails s

# With port specification
bin/rails server -p 3000

# Database operations
bin/rails db:create       # Create database
bin/rails db:migrate      # Run pending migrations
bin/rails db:reset        # Drop, create, migrate, seed
bin/rails db:seed         # Run seed data

# View routes
bin/rails routes
```

## Code Generation
```bash
# Generate model with migration
bin/rails generate model ModelName column:type column:type
bin/rails g model ModelName column:type

# Generate controller with actions
bin/rails generate controller ControllerName action1 action2
bin/rails g controller ControllerName action1

# Generate migration
bin/rails generate migration AddColumnToTable column:type
bin/rails g migration AddColumnToTable column:type
```

## Rails Console
```bash
bin/rails console
bin/rails c

# Example: Testing model associations
Car.first.grades
```

## Code Quality
```bash
# Linting and formatting with Rubocop
bundle exec rubocop

# Security scanning
bundle exec brakeman
bundle exec bundler-audit check
```

## Testing & Debugging
```bash
# Rails tests (when tests are added)
bin/rails test

# Console debugging
bin/rails c --sandbox  # Rollback changes after exit
```

## Git Workflow
```bash
git status
git add .
git commit -m "message"
git log
```

## Directory Structure Commands
```bash
# List files
ls -la app/models/
ls -la app/controllers/
ls -la config/locales/

# Find specific files
find app -name "*.rb" -type f
```

## Key Development Paths
- **Models**: `app/models/`
- **Controllers**: `app/controllers/`
- **Views**: `app/views/[controller]/`
- **Migrations**: `db/migrate/`
- **Locales**: `config/locales/`
- **Assets**: `app/assets/stylesheets/`, `app/assets/images/`
- **JavaScript**: `app/javascript/controllers/`
