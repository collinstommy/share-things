# Recipe Sharing Bot - Project Specification

## App Idea

I'm a frontend developer with some backend experience. I'm a little familiar with laravel but want to dig deeper and learn it.

I will share a project plan with you.
I want you to help with high level overviews.
Give me hlepful snippets of code, guidance on architecture, mock UIs.
Avoid giving me fully working code unless I ask for that. I want to learn by figuring out some stuff myself.

A frictionless recipe sharing system between a couple. Wife finds recipes on Instagram/web and shares URLs via private Telegram group. Bot automatically scrapes, parses, and saves recipes to a Laravel web app for easy browsing and cooking.

## Core Features

**Telegram Bot:**
- Receive recipe URLs in private group
- Auto-scrape recipe content (title, ingredients, instructions, photos)
- Send confirmation messages
- Handle only URLs (ignore other messages)

**Web App:**
- List all saved recipes
- Mark recipes as "want to cook" or "cooked"
- Mobile-friendly responsive design
- Allowed user list - by email

**Recipe Management:**
- Auto-parse recipe from popular sites (JSON-LD, microdata)
- Track recipe source URL

## Tech Stack

**Backend:**
- Laravel 
- SQLite database
- Queue jobs for scraping
- Livewire for UI components

**Frontend:**
- Livewire (class-based components)
- Tailwind CSS
- Alpine.js for interactions

**Infrastructure:**
- Telegram Bot API (free)
- Recipe scraping via HTTP client
- File storage for images (local/S3)

## Telegram Bot Setup

### Steps to Create Bot

1. **Create bot with BotFather:**
   ```
   1. Message @BotFather on Telegram
   2. Send: /newbot
   3. Choose name: "Recipe Parser"  
   4. Choose username: "couple_recipe_parser_bot"
   5. Save bot token: 123456789:ABCdefGhIjKlmNoPqRsTuVwXyZ
   ```

2. **Create private group:**
   ```
   1. Create new Telegram group
   2. Add your partner
   3. Add the bot to group
   4. Note the group chat ID (negative number)
   ```

3. **Set webhook URL:**
   ```bash
   curl "https://api.telegram.org/bot{TOKEN}/setWebhook?url=https://yourapp.com/telegram/webhook/{SECRET}"
   ```

### Webhook Implementation

**Route:**
```php
Route::post('/telegram/webhook/{secret}', [TelegramController::class, 'webhook']);
```

**Controller snippet:**
```php
<?php

class TelegramController extends Controller 
{
    public function webhook(Request $request, $secret)
    {
        // Verify secret token
        if ($secret !== env('TELEGRAM_WEBHOOK_SECRET')) {
            abort(403);
        }
        
        $message = $request->input('message.text');
        $chatId = $request->input('message.chat.id');
        $chatType = $request->input('message.chat.type');
        
        // Only respond in groups
        if (!in_array($chatType, ['group', 'supergroup'])) {
            return response('OK');
        }
        
        // Verify it's your group
        if ($chatId != env('TELEGRAM_GROUP_ID')) {
            return response('OK');
        }
        
        // Process URLs only
        if (filter_var($message, FILTER_VALIDATE_URL)) {
            // Queue recipe scraping job
            ScrapeRecipeJob::dispatch($message, $chatId);
            
            // Send confirmation
            $this->sendMessage($chatId, "🍳 Got it! Saving that recipe...");
        }
        
        return response('OK');
    }
    
    private function sendMessage($chatId, $text)
    {
        Http::post("https://api.telegram.org/bot" . env('TELEGRAM_BOT_TOKEN') . "/sendMessage", [
            'chat_id' => $chatId,
            'text' => $text
        ]);
    }
}
```

**Environment variables:**
```env
TELEGRAM_BOT_TOKEN=123456789:ABCdefGhIjKlmNoPqRsTuVwXyZ
TELEGRAM_WEBHOOK_SECRET=your-random-secret-here
TELEGRAM_GROUP_ID=-1001234567890
```

## Database Schema

**Recipes table:**
```sql
- id (primary key)
- title (string)
- source_url (string)
- status (enum: want_to_cook, cooked)
- created_by (enum: husband, wife)
- created_at, updated_at
```

## Recipe Scraping Strategy
1. **Try JSON-LD structured data** (most recipe sites)
2. **Fall back to microdata/meta tags**
3. **Manual parsing for Instagram/social media**
4. **Store original URL for reference**

## Workflow

1. Wife finds recipe on Instagram/web
2. Copies URL and pastes in private Telegram group
3. Bot receives URL and queues scraping job
4. Laravel scrapes recipe content in background
5. Recipe appears in web app
6. Both can browse, search, and mark recipes as cooked