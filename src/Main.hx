package mods.pink_bat_invisible_power_fix;

import actor.ActorGameObject;
import brain.gameObject.GameObject;
import facade.DBFacade;
import mods.api.Context;
import mods.api.Mod;
import starling.display.DisplayObjectContainer as StarlingContainer;
import starling.events.Event as StarlingEvent;

/**
 * The ice bolt thrown by the Mini Boss Imp (the pink bat), Ice Specters and Harassment Specters has no
 * art in the game: its projectile symbol is an ice ring whose three frames are empty, while the same
 * ring in the effects library has its images. So the bolt hits and freezes, but is never seen.
 *
 * While one of those monsters is alive, this listens for pieces joining the sorted GPU layer; when one
 * is an ice bolt that draws nothing, it adds the effects library's ice ring to it, once. The ring is
 * static (in no juggler: no per-frame work) and leaves with the bolt, since the game disposes the bolt
 * and its children. When the last of those monsters is gone, the listener goes too.
 */
class Main extends Mod {
	static final SHOOTERS = ["MINI_BOSS_IMP", "BLUE_SPECTER", "HARASSMENT_SPECTER", "EN_INFINITE_HARASSMENT_SPECTER"];

	static inline final BOLT = "StarlingProjectileRenderer_db_fx_icebolt_";

	/** The game's effects library, always loaded. */
	static inline final ATLAS = "db_fx_library";

	static inline final RING_SYMBOL = "Charge Specter/charge Ice/db_fx_specterIceRing";

	static inline final RING_NAME = "pink_bat_invisible_power_fix_ring";

	/** The ring's size inside the bolt in the game's own (empty) bolt art. */
	static inline final RING_SCALE = 0.855;

	/** The GPU layer projectiles are drawn in. */
	static inline final SORTED_LAYER = 20;

	var ctx:Context;

	var facade:Null<DBFacade>;

	/** The ice bolt shooters alive, held only until they are gone. */
	var shooters:Array<GameObject> = [];

	/** The layer listened to while a shooter lives, else null. */
	var layer:Null<StarlingContainer>;

	/** One reference, so the listener removed is the one added. */
	var onAddedListener:StarlingEvent->Void;

	var drawn = 0;

	override public function init(ctx:Context):Void {
		this.ctx = ctx;
		onAddedListener = onAdded;
		ctx.core.onObjectReady(function(object:GameObject) {
			var actor = Std.downcast(object, ActorGameObject);
			if (actor == null || actor.actorData == null || actor.actorData.gMActor == null)
				return;
			if (SHOOTERS.indexOf(actor.actorData.gMActor.Constant) < 0)
				return;
			shooters.push(object);
			listen();
		});
		ctx.core.onObjectGone(function(object:GameObject) {
			if (shooters.remove(object) && shooters.length == 0)
				unlisten();
		});
	}

	override public function ready(ctx:Context):Void {
		facade = ctx.core.facade;
	}

	override public function dispose():Void {
		shooters = [];
		unlisten();
	}

	function listen():Void {
		if (layer != null || facade == null || facade.starlingLayerManager == null)
			return;
		layer = facade.starlingLayerManager.getLayer(SORTED_LAYER);
		if (layer != null)
			layer.addEventListener(StarlingEvent.ADDED, onAddedListener);
	}

	function unlisten():Void {
		if (layer != null)
			layer.removeEventListener(StarlingEvent.ADDED, onAddedListener);
		layer = null;
		if (drawn > 0)
			ctx.log("showed " + drawn + " ice bolts");
		drawn = 0;
	}

	/** A piece joined the layer: an ice bolt gets its ring. */
	function onAdded(event:StarlingEvent):Void {
		var bolt = Std.downcast(event.target, StarlingContainer);
		if (bolt == null || bolt.parent != layer || bolt.name == null || !StringTools.startsWith(bolt.name, BOLT))
			return;
		// Back on stage with its ring already, or drawn by the game itself (a later game update): stay out.
		if (bolt.getChildByName(RING_NAME) != null || bolt.width > 0)
			return;
		var ring = facade.assetLoadingComponent.createAnimationFromAtlas(ATLAS, RING_SYMBOL);
		if (ring == null)
			return;
		ring.name = RING_NAME;
		ring.scaleX = ring.scaleY = RING_SCALE;
		ring.touchable = false;
		bolt.addChild(ring);
		drawn++;
	}
}
