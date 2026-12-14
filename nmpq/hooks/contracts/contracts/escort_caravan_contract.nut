// Escort Caravan: one ambush per skull, spread along the road.
//  - 1 skull: 1 ambush, 2 skulls: 2, 3 skulls: 3, and a 4th on trips of 6+ days.
//    (A caravan's skulls come from the trip length: under 2 days, 2-4 days, 5+ days.)
//  - The first ambush sets out with the caravan. The next ones come as the caravan covers the road
//    (2 ambushes: at the start and halfway; 3: start, 1/3, 2/3; 4: start, 1/4, 1/2, 3/4), and each appears
//    ahead of the caravan. A new one waits until the previous one is beaten or far away, so they don't merge.
//  - Stolen Goods (a noble patrol) and Vampires bring a fight of their own: they count as one ambush
//    (there is always at least one ambush).
//  - All ambushes are at full strength (vanilla's formula).
//  - Vanilla's own ambush is switched off (its "enough combat" flag is set): the count above is everything.
//  - Who ambushes: the enemy faction whose camp is nearest to the ambush, as vanilla intends. Vanilla measured
//    goblins and orcs from the nearest *bandit* camp, so they showed up anywhere about two times in three.
//  - No goblin or orc ambushes during the first 20 days.
// Contracts already running when this version is installed keep the old behaviour.

::mod_nmpq.Caravan <- {
	EarlyDays = 20,			// no goblin or orc ambushes until this day (inclusive)
	LongTripDays = 6,		// 3-skull trips at least this long get a 4th ambush
	SpawnMinDist = 8,		// an ambush appears this many tiles from the caravan...
	SpawnMaxDist = 12,		// ...at most this many, on the destination's side
	WaitDistance = 15,		// the next ambush waits until the previous one is dead or at least this far from the company
	LastStretch = 8			// no new ambush once the caravan is this close to its destination
};

