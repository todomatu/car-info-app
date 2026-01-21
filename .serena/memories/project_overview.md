# Car Info App - Project Overview

## Purpose
A personal knowledge base for managing car information. Allows users to collect and organize specifications for different car models and grades.

## Current State
- Rails 8.1 application with SQLite3 database
- Basic CRUD functionality for cars
- Car model with all spec fields in a single table (currently: frame_type, engine_type, displacement, horsepower, fuel_type, etc.)
- Uses Active Storage for image attachments
- Uses JSON serialization for safety_features array

## Development Plan
6-Phase implementation plan documented in `/workspaces/car-info-app/docs/development-plan.md`:
1. **Phase 1**: Database refactoring - Create Grade and SpecValue models (3-layer structure)
2. **Phase 2**: UI redesign - Game/diary-like appearance with background images
3. **Phase 3**: Tags & Comments - Information reliability tagging and spec comments
4. **Phase 4**: Article Saving - Save interesting articles and link them to cars
5. **Phase 5**: AI Supplement - Use Claude API to auto-fetch spec information
6. **Phase 6**: Map Feature - Leaflet.js-based location mapping for cars

## Key Files
- `app/models/car.rb` - Main Car model (currently has all spec fields)
- `app/controllers/cars_controller.rb` - Cars CRUD controller
- `app/views/cars/` - Car views (index, show, new, edit)
- `db/schema.rb` - Current database schema
- `config/routes.rb` - Routing configuration
- `config/locales/ja.yml` - Japanese localization
- `docs/development-plan.md` - Detailed implementation plan
