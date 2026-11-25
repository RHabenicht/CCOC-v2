# CCOC-v2

Cybercat's Cyberdecks Online Catalog, updated for Shadowrun Third Edition and the Matrix sourcebook. Windows 10/11 (x64).

**Updated and maintained by RHabenicht.**

## Original project

Original developers: cgrushko and venndigram. Original project: https://sourceforge.net/projects/ccoc/ .

The original 1.61 source and MPL 1.1 license notices are preserved in `upstream/1.61`. The current desktop and rules modules are a separate implementation.

## Current development preview

- Dark, grouped-sidebar desktop interface with project cost summaries.
- Custom, stock and legal low-end cyberterminal configurations.
- Program, accessory and transmission hardware inventories with separate active and storage memory accounting.
- Component and whole-deck build estimates, optical chip encoding, cranial and cyberlimb quotes, salvage and upgrades.
- Utility, IC, worm, frame, agent and construct calculations, program options, programming suites and team programming.
- Character profiles, success tests, optional software quality and debugging tools.
- Native JSON files, text reports, partial legacy XML conversion, standard-deck and supported program XML export, and lossless archival of original XML.

Windows packages are available from successful installer builds in [Actions](https://github.com/RHabenicht/CCOC-v2/actions). Preview artifacts are retained for one day. They are not final releases or digitally signed installers.

## Run from source

Install Python 3.12 with Tk support, then run from the repository root:

```sh
python app.py
python -m unittest discover -s tests -v
```

The Windows packaging workflow freezes the application with PyInstaller, creates a per-user installer using Inno Setup, and verifies installation, startup and uninstallation.

## Rules and data

Sources: Shadowrun, Third Edition; Matrix (FanPro 7909). Published rule conflicts and implementation conventions are documented in the relevant modules. Rulebook PDFs are not distributed.

Native project version 2 preserves hardware, program and accessory records, icon ratings and descriptions, plus original XML archives; version 1 remains readable. Legacy UTF-8, UTF-16 and declared Windows-1252 XML are supported. Legacy migration is deliberately conservative: unsupported records are identified rather than silently reinterpreted. Legacy XML export is an interoperability snapshot, not a complete backup. Native JSON is the authoritative record.

## Release status

Development preview. Remaining work includes full rules and legacy feature-parity auditing, additional original-format migration, and user acceptance testing on Windows 10/11. The application does not claim full original-format compatibility.

