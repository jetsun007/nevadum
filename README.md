# Nevadum — Jura, Switzerland and the Alps for Falcon BMS 4.38

Fly over the Jura, Lake Geneva, the Swiss plateau and Mont Blanc. **Alpha**: it is unfinished, and we say where.

> **New in 0.2.6**: you want your house in Nevadum? Just ask. We can now build it in 3D: the right place, the right shape, the right height and the right roof. Only you will know it is yours: https://jetsun007.com/nevadum/requests/. Also new: Fontain with its real buildings, half-timbered houses in Alsace, chalets in the Alps, the Pont du Gard, an MQ-9 to watch at Beaurepaire, and a small settings window, see below. To update, download the four files of step 2 again, then run `Nevadum.cmd`: about 6.5 MB from 0.2.4. Everything else is in the [release notes](https://github.com/jetsun007/nevadum/releases).

## Install

1. You need Falcon BMS **4.38.2**, on an NTFS disk, with Korea installed. The optional 16K photos of Korea are not needed. **16 GB of memory is the bare minimum: close everything else before you start BMS**, your browser first. On our 16 GB laptop, only 16 MB were left free for a moment while the theater loaded.
2. Download `Nevadum.cmd`, `Nevadum.ps1`, `Nevadum-settings.cmd` and `Nevadum-settings.ps1` into the same folder, then double-click `Nevadum.cmd`. The two `Nevadum-settings` files are the settings window.
3. In the BMS launcher, choose the theater **Nevadum**.

Double-click `Nevadum.cmd` again whenever you like: it looks for a new version, downloads only what changed, and asks before doing anything.

If Nevadum appears twice in the BMS launcher after an update, download `Nevadum.ps1` again and run it once. Your installation stays as it is.

| In PowerShell | |
|---|---|
| `.\Nevadum.ps1 -Check` | only look |
| `.\Nevadum.ps1 -Rollback` | back to the version before the last update |
| `.\Nevadum.ps1 -Remove` | remove it; your saved games and any file you changed are kept, in `Data\Nevadum saved games` |
| `.\Nevadum.ps1 -BmsDir "D:\Falcon BMS 4.38"` | if BMS is not found |

**Your Korea stays as it was, with one exception.** Everything we add goes into one folder, `Data\Add-On Nevadum`, plus one line in `Theater.lst`. The exception: this version also changes how rain is drawn, in every theatre; the original file is saved and put back when you uninstall. The script links or copies your own BMS files and applies our changes to the copies. The links are the big Korean picture files (`.dds` in `NewTerrain` and `Korea\Texture`), to save about 30 GB: edit one in place and Korea changes too, so replace the file instead. It downloads no original BMS file, runs nothing it downloads, and needs no administrator rights. It is plain text: read it first if you wish.

## The cow, the Eiffel Tower and the rest, on or off

Double-click `Nevadum-settings.cmd`: a small window shows one box per switch. Close BMS, choose, and click "Save and apply": `Nevadum.ps1` opens, says what will change, and asks before doing it.

| Switch | What it turns on or off |
|---|---|
| `cow` | the cow of Luxeuil, her wheel of cheese and her flag |
| `eiffel` | the Eiffel Tower |
| `pont-du-gard` | the Pont du Gard |
| `monuments` | the Citadel of Besançon, the castles of Joux, Chillon and Gruyères, the Grande Saline, the Geneva fountain |
| `towns` | our towns and villages in 3D, and the isolated farms around Luxeuil; bridges, airbases, half-timbered houses and chalets stay |

With the towns off, Fontain leaves only the ground and its trees; in Besançon, the photo of the city stays on the ground.

You can also do it by hand: open `Data\Add-On Nevadum\Nevadum-settings.txt` in your BMS folder (the installer writes it), change `on` to `off`, for example `cow = off`, save, close BMS and run `Nevadum.cmd` again. Each line works on its own, and `on` brings everything back. That file is yours: no update replaces it. If it is not there, download `Nevadum.ps1` again and run `Nevadum.cmd` once.

## A tip for sharper ground

