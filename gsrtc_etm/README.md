# GSRTC ETM (Conductor Demo)

Flutter + Dart demo of a **conductor Electronic Ticketing Machine (ETM / e-BTM)** flow — inspired by GSRTC onboard ticketing & QR/UPI payments.

> **Not affiliated with GSRTC.** This is a personal learning / prototype app.  
> Payments are **simulated locally**. No real UPI settlement or GSRTC backend.

## What it does (v0.1)

| Feature | Status |
|---------|--------|
| Start duty (conductor ID, bus no, route) | ✅ |
| Sample ST-style routes & stops | ✅ |
| Issue ticket (from → to, passengers, fare) | ✅ |
| Cash payment | ✅ |
| UPI QR payment (demo QR) | ✅ simulated |
| Ticket history + cancel | ✅ |
| Today collection (cash / UPI / total) | ✅ |
| Offline local storage (Hive) | ✅ |
| Real GSRTC API / printer / live UPI | ❌ later / needs official access |

## Run

```bash
cd gsrtc_etm
flutter pub get
flutter run
```

Works on Android / iOS / web (web is fine for UI demo; real ETM is handheld Android).

## App flow

```text
Start duty → Home (collection summary)
          → Issue ticket (stops + pax + fare)
          → Payment (Cash or UPI QR)
          → Ticket saved locally
          → History / End duty
```

## Project structure

```
lib/
  app/           # Theme, providers
  core/
    models/      # Ticket, route, payment
    data/        # Sample routes
    storage/     # Hive ticket repository
  features/
    duty/        # Start duty
    home/        # Dashboard
    ticket/      # Issue + payment
    history/     # Ticket list
```

## Honest limits (spiral model)

**This demo can become:**
- Training UI for conductors
- Prototype for fare logic + offline queue
- Base for Bluetooth thermal printer later

**This cannot become official GSRTC without:**
- Corporation partnership / tender
- Certified payment gateway + merchant VPA
- Hardware (printer, rugged Android ETM)
- Backend sync, audit, depot settlement

## Next spiral ideas

1. Bluetooth thermal printer (ESC/POS)
2. Offline queue → sync when online
3. Real UPI deep-link / payment SDK (sandbox)
4. More routes / stage fare tables
5. Conductor PIN + shift report PDF

## License

Private / personal use.
