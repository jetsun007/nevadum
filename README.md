# Nevadum — Jura, Switzerland and the Alps for Falcon BMS 4.38

Fly over the Jura, Lake Geneva, the Swiss plateau and Mont Blanc. **Alpha**: it is unfinished, and we say where.

> **Known problem in 0.1.1 and 0.1.0: please do not land at Luxeuil yet.** Our buildings there share one huge invisible collision box, and it covers the runway: a normal landing can destroy your aircraft. We have not checked takeoff from there, so start in the air. Very low flight over our towns may end the same way. The fix is being tested for 0.1.2. Sorry for the bent F-16s!

## Install

1. You need Falcon BMS **4.38.2**, on an NTFS disk, with Korea installed. The optional 16K photos of Korea are not needed.
2. Download `Nevadum.cmd` and `Nevadum.ps1` into the same folder, then double-click `Nevadum.cmd`.
3. In the BMS launcher, choose the theater **Nevadum**.

Double-click `Nevadum.cmd` again whenever you like: it looks for a new version, downloads only what changed, and asks before doing anything.

| In PowerShell | |
|---|---|
| `.\Nevadum.ps1 -Check` | only look |
| `.\Nevadum.ps1 -Rollback` | back to the version before the last update |
| `.\Nevadum.ps1 -Remove` | remove it; your saved games are kept |
| `.\Nevadum.ps1 -BmsDir "D:\Falcon BMS 4.38"` | if BMS is not found |

**Your Korea is never changed.** The script links or copies your own BMS files and applies our changes to the copies. It downloads no original BMS file, runs nothing it downloads, and needs no administrator rights. It is plain text: read it first if you wish.

## What is there

- Relief of the whole 1024 x 1024 km square, at 31 m.
- Satellite photos over the Jura, Switzerland and the Alps.
- Luxeuil air base (LFSX), moved from a Korean base of the same shape.
- Besançon and its Citadel, Nyon, Yvoire, the castles of Joux, Gruyères and Chillon, the Geneva fountain, and a statue of Guru Rinpoche on Lake Geneva.

## What is missing

- Every other airfield, and almost every place name, is still Korean, sometimes halfway up a mountain.
- The campaigns are the Korean ones. They load; nobody has flown one through.
- City lights at night are Korean. The ground is photographed at about 13 m: lovely from high up, soft down low.

## Credits

- **Relief**: Copernicus DEM GLO-30. © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018, provided under COPERNICUS by the European Union and ESA; all rights reserved.
- **Ground photos**: Sentinel-2 cloudless 2016, https://s2maps.eu, by EOX IT Services GmbH (contains modified Copernicus Sentinel data 2016), CC BY 4.0. Colors adjusted.
- **Ground types**: © ESA WorldCover project 2021, contains modified Copernicus Sentinel data (2021) processed by the ESA WorldCover consortium, CC BY 4.0; Buchhorn et al., Copernicus Global Land Service: Land Cover 100m, 2019, CC BY 4.0.
- **Planning map**: drawn from the relief and photos above, with borders and towns from Natural Earth (public domain).
- **French buildings and photos**: IGN, BD TOPO and BD ORTHO, Licence Ouverte Etalab 2.0.
- **Nyon and Chillon**: swissBUILDINGS3D, swissALTI3D, © swisstopo.
- **Scans**, simplified and placed on our relief: *Guru Rinpoche* by [episch3096](https://sketchfab.com/3d-models/none-d329a9419c9047679762b032d00e0ec3), *Fort de Joux* by [pierre391](https://sketchfab.com/3d-models/none-e717f0b5179844be8ff5f1e418598b45), *Gruyères* by [VirtualPhoto3D](https://sketchfab.com/3d-models/none-a2ccd6f349a548e19ad18c8bbc25ddc7), all CC BY 4.0.
- **Falcon BMS** by Benchmark Sims. Nevadum is a fan project, not endorsed by them or by any of the above. Free, and for non-commercial use only, like BMS itself.

Made by Didier, with Claude doing much of the digging and the scripts. ✌️