BMS paints its own grass and rock textures over the ground photo, up to 12 km around you. They hide most of the detail of our sharp squares. To keep them close to the aircraft only, add this line to `User\Config\Falcon BMS User.cfg`:

```
set g_fNewTerrainProceduralDistance 1
```

It is in kilometres, and it changes every theater, not only Nevadum. **Nevadum never touches that file**: try it, and delete the line if you don't like it. To try it in flight, type `.gtdist 1` in the chat (Shift+T). Here is Nyon [before and after](https://raw.githubusercontent.com/jetsun007/bms-pictures/main/nevadum-nyon-before-after.jpg).

## A tip from TOPOLO: the Swiss F-5E

If you also have the Balkans theater, you already have a Swiss paint for the F-5E. Close BMS, go to `Data\Add-On Nevadum\Terrdata\Objects`, create a folder named `KoreaObj` there, and copy into it `4051.dds` and `1116.dds` from the `KoreaObj` folder of your Balkans theater. Copy them there and nowhere else: your Korea keeps its own. To go back, delete the folder you created. The two files belong to the Balkans theater, so they are not in our download. We don't have Balkans here and haven't tried it ourselves: tell us how it looks. Thank you, TOPOLO!

## What is there

- Relief of the whole 1024 x 1024 km square, at 31 m. The Eiger, Mönch and Jungfrau are drawn from finer Swiss data: a first try, thanks to acro's advice.
- Satellite photos over the Jura, Switzerland, the Alps and northern Italy, and sharp aerial photos, at about 4 m, from Besançon to Zurich and from Mont Blanc to the Eiger.
- The lights of the real towns at night, and nearly 6,000 real place names.
- A campaign, Comté against Gruyère: an early version, testers welcome. Campaign, then `COMTE VS GRUYERE`, and pick the squadron at Luxeuil.
- Luxeuil air base (LFSX), moved from a Korean base of the same shape.
- A 30 m Montbéliarde cow on a wheel of cheese, south of the Luxeuil runway. She is cleared to stay, and she is our mascot: until after the holidays, she is dressed as Santa. A Ukrainian flag flies next to her.
- Five scanned Mirage 2000s in French blue-grey, a sixth on a pylon by the western taxiway, and a stone with the name of the base.
- Thirty-four towns and villages with their real houses, among them Besançon and its Citadel, Pontarlier, Annecy, Chamonix, Geneva, Lausanne, Neuchâtel, Lucerne and Zermatt. Also the castles of Joux, Gruyères and Chillon, the Grande Saline of Salins-les-Bains, and the Geneva fountain.
- The Doubs in real water, from its spring to the Saône, with more than 200 bridges. In central Besançon, about 93 % of the loop is water now. A village of the Haut-Doubs has all its houses, and 16 Comtois farms of our own.
- The Eiffel Tower, at its real size, above Morteau. It is optional, see above.
- The Pont du Gard, at its real size, where it really stands. Gaston flew an F-16 under the big arch once, downstream. The river does not show under it, and we don't know yet what happens if you touch the stone: tell us. It is optional too.
- Fontain, south of Besançon, with its real buildings.
- Half-timbered houses in fifteen towns and villages of Alsace, and chalets in eleven places in the Alps, in place of Korean houses.
- Isolated farms around Luxeuil, placed from the IGN maps, in fifteen spots. We have looked at two of them in the game so far.
- Comtois farms in place of 454 Korean houses, most of them in Citers, Saulx and Étalans, the others in Le Russey, Les Fourgs, Gy, Septmoncel, Champlitte and Frasne. Since 0.2.6, 298 more.
- An MQ-9 to watch: tactical engagement `Milan-royal`, pick Ramp. It taxis and takes off from Beaurepaire on its own, about four minutes in.
- Multiplayer: two PCs have joined the `luxeuil` mission together, on the ramp only. Nobody has flown it together yet. Everyone needs Nevadum selected, and the host sits in the cockpit first.

## What is missing

