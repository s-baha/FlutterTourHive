# 2026-10-05

## TourHive — full functional audit (user-provided, verified against source)
Project at /Users/daullife/Documents/FlutterTourHive. Russian UI, Firebase Auth + RTDB + FCM.

### Working
- Login (email/pass, snackbar errors) — no forgot-password, no email validation
- Register → users/{uid} (name, surname, email, friends) — no strength checks, UI English vs Russian app
- Home feed: all tours from tours/, notif bell w/ live badge (pending friend+tour requests); one-shot load, no refresh/search/sort
- Tour card: photo, dates+duration, budget, occupancy, route timeline, includes, expand/collapse; Join → requests/{tourId}/{uid} w/ dup check + status button; Subscribe → friend req to guide
- Notifications: live stream of pending, tap→page
- Profile: role switch Tourist/Organizer → DB; counters; logout. ⚠️ counters poll in while(true) every 2s (should be onValue); placeholder avatar/header
- Edit profile: name/surname/birth/country/gender/contacts/about/languages ✅
- My Tours tourist: accepted, filters Все/Будущие/Текущие/Завершённые, pull-to-refresh
- My Tours organizer: own tours, edit (upcoming only), delete, participants. ⚠️ delete orphans plannedTours/requests
- Tour requests: accept/reject w/ group-size limit → plannedTours
- Friend requests: mutual accept / reject

### Broken / dead code
- **#1: "Добавить тур" opens static demo AddTourCard; real form openAddTourBottomSheet is commented out in profile_screen** — organizers can't create tours
- sendTourRequest() dead + bug (stores Future not name)
- organizer_personal_data.dart duplicate dead page; stray firebase_options.dart in screens/profile
- FCM: token requested, never saved to DB, nothing sends pushes (in-app badges only)
- Bottom nav: Избранное + Чаты commented out (2 tabs only)
- No friends list page (counter only); tourist can't cancel request/leave tour; organizer sees only pending (no history)
- Ratings hardcoded 5.0/0; every card downloads ALL plannedTours to count seats (heavy)

### User's priority list for new features
1. Re-wire Add Tour form (critical, ~one line)
2. Search/filter home feed (country, dates, budget)
3. Friends list page
4. Reviews & real ratings after tour completes
5. FCM pushes (save token → notify on accept/friend req)
6. Favorites tab, 7. Chat tourist↔organizer, 8. Avatar upload/reset password/email verify, 9. Cancel request/leave tour, 10. Request history

### Design status (checked today)
- App has NO design system — just default Material Colors.blue (#2196F3) everywhere
- User asked: can I draw in Figma? Answer: no write access to Figma files (API read-only). Plan: high-fidelity HTML mockups in phone frames → import to Figma via free html.to.design plugin if needed.
