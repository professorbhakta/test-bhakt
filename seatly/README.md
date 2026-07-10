# Seatly (working name)

> **Working title — we may rename later.**  
> Tagline direction: *Asaan sawari — know before you board.*

GSRTC-first demo: passenger awareness + modern conductor ETM (seat-first).

**Not affiliated with GSRTC.** Demo data + simulated UPI only.

## Product rules (v0.1)

| Role | What you can do |
|------|-----------------|
| **Passenger** | From → to search · line-up + timings · seats left / full + standing · **track only if seat confirmed** |
| **Conductor** | Open trip · **seat map first** · tap seat → payment · **standing** when seats full |

## Run

```bash
cd seatly
flutter pub get
flutter run
```

Bottom tabs switch **Passenger** / **Conductor**.

### Demo tips

- Passenger: search **Ahmedabad → Vadodara** to see services.
- Demo PNR `ST9X2K1` unlocks **Track** on `EXP-1101`.
- Conductor: open a trip, tap a **green** seat → pay sheet; fill all seats to enable **Standing**.

## Stack

Flutter · Riverpod · Hive (local) · qr_flutter (demo UPI)

## Rename later

Package/folder is `seatly`. When you lock a final brand, we rename app label, bundle id, and README in one pass.

## License

Private / personal.
