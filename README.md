# Pink Bat Invisible Power Fix

A mod for [Dungeon Rampage Haxe](https://github.com/Tutez64/Dungeon-Rampage-Haxe), made from [DRH-Mods-Template](https://github.com/Tutez64/DRH-Mods-Template).

<!-- drh:show -->
The ice bolts thrown by the pink bat (Mini Boss Imp), Ice Specters and Harassment Specters are invisible in the game: they hit and freeze you, but nothing is drawn. Their art is empty in the game's projectile library.

With this mod, each ice bolt shows the game's own ice ring (the same ring the charge-up effect uses), so you can see it coming and dodge it.

Nothing to set. Display only: the bolts' path, speed and damage are unchanged and nothing is sent to the server. It only listens while one of those monsters is alive, adds the ring once per bolt and keeps nothing after; if a game update brings the bolt's art back, the mod leaves it alone.
<!-- /drh:show -->

## License

GPL-3.0, see [LICENSE](LICENSE).
