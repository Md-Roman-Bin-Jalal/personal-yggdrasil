# Personal Yggdrasil : 3D Data Growth Visualization

A SvelteKit + Three.js (Threlte) project that visualizes personal data as a growing "Yggdrasil" tree from Norse mythology. Transform your Facebook activity into a metaphorical garden where each interaction becomes a leaf, realm, or milestone in your personal growth journey.

## ✨ Features

### 🌳 **Dynamic Tree Visualization**
- Real-time 3D tree rendering powered by Three.js and Threlte
- Multiple tree models available in the shop, each with unique aesthetics
- Tree growth reflects your social media activity and engagement
- Customizable tree scale and appearance

### 🌍 **Nine Norse Realms**
- **Asgard** - Realm of divine power (Mythic)
- **Vanaheim** - Realm of nature magic (Legendary)
- **Alfheim** - Light elf domain (Rare)
- **Midgard** - Human realm (Starter, free)
- Plus 5 additional realms to unlock
- Each realm features unique visual effects and atmospheric elements
- Purchase additional realms with earned Rune Points

### 🎯 **Goal Setting & Progress Tracking**
- Set personal goals and track your progress
- Visual leaf meter showing goal completion
- Foundation metrics analyze different aspects of your activity
- Activity density calculations (social and productive)
- Historical data viewing for specific dates

### 🏆 **Milestones & Rune Points**
- Earn Rune Points through achievements and milestones
- Claimable milestones based on your activity patterns
- Use Rune Points to unlock trees and realms in the shop
- Progress tracking across multiple milestone categories

### 🧙 **Onboarding Experience**
- Interactive personality quiz based on Norse mythology
- Assigns your starting realm based on your answers
- Immersive realm introduction sequence with camera animations
- Realm journal with detailed lore and descriptions

### 🎨 **Visual Effects & Atmosphere**
- Weather system with dynamic conditions
- Realm-specific particle effects and atmospheres
- Background leaves animation
- Rune matrix visual effects
- Mimir's whispers ambient system
- Double-clicked realm special effects

### 👥 **Social Features**
- Facebook OAuth integration
- User profiles with usernames
- View other users' gardens via search
- Privacy controls for data management
- Garden history modal for data selection

### 🛒 **In-Game Shop**
- Browse and purchase new tree models
- Unlock additional realms beyond your assigned one
- Tiered pricing system (Starter → Mythic)
- Preview trees and realms before purchase
- Equip purchased trees to customize your garden

### 🎮 **Garden Pages**
- Main landing page with authentication
- Personalized garden view with full 3D interaction
- Control panel for user settings
- Shop interface for unlockables
- Foundation explorer for deep activity analysis

## 🛠️ Tech Stack

- **Framework**: SvelteKit (v2.49.1) + Vite (v7.2.6)
- **3D Graphics**: Three.js (v0.182.0) via Threlte (v8.3.1)
- **Styling**: Tailwind CSS (v4.1.17)
- **Database**: Supabase (PostgreSQL)
- **Authentication**: Facebook OAuth via Supabase
- **Language**: TypeScript (v5.9.3)
- **Component Library**: Svelte 5 (v5.45.6)

## 🚀 Getting Started

### 1) Install Dependencies

```sh
npm install
```

### 2) Configure Environment Variables

This app requires environment variables for Supabase and Facebook OAuth.

Update the `.env` file with your actual credentials:

- `PUBLIC_SUPABASE_URL` — Your Supabase project URL (from https://app.supabase.com)
- `PUBLIC_SUPABASE_ANON_KEY` — Your Supabase anonymous key
- `PUBLIC_FACEBOOK_APP_ID` — Your Facebook App ID (from https://developers.facebook.com/apps)

**Important:** The `.env` file contains placeholder values. Replace them with your actual credentials. Never commit real credentials to version control.

### 3) Set Up Database

The database schema is located in `supabase/schema.sql`. Import this schema into your Supabase project to set up the required tables:

- `users` - User profiles and metadata
- `user_goals` - Goal tracking data
- `user_realms` - Purchased realm ownership
- Milestone tracking and rune points

### 4) Run the Development Server

```sh
npm run dev
```

The app will be available at `http://localhost:5173`

## 📝 Scripts

- `npm run dev` — Start development server
- `npm run build` — Build for production
- `npm run preview` — Preview production build locally
- `npm run check` — Run TypeScript and Svelte checks
- `npm run check:watch` — Run checks in watch mode

## 📁 Project Structure

```
src/
├── components/          # Reusable Svelte components
│   ├── TreeScene.svelte       # Main 3D tree visualization
│   ├── RealmJournal.svelte    # Realm information display
│   ├── MilestonesPanel.svelte # Achievement tracking
│   ├── WeatherSystem.svelte   # Dynamic weather effects
│   └── ...                    # 14+ specialized components
├── lib/
│   ├── data/            # Static data (trees, realms, onboarding)
│   ├── services/        # External services (Facebook auth)
│   ├── utils/           # Utility functions (goals, realms, weather)
│   └── supabaseClient.ts
├── routes/              # SvelteKit routes
│   ├── +page.svelte         # Landing page
│   ├── garden/+page.svelte  # Main garden view
│   ├── shop/+page.svelte    # Shop interface
│   └── control-panel/       # User settings
└── static/model/        # 3D models (trees, leaves)
```

## 🔐 Environment Setup

This project uses a `.env` file for configuration. Before running:

1. Open `.env` and replace all placeholder values with your actual credentials
2. **Never commit real credentials** - the `.env` file is gitignored to protect sensitive data
3. Keep your `.env` file private and secure

### Required Credentials

- **Supabase**: Create a project at [supabase.com](https://supabase.com)
- **Facebook App**: Create an app at [developers.facebook.com](https://developers.facebook.com)
  - Configure Facebook Login product
  - Add OAuth redirect URIs for your domain
  - Request appropriate permissions for user activity data

## 🎮 How It Works

1. **Authenticate** - Log in with Facebook OAuth
2. **Onboarding** - Answer mythological questions to discover your realm
3. **Import Data** - Connect your Facebook activity history
4. **Watch Your Tree Grow** - Activity becomes leaves and branches
5. **Earn Rune Points** - Complete milestones based on your engagement
6. **Customize** - Purchase new trees and realms in the shop
7. **Explore** - Navigate between the 9 realms and view detailed analytics

## 🌟 Key Concepts

- **Leaves**: Represent individual social interactions and activities
- **Realms**: Nine Norse worlds with unique themes and visual effects
- **Rune Points**: In-game currency earned through milestones
- **Foundations**: Analytical categories for activity types
- **Milestones**: Achievements based on activity patterns
- **Tree Models**: Different aesthetic styles for your tree visualization

## 📄 License

Private project - All rights reserved

---

*"From the roots of data, the tree of insight grows."*
