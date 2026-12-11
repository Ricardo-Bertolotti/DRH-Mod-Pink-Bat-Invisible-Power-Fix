# Pink Bat Invisible Power Fix

A mod for [Dungeon Rampage Haxe](https://github.com/Tutez64/Dungeon-Rampage-Haxe), made from [DRH-Mods-Template](https://github.com/Tutez64/DRH-Mods-Template).

<!-- drh:show -->
The pink bat (Mini Boss Imp) has two powers you never see coming:

- **Ice bolts**: the bolts it throws, like those of Ice Specters and Harassment Specters, are invisible: they hit and freeze you, but their art is empty in the game's projectile library. With this mod each bolt shows the game's own ice ring, so you can see it coming and dodge it.
- **Area freeze**: when it starts its pulse, the pink bat freezes everyone close to it at once, before any bolt flies, and the game draws only a small flash. Every other area attack in the game shows its area, so this mod plays the game's own frost nova around the bat, sized to that area, at that moment: you see what froze you.

Nothing to set. Display only: no attack's reach, speed, timing or damage changes, nothing is shown before the game's attack starts, and nothing is sent to the server. It only listens while one of those monsters is alive, and keeps nothing after; if a game update brings the bolt's art back, the mod leaves it alone.
<!-- /drh:show -->

## Changelog

- **1.1.0**: the pink bat's area freeze now shows the game's frost nova around the bat; made for DRH 20 and mod API 1.7.
- **1.0.0**: first release: the invisible ice bolts show their ice ring.

## License

GPL-3.0, see [LICENSE](LICENSE).
