# Pink Bat Invisible Power Fix

A mod for [Dungeon Rampage Haxe](https://github.com/Tutez64/Dungeon-Rampage-Haxe), made from [DRH-Mods-Template](https://github.com/Tutez64/DRH-Mods-Template).

<!-- drh:show -->
The pink bat (Mini Boss Imp) has two powers you never see coming:

- **Ice bolts**: the bolts it throws, like those of Ice Specters and Harassment Specters, are invisible: they hit and freeze you, but their art is empty in the game's projectile library. With this mod each bolt shows the game's own ice ring, so you can see it coming and dodge it.
- **Area freeze**: when it starts its pulse, the pink bat freezes everyone close to it at once, before any bolt flies, and the game draws only a small flash. Every other area attack in the game shows its area, so this mod plays the game's own frost nova around the bat, sized to that area, at that moment: you see what froze you.

**The powers in numbers** (from the game's own data; distances in game units: the pink bat moves 300 a second):

- **Pink bat (Mini Boss Imp)**: notices you within 450 and gives up beyond 1600; it keeps its distance. It uses its pulse when you are within 400 and it can see you, at most every 15 seconds.
  - **Area freeze**: everyone within 500 of the bat, at the very start of the pulse, about 0.4 seconds before the first bolts. It reaches farther than the bat's 450 detection range.
  - **Ice bolts**: 16 per pulse, in 4 waves of 4 about 0.4 seconds apart, each wave in four directions at right angles, turned halfway between the last wave's. Speed 500 a second, reach 1000, hit size 40.
  - **Each hit** (area or bolt): Frozen for 2 seconds (you cannot move) and Cold for 3 seconds (moving and attacking 35% slower).
- **Ice Specter**: notices you within 600; casts one ice bolt when you are within 400, at most every 5 seconds, after a visible charge-up. Each hit: Cold for 2 seconds (15% slower).
- **Harassment Specter** (Infinite dungeons): always chases you; casts one ice bolt when you are within 600, at most every 20 seconds. Speed 250 a second, reach 3000, hit size 60. Each hit: Frozen for 3.25 seconds (no control) and Cold for 6 seconds (90% slower).

Nothing to set. Display only: no attack's reach, speed, timing or damage changes, nothing is shown before the game's attack starts, and nothing is sent to the server. It only listens while one of those monsters is alive, and keeps nothing after; if a game update brings the bolt's art back, the mod leaves it alone.
<!-- /drh:show -->

## Changelog

- **1.1.0**: the pink bat's area freeze now shows the game's frost nova around the bat; the description lists each power's ranges, cooldowns and effects; made for DRH 20 and mod API 1.7.
- **1.0.0**: first release: the invisible ice bolts show their ice ring.

## License

GPL-3.0, see [LICENSE](LICENSE).
