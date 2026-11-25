# CCOC-v2

Update of Cybercat's Cyberdecks Online Catalog for Shadowrun Third Edition, targeting Windows 10/11.

**Updated and maintained by RHabenicht.**

## Upstream

Original developers: cgrushko and venndigram. Original project: https://sourceforge.net/projects/ccoc/ .
The original 1.61 archive has been imported under `upstream/1.61`, preserving its MPL 1.1 license and notices. The Python rules and desktop preview are a separate implementation.

## Run the development preview

Install Python 3.12 with Tk support. From the repository root:

```sh
python app.py
python -m unittest discover -s tests -v
```

Current preview includes standard custom-order pricing, stock decks, individual hardware construction tasks, C2 component pricing, utility sizing and option calculations, programming plans, base frame/agent/IC construct sizing, integrated utility and accessory inventory, JSON project save/load, text export and partial legacy XML conversion.

The native version-2 project format includes deck inventory. Version-1 projects remain readable.

## Rules sources

Shadowrun, Third Edition; Matrix (FanPro 7909). The rules engine uses Matrix expanded rules. Published table/example conflicts are documented in source comments and tests. No rulebook PDFs are distributed.

## Remaining before release

Full legacy parity, complete equipment and legal-terminal catalogs, integrated from-scratch and partial construction project workflows, optical chip encoding, remaining program/core options and upgrades, complete legacy data conversion, GUI and Windows installer testing. Do not treat this development preview as a finished release.

Original CCOC 1.61 licensing is retained in the upstream directory.
