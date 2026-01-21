# Task Completion Checklist

When completing a task or phase, follow this checklist:

## 1. Code Quality
- [ ] Code follows style conventions (see code_conventions.md)
- [ ] Models are properly structured with validations
- [ ] Controllers follow thin controller pattern
- [ ] Views use partials where appropriate
- [ ] Japanese localization is added to `config/locales/ja.yml`

## 2. Database
- [ ] Migrations are created (not manual table edits)
- [ ] Migrations are reversible (have both up and down)
- [ ] schema.rb is updated (auto-generated)
- [ ] Model relationships are properly defined
- [ ] Validations match database constraints

## 3. Testing (if applicable)
- [ ] Manual testing completed in Rails console
- [ ] Browser testing completed for views
- [ ] Error handling verified

## 4. Git & Documentation
- [ ] Changes are committed with clear messages
- [ ] Related documentation updated if needed
- [ ] Co-Author line added to commits: `Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>`

## 5. Phase-Specific Tasks
- [ ] Phase 1: Verify existing car data is migrated to grades properly
- [ ] Phase 2: Test background image loading and responsive design
- [ ] Phase 3: Verify tags display and comments save correctly
- [ ] Phase 4: Test article linking to multiple cars
- [ ] Phase 5: Test Claude API integration and error handling
- [ ] Phase 6: Test map interactions and marker display

## 6. Dependencies
- [ ] New gems are added to Gemfile (not installed globally)
- [ ] bundle install is run after Gemfile changes
- [ ] ENV variables are documented if needed

## Default Workflow After Implementation
```bash
# 1. Run migrations
bin/rails db:migrate

# 2. Test in console
bin/rails c

# 3. Check routes
bin/rails routes | grep new_model

# 4. Test in browser
bin/rails server

# 5. Commit changes
git add .
git commit -m "Phase X: description"
```
