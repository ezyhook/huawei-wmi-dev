# Changelog

## 0.2 — Ubuntu baseline

- Preserve the upstream SBCM/GBCM battery charge mode patch by Eren Özen and local adaptations.
- Provide the read-only charge_mode_raw diagnostic attribute.
- Gate use of the charge mode interface on firmware support.
- Package the module with DKMS for Ubuntu 7.0.0-48-generic; retain kernel-specific checks and the original driver for comparison.

## 0.1 — historical experimental release

- Preserve the first local battery charge control experiment, its baseline and patch.
- Superseded by 0.2.

## Repository import

- Archive the original files unchanged, preserve upstream attribution and GPL v2 text, add a checksum manifest, and document verified scope and portability limitations.