::mod_nmpq.HooksMod.hook("scripts/contracts/contracts/escort_caravan_contract", function(q) {
	// How many ambushes this contract gets (see the top of this file)
	q.NMPQ_getAmbushCount <- function()
	{
		local d = this.getDifficultyMult();
		local count = d < 0.9 ? 1 : (d <= 1.1 ? 2 : 3);	// the skulls (same thresholds as the contract's icon)
		if (count == 3)
		{
			local days = this.getDaysRequiredToTravel(this.m.Flags.get("Distance"), ::Const.World.MovementSettings.Speed * 0.6, true);
			if (days >= ::mod_nmpq.Caravan.LongTripDays)
				count = 4;
		}
		if (this.m.Flags.get("IsStolenGoods") || this.m.Flags.get("IsVampires"))
			count = ::Math.max(1, count - 1);
		return count;
	}

	// How far along the road the caravan is, 0.0 to 1.0 (straight-line distance to the destination)
	q.NMPQ_getProgress <- function()
	{
		local route = this.m.Flags.get("NMPQ_RouteTiles");
		if (route <= 0)
			return 0.0;
		local left = this.m.Caravan.getTile().getDistanceTo(this.m.Destination.getTile());
		return ::Math.maxf(0.0, ::Math.minf(1.0, 1.0 - left.tofloat() / route));
	}

	// True when the last ambush is beaten, gone, or far enough away that a new one won't join its fight
	q.NMPQ_isLastAmbushClear <- function()
	{
		if (!this.m.Flags.has("NMPQ_LastAmbushID"))
			return true;
		local party = ::World.getEntityByID(this.m.Flags.get("NMPQ_LastAmbushID"));
		if (party == null || !party.isAlive())
			return true;
		return party.getTile().getDistanceTo(::World.State.getPlayer().getTile()) >= ::mod_nmpq.Caravan.WaitDistance;
	}

	// Spawns the next ambush when it is due. _atStart: called as the caravan sets out (the contract is not "Running" yet)
	q.NMPQ_updateAmbushes <- function( _atStart = false )
	{
		local flags = this.m.Flags;
		if (!flags.has("NMPQ_Ambushes"))
			return;	// started before this version
		if (!_atStart && (this.m.ActiveState == null || this.m.ActiveState.ID != "Running"))
			return;
		if (this.m.Caravan == null || this.m.Caravan.isNull() || !this.m.Caravan.isAlive())
			return;
		if (this.m.Destination == null || this.m.Destination.isNull())
			return;

		local total = flags.get("NMPQ_Ambushes");
		local spawned = flags.get("NMPQ_AmbushesSpawned");
		if (spawned >= total)
			return;
		if (spawned > 0 && this.m.Caravan.getTile().getDistanceTo(this.m.Destination.getTile()) < ::mod_nmpq.Caravan.LastStretch)
			return;
		local due = ::Math.min(total, 1 + (this.NMPQ_getProgress() * total).tointeger());
		if (spawned >= due || !this.NMPQ_isLastAmbushClear())
			return;

		if (this.spawnEnemies())
		{
			flags.set("NMPQ_AmbushesSpawned", spawned + 1);
			flags.set("NMPQ_LastAmbushID", this.m.UnitsSpawned[this.m.UnitsSpawned.len() - 1]);
		}
	}

	// A tile 8-12 tiles from the caravan, closer to the destination than the caravan is, and not too close to the company
	q.NMPQ_getAmbushTile <- function()
	{
		local C = ::mod_nmpq.Caravan;
		local playerTile = ::World.State.getPlayer().getTile();
		local destTile = this.m.Destination.getTile();
		local from = this.m.Caravan != null && !this.m.Caravan.isNull() ? this.m.Caravan.getTile() : playerTile;
		local left = from.getDistanceTo(destTile);
		local fallback = null;
		for (local i = 0; i < 10; ++i)
		{
			local tile = this.getTileToSpawnLocation(from, C.SpawnMinDist, C.SpawnMaxDist);
			if (tile.getDistanceTo(playerTile) <= 6)
				continue;
			if (tile.getDistanceTo(destTile) < left)
				return tile;
			if (fallback == null)
				fallback = tile;
		}
		if (fallback != null)
			return fallback;
		// vanilla's spot: near the destination
		local tile = this.getTileToSpawnLocation(destTile, 7, 11);
		return tile.getDistanceTo(playerTile) <= 6 ? null : tile;
	}

	// The faction whose camp is nearest to _tile (+0-10 tiles of chance, as vanilla), or null.
	// Ties go to the first of: bandits, goblins, barbarians, nomads, orcs (vanilla's order).
	q.NMPQ_pickAmbushFaction <- function( _tile )
	{
		local early = ::World.getTime().Days <= ::mod_nmpq.Caravan.EarlyDays;
		local best = null;
		local bestDist = 9000;
		foreach (type in [::Const.FactionType.Bandits, ::Const.FactionType.Goblins, ::Const.FactionType.Barbarians, ::Const.FactionType.OrientalBandits, ::Const.FactionType.Orcs])
		{
			if (early && (type == ::Const.FactionType.Goblins || type == ::Const.FactionType.Orcs))
				continue;
			local faction = ::World.FactionManager.getFactionOfType(type);
			if (faction == null)
				continue;
			local camp = faction.getNearestSettlement(_tile);
			if (camp == null)
				continue;
			local dist = camp.getTile().getDistanceTo(_tile) + ::Math.rand(0, 10);
			if (dist < bestDist)
			{
				bestDist = dist;
				best = { Type = type, Faction = faction, Camp = camp };
			}
		}
		return best;
	}

	// Replaces vanilla's spawnEnemies(): new spot and faction choice (above). The parties and their loot are vanilla's.
	q.spawnEnemies = @(__original) { function spawnEnemies()
	{
		local tile = this.NMPQ_getAmbushTile();
		if (tile == null)
			return false;
		local pick = this.NMPQ_pickAmbushFaction(tile);
		if (pick == null)
		{
			::logInfo(::mod_nmpq.Name + ": no enemy camp found for a caravan ambush");
			return false;
		}

		local T = ::Const.FactionType;
		local strength = ::Math.rand(80, 100) * this.getDifficultyMult() * this.getScaledDifficultyMult();
		local party;
		local food;
		if (pick.Type == T.Bandits)
		{
			party = pick.Faction.spawnEntity(tile, "Brigands", false, ::Const.World.Spawn.BanditRaiders, strength);
			party.setDescription("A rough and tough band of brigands preying on the weak.");
			party.setFootprintType(::Const.World.FootprintsType.Brigands);
			party.getLoot().Money = ::Math.rand(50, 100);
			party.getLoot().ArmorParts = ::Math.rand(0, 10);
			party.getLoot().Medicine = ::Math.rand(0, 2);
			party.getLoot().Ammo = ::Math.rand(0, 20);
			food = ["supplies/bread_item", "supplies/roots_and_berries_item", "supplies/dried_fruits_item", "supplies/ground_grains_item", "supplies/pickled_mushrooms_item", null];
		}
		else if (pick.Type == T.Goblins)
		{
			party = pick.Faction.spawnEntity(tile, "Goblin Raiders", false, ::Const.World.Spawn.GoblinRaiders, strength);
			party.setDescription("A band of mischievous goblins, small but cunning and not to be underestimated.");
			party.setFootprintType(::Const.World.FootprintsType.Goblins);
			party.getLoot().ArmorParts = ::Math.rand(0, 10);
			party.getLoot().Medicine = ::Math.rand(0, 2);
			party.getLoot().Ammo = ::Math.rand(0, 30);
			food = ["supplies/strange_meat_item", "supplies/roots_and_berries_item", "supplies/pickled_mushrooms_item", null];
		}
		else if (pick.Type == T.Barbarians)
		{
			party = pick.Faction.spawnEntity(tile, "Barbarians", false, ::Const.World.Spawn.Barbarians, strength);
			party.setDescription("A warband of barbarian tribals.");
			party.setFootprintType(::Const.World.FootprintsType.Barbarians);
			party.getLoot().Money = ::Math.rand(0, 50);
			party.getLoot().ArmorParts = ::Math.rand(0, 10);
			party.getLoot().Medicine = ::Math.rand(0, 5);
			party.getLoot().Ammo = ::Math.rand(0, 30);
			if (::Math.rand(1, 100) <= 50)
				party.addToInventory("loot/bone_figurines_item");
			if (::Math.rand(1, 100) <= 50)
				party.addToInventory("loot/bead_necklace_item");
			food = ["supplies/roots_and_berries_item", "supplies/dried_fruits_item", "supplies/ground_grains_item", "supplies/pickled_mushrooms_item"];
		}
		else if (pick.Type == T.OrientalBandits)
		{
			party = pick.Faction.spawnEntity(tile, "Nomads", false, ::Const.World.Spawn.NomadRaiders, strength);
			party.setDescription("A band of desert raiders preying on anyone trying to cross the seas of sand.");
			party.setFootprintType(::Const.World.FootprintsType.Nomads);
			party.getLoot().Money = ::Math.rand(50, 200);
			party.getLoot().ArmorParts = ::Math.rand(0, 10);
			party.getLoot().Medicine = ::Math.rand(0, 2);
			party.getLoot().Ammo = ::Math.rand(0, 20);
			food = ["supplies/bread_item", "supplies/dates_item", "supplies/rice_item", "supplies/dried_lamb_item"];
		}
		else	// orcs
		{
			party = pick.Faction.spawnEntity(tile, "Orc Marauders", false, ::Const.World.Spawn.OrcRaiders, strength);
			party.setDescription("A band of menacing orcs, greenskinned and towering any man.");
			party.setFootprintType(::Const.World.FootprintsType.Orcs);
			party.getLoot().ArmorParts = ::Math.rand(0, 25);
			party.getLoot().Ammo = ::Math.rand(0, 10);
			food = ["supplies/strange_meat_item"];
		}
		local item = food[::Math.rand(0, food.len() - 1)];
		if (item != null)
			party.addToInventory(item);

		party.getSprite("banner").setBrush(pick.Camp.getBanner());
		party.setAttackableByAI(false);
		party.setAlwaysAttackPlayer(true);
		local intercept = ::new("scripts/ai/world/orders/intercept_order");
		intercept.setTarget(::World.State.getPlayer());
		party.getController().addOrder(intercept);
		this.m.UnitsSpawned.push(party.getID());
		return true;
	}}.spawnEnemies;

	// The caravan sets out: decide the number of ambushes, switch vanilla's off, send the first one
	q.spawnCaravan = @(__original) { function spawnCaravan()
	{
		__original();
		local flags = this.m.Flags;
		flags.set("NMPQ_Ambushes", this.NMPQ_getAmbushCount());
		flags.set("NMPQ_AmbushesSpawned", 0);
		flags.set("NMPQ_RouteTiles", this.m.Home.getTile().getDistanceTo(this.m.Destination.getTile()));
		flags.set("IsEnoughCombat", true);
		this.NMPQ_updateAmbushes(true);
	}}.spawnCaravan;

	q.update = @(__original) { function update()
	{
		__original();
		this.NMPQ_updateAmbushes();
	}}.update;
});
