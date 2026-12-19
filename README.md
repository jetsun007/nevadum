# Nevadum — Jura, Switzerland and the Alps for Falcon BMS 4.38

Fly over the Jura, Lake Geneva, the Swiss plateau and Mont Blanc. **Alpha**: it is unfinished, and we say where.

> **0.1.3 installs even if your BMS already has extra 3D models.** Our own models now live inside `Data\Add-On Nevadum`, not in the shared BMS folder; updating moves them there. Thanks to Arty for the report. If you are still on 0.1.0 or 0.1.1, update before you land at Luxeuil: an invisible box used to cover the runway.

## Install

1. You need Falcon BMS **4.38.2**, on an NTFS disk, with Korea installed. The optional 16K photos of Korea are not needed.
2. Download `Nevadum.cmd` and `Nevadum.ps1` into the same folder, then double-click `Nevadum.cmd`.
3. In the BMS launcher, choose the theater **Nevadum**.

Double-click `Nevadum.cmd` again whenever you like: it looks for a new version, downloads only what changed, and asks before doing anything.

If Nevadum appears twice in the BMS launcher after an update, download `Nevadum.ps1` again and run it once. Your installation stays as it is.

| In PowerShell | |
|---|---|
| `.\Nevadum.ps1 -Check` | only look |
| `.\Nevadum.ps1 -Rollback` | back to the version before the last update |
| `.\Nevadum.ps1 -Remove` | remove it; your saved games and any file you changed are kept, in `Data\Nevadum saved games` |
| `.\Nevadum.ps1 -BmsDir "D:\Falcon BMS 4.38"` | if BMS is not found |

**Your Korea is never changed.** Everything we add goes into one folder, `Data\Add-On Nevadum`, plus one line in `Theater.lst`. The script links or copies your own BMS files and applies our changes to the copies. The links are the big Korean photo tiles (`.dds` in `NewTerrain`), to save about 30 GB: edit one in place and Korea changes too, so replace the file instead. It downloads no original BMS file, runs nothing it downloads, and needs no administrator rights. It is plain text: read it first if you wish.

## What is there

- Relief of the whole 1024 x 1024 km square, at 31 m.
- Satellite photos over the Jura, Switzerland and the Alps.
- Luxeuil air base (LFSX), moved from a Korean base of the same shape.
- A 30 m Montbéliarde cow on a wheel of cheese, south of the Luxeuil runway. She is cleared to stay.
- Five scanned Mirage 2000s in our own colors beside the runway, and a stone with the name of the base.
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
- **The giant cow** at Luxeuil: [Plastic cow - statue](https://sketchfab.com/3d-models/plastic-cow-statue-3f89ba2899194ed2beb521e637e9a0a1) by 3dhdscan, CC BY 4.0, cut from its base and repainted as a Montbéliarde.
- **The Mirage 2000s** at Luxeuil: [M2000](https://sketchfab.com/3d-models/m2000-92e8859585ac46a29ed397d4a680828c) by KALLISTO.net, CC BY 4.0, simplified, canopy rebuilt, repainted.
- **Falcon BMS** by Benchmark Sims. Nevadum is a fan project, not endorsed by them or by any of the above. Free, and for non-commercial use only, like BMS itself.

Made by Didier, with Claude doing much of the digging and the scripts. ✌️