- Every other airfield is still a Korean one, under a local name. 69 of the 87 have moved to flat ground; Menton is still on a slope, and a few mountain bases still have 100 to 150 ft of slope under them.
- Most buildings are still Korean.
- Nobody has flown a whole mission in our campaign yet. The opening film is the Korean one. The other campaigns are still the Korean ones.
- The BMS training and tactical missions are not in Nevadum: they were made for Korea, and they are still there, in the Korea theater. Ours are in the tactical engagements: `luxeuil`, `nyon`, `meiringen`, `a-leman` and `Milan-royal`. `luxeuil` and `meiringen` start at an airfield south-west of Turin, not at the base they are named after: you fly there. We have no mission that starts at Luxeuil yet.
- Away from the sharp squares, in Alsace, Ticino and Italy for example, the ground is photographed at about 13 m: lovely from high up, soft down low.

## Contributing

A plane, a paint scheme, a village, a mission: your work stays yours, with your name on it. [Here is how](contrib/README.md).

## Credits

- **Relief**: Copernicus DEM GLO-30. © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018, provided under COPERNICUS by the European Union and ESA; all rights reserved.
- **Ground photos**: Sentinel-2 cloudless 2016, https://s2maps.eu, by EOX IT Services GmbH (contains modified Copernicus Sentinel data 2016), CC BY 4.0. Colors adjusted.
- **Ground types**: © ESA WorldCover project 2021, contains modified Copernicus Sentinel data (2021) processed by the ESA WorldCover consortium, CC BY 4.0; Buchhorn et al., Copernicus Global Land Service: Land Cover 100m, 2019, CC BY 4.0.
- **Planning map**: drawn from the relief and photos above, with borders and towns from Natural Earth (public domain).
- **Place names**: GeoNames, https://www.geonames.org, CC BY 4.0.
- **French buildings and photos**: IGN, BD TOPO and BD ORTHO, Licence Ouverte Etalab 2.0.
- **Swiss aerial photos, borders, relief and buildings**: SWISSIMAGE, swissBOUNDARIES3D, swissBUILDINGS3D, swissALTI3D, © swisstopo.
- **Luxeuil air base**: layout © OpenStreetMap contributors, ODbL; colours from photos by A. Bourgeois P., Wikimedia Commons, CC BY 4.0.
- **The Grande Saline** of Salins-les-Bains: our own model from IGN BD TOPO footprints and heights; its stone from a photo by DimiTalen, CC0, Wikimedia Commons.
- **Comtois farms**: our own drawn models and textures, inspired by photos by Arnaud 25, CC BY-SA 3.0, Wikimedia Commons. Farm locations: IGN BD TOPO, and © OpenStreetMap contributors, ODbL.
- **The Eiffel Tower**: our own model and our own drawing; its measurements come from the French Wikipedia, CC BY-SA 4.0.
- **The Pont du Gard**: our own model and our own drawing; its measurements come from the French Wikipedia, CC BY-SA 4.0, its position from the IGN.
- **Scans**, simplified and placed on our relief: *Fort de Joux* by [pierre391](https://sketchfab.com/3d-models/none-e717f0b5179844be8ff5f1e418598b45), *Gruyères* by [VirtualPhoto3D](https://sketchfab.com/3d-models/none-a2ccd6f349a548e19ad18c8bbc25ddc7), all CC BY 4.0.
- **The giant cow** at Luxeuil: [Plastic cow - statue](https://sketchfab.com/3d-models/plastic-cow-statue-3f89ba2899194ed2beb521e637e9a0a1) by 3dhdscan, CC BY 4.0, cut from its base and repainted as a Montbéliarde; for Christmas 2026, dressed as Santa.
- **The Mirage 2000s** at Luxeuil: [M2000](https://sketchfab.com/3d-models/m2000-92e8859585ac46a29ed397d4a680828c) by KALLISTO.net, CC BY 4.0, simplified, canopy rebuilt, repainted; the one on the pylon has no landing gear.
- **Falcon BMS** by Benchmark Sims. Nevadum is a fan project, not endorsed by them or by any of the above. Free, and for non-commercial use only, like BMS itself.

Made by Didier, with Claude doing much of the digging and the scripts.
