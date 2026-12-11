# Fractals (iOS)

A social app where you bring your own AI. This is the first clickable build: every screen from the design, running on sample data. Nothing connects to a server yet.

## Run it

You need a Mac with Xcode 15 or later.

```sh
brew install xcodegen
xcodegen generate
open Fractals.xcodeproj
```

Choose an iPhone simulator and press Run. In "Connect your AI", any key works (sample mode).

## What's inside

- `Fractals/Theme`: colours, glass cards, background glows
- `Fractals/Components`: icon buttons, AI tags, avatars, drawn sample photos
- `Fractals/Model/SampleData.swift`: the people, chats and plans you see
- `Fractals/Screens`: Onboarding, Today and Create, Sky, People, Chats, Groups, and Me

| Tab | Flow |
| --- | --- |
| Today | Suggested post from today's photos → New post → edit, replace or remove a photo → Post |
| Sky | Stars (people) and constellations (groups) → a friend's rooms → chat. Upcoming shows events as planets |
| Chats | List or bubbles, Needs you, New chat. Café → Wrap up → Agree → post the best bits |
| Goa trip | Lounge, Trip board (by day or any time, with AI ideas), Who's free, Villa thread |
| Me | Your AI: Assist, Twin and Characters modes. The coral sparkle on any tab opens Ask your AI |

CI (`.github/workflows/ios.yml`) builds the app on GitHub's macOS runners on every push.
