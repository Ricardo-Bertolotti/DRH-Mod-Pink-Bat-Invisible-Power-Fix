package mods.pink_bat_invisible_power_fix;

import actor.ActorGameObject;
import brain.gameObject.GameObject;
import facade.DBFacade;
import mods.api.Context;
import mods.api.Mod;
import openfl.display.DisplayObject;
import openfl.events.Event;
import openfl.geom.Vector3D;
import starling.display.DisplayObjectContainer as StarlingContainer;
import starling.events.Event as StarlingEvent;

/**
 * Two powers of the game are never seen:
 *
 * - The ice bolt thrown by the Mini Boss Imp (the pink bat), Ice Specters and Harassment Specters: its
 *   projectile symbol is an ice ring whose three frames are empty, while the same ring in the effects
 *   library has its images. So the bolt hits and freezes, but is never seen. While one of those monsters
 *   is alive, this listens for pieces joining the sorted GPU layer; when one is an ice bolt that draws
 *   nothing, it adds the effects library's ice ring to it, once. The ring is static (in no juggler: no
 *   per-frame work) and leaves with the bolt, since the game disposes the bolt and its children.
 *
 * - The pink bat's pulse: on its first frame it freezes everyone within 500 of the bat, before its ice
 *   bolts fly, and its only art is the small charge flash every charge attack has. Every other area
 *   attack of the game shows its area (frost nova, freeze ring, shockwave), so this plays the game's own
 *   frost nova on the bat, sized to the area, at that moment: when the game attaches an effect to the bat
 *   on the first frame of its ice throw. Only the pulse does that (its normal spear throw attaches
 *   nothing), and the nova is the game's pooled effect, freed by the game when it ends.
 */
class Main extends Mod {
	static final SHOOTERS = ["MINI_BOSS_IMP", "BLUE_SPECTER", "HARASSMENT_SPECTER", "EN_INFINITE_HARASSMENT_SPECTER"];

	/** The monster whose pulse freezes an area with no art. */
	static inline final PULSER = "MINI_BOSS_IMP";

	static inline final BOLT = "StarlingProjectileRenderer_db_fx_icebolt_";

	/** The game's effects library, always loaded. */
	static inline final ATLAS = "db_fx_library";

	static inline final RING_SYMBOL = "Charge Specter/charge Ice/db_fx_specterIceRing";

	static inline final RING_NAME = "pink_bat_invisible_power_fix_ring";

	/** The ring's size inside the bolt in the game's own (empty) bolt art. */
	static inline final RING_SCALE = 0.855;

	/** The GPU layer projectiles are drawn in. */
	static inline final SORTED_LAYER = 20;

	static inline final FX_PATH = "Resources/Art2D/FX/db_fx_library";

	static inline final NOVA = "db_fx_frostNova";

	/** The nova's art reaches about 380 from its centre: this brings it to the pulse's 500. */
	static inline final NOVA_SCALE = 1.3;

	/** The pulse's animation, started on its first frame. */
	static inline final PULSE_ANIM = "throwIceSpear";

	/** A pulse lasts 45 frames: one nova per pulse, even when the game attaches more to the bat. */
	static inline final PULSE_SECONDS = 1.5;

	var ctx:Context;

	var facade:Null<DBFacade>;

	/** The ice bolt shooters alive, held only until they are gone. */
	var shooters:Array<GameObject> = [];

	/** The layer listened to while a shooter lives, else null. */
	var layer:Null<StarlingContainer>;

	/** One reference, so the listener removed is the one added. */
	var onAddedListener:StarlingEvent->Void;

	/** The pink bats alive and the root each one is listened on, held only until they are gone. */
	var pulsers:Array<ActorGameObject> = [];

	var pulserRoots:Array<DisplayObject> = [];

	/** When each pink bat last showed its nova (seconds), by the same index. */
	var pulsed:Array<Float> = [];

	var onBatChildListener:Event->Void;

	var drawn = 0;

	var novas = 0;

	override public function init(ctx:Context):Void {
		this.ctx = ctx;
		onAddedListener = onAdded;
		onBatChildListener = onBatChild;
		ctx.core.onObjectReady(function(object:GameObject) {
			var actor = Std.downcast(object, ActorGameObject);
			if (actor == null || actor.actorData == null || actor.actorData.gMActor == null)
				return;
			var constant = actor.actorData.gMActor.Constant;
			if (SHOOTERS.indexOf(constant) < 0)
				return;
			shooters.push(object);
			listen();
			if (constant == PULSER)
				watchPulse(actor);
		});
		ctx.core.onObjectGone(function(object:GameObject) {
			if (!shooters.remove(object))
				return;
			var i = pulsers.indexOf(cast object);
			if (i >= 0)
				unwatchPulse(i);
			if (shooters.length == 0)
				unlisten();
		});
	}

	override public function ready(ctx:Context):Void {
		facade = ctx.core.facade;
	}

	override public function dispose():Void {
		shooters = [];
		while (pulsers.length > 0)
			unwatchPulse(pulsers.length - 1);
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
		if (drawn > 0 || novas > 0)
			ctx.log("showed " + drawn + " ice bolts and " + novas + " area freezes");
		drawn = 0;
		novas = 0;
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

	/** The game attaches its effects to the bat's root: listen there, on that bat only. */
	function watchPulse(bat:ActorGameObject):Void {
		var view = bat.actorView;
		if (view == null || view.root == null || pulsers.indexOf(bat) >= 0)
			return;
		view.root.addEventListener(Event.ADDED, onBatChildListener);
		pulsers.push(bat);
		pulserRoots.push(view.root);
		pulsed.push(-PULSE_SECONDS);
	}

	function unwatchPulse(i:Int):Void {
		pulserRoots[i].removeEventListener(Event.ADDED, onBatChildListener);
		pulsers.splice(i, 1);
		pulserRoots.splice(i, 1);
		pulsed.splice(i, 1);
	}

	/** An effect joined a bat: on the first frame of its ice throw, that is the pulse. */
	function onBatChild(event:Event):Void {
		var child = Std.downcast(event.target, DisplayObject);
		var i = child == null ? -1 : pulserRoots.indexOf(child.parent);
		if (i < 0)
			return;
		var bat = pulsers[i];
		var view = bat.actorView;
		if (view == null)
			return;
		if (view.currentAnim != PULSE_ANIM || view.bodyAnimRenderer == null || view.bodyAnimRenderer.currentFrame > 1)
			return;
		var now = haxe.Timer.stamp();
		if (now - pulsed[i] < PULSE_SECONDS)
			return;
		pulsed[i] = now;
		// Next tick: the game is still attaching its own effect to this root.
		haxe.Timer.delay(function() showNova(bat), 0);
	}

	function showNova(bat:ActorGameObject):Void {
		if (pulsers.indexOf(bat) < 0 || bat.distributedDungeonFloor == null || bat.distributedDungeonFloor.effectManager == null)
			return;
		bat.distributedDungeonFloor.effectManager.playEffect(DBFacade.buildFullDownloadPath(FX_PATH), NOVA, new Vector3D(0, 0, 0), bat, true, NOVA_SCALE);
		novas++;
	}
}
