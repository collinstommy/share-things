#!/bin/bash
set -e

echo "🚀 Starting Laravel application deployment..."

# Wait a moment for volume mounts to be ready
sleep 2

# Ensure database directory exists with proper permissions
echo "📂 Setting up database directory..."
mkdir -p /var/www/html/database
touch /var/www/html/database/database.sqlite
chown -R www-data:www-data /var/www/html/database
chmod -R 775 /var/www/html/database

# Ensure storage has proper permissions
echo "📁 Setting up storage permissions..."
chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Run database migrations
echo "🗄️ Running database migrations..."
php artisan migrate --force

# Optimize database for SQLite performance
echo "⚡ Optimizing database settings..."
php artisan db:optimize

# Clear any existing cache first
echo "🧹 Clearing existing cache..."
php artisan config:clear
php artisan route:clear
php artisan view:clear


# Cache configuration for production performance
echo "🚀 Caching configuration..."
php artisan config:cache
php artisan route:cache
php artisan view:cache

echo "✅ Laravel application ready!"

# Execute the original command (apache2-foreground or queue worker)
exec "$@"