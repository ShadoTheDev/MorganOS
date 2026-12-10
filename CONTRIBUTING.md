# Contributing to MorganOS

## Principles

1. **No fake functionality:** Every UI and service must connect to real system backends.
2. **Respect upstream licenses:** Never copy proprietary code, branding, or assets (e.g., FlowOS, Windows, macOS).
3. **Preserve Arch & KDE compatibility:** Integrate with `pacman`, `systemd`, `journald`, and KDE Plasma rather than replacing them unnecessarily.
4. **Test before claiming:** Clearly distinguish implemented, partially implemented, planned, and experimental features.

## Workflow

1. Create a feature branch from `main`.
2. Keep changes modular within `archiso/`, `base/`, `desktop/`, `apps/`, `compat/`, or `scripts/`.
3. Run `./scripts/validate-profile.py` and component unit tests before opening a pull request.
4. Update `CHANGELOG.md` and relevant documentation for architectural or user-facing changes.
