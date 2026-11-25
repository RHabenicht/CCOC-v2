# Upstream 1.6.1 audit

Source: ccoc-161-source.zip, 78 entries, dated June 2004. Original application title: Cybercat's Cyberdecks Online Catalog. Preserve MPL 1.1 notices on imported or derived files.

## Confirmed defects and audit targets

- Terminal_Engine.pas sums costs using integer pointer casts and fixed 8-byte record offsets. Replace with explicit named fields before any 64-bit build.
- Cold ASIST pricing uses truncating integer division; Matrix pp. 66–67 specify rounding up for odd MPCP.
- ICCM pricing uses a constant software rating of 8; the custom-order rule uses MPCP for unrated components. Verify against the component table.
- ValidateTerminal checks persona ceilings and total but does not reject negative inputs or distinguish legal terminal requirements.
- Verify I/O, icon, response increase, FUP, wireless and hardening rules against Matrix before porting.
- Separate hardware, software, installation and external peripherals; avoid double counting.
- Original 2check.txt flags satellite-interface cost and wireless FUP questions. Resolve using sourcebook rather than guessing.
- Original COM/SIFF and XML dependencies require separate compatibility assessment.
- Preserve stock-deck, construction, programming, utility, IC, frame and worm scope.

Original archive remains available locally; complete upstream import is pending because the runtime has no direct GitHub network route. No legacy build has been compiled.
