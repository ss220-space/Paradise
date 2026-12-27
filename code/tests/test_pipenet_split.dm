// Breaking a pipe splits off only the pieces it cut off, at once, instead of rebuilding the whole pipenet later.
// These tests guard /datum/pipeline/proc/remove_pipe(), split_off_pieces(), make_piece(), machine_side_left()
// the reconcile_machinery list and what reconcile_air() joins. None of them sleep, so SSair never runs in the middle of a check.

/// Moles of oxygen put into a pipenet before a break
#define PIPESPLIT_TEST_MOLES 100
/// Allowed error on moles; remove_ratio() rounds each gas to 0.0001
#define PIPESPLIT_TEST_MOLE_ERROR 0.01

/// Shared helpers; the tests are its subtypes.
/datum/unit_test/room_test/pipenet_split
	abstract_type = /datum/unit_test/room_test/pipenet_split
	/// Everything this test placed, in placing order
	var/list/obj/machinery/atmospherics/placed = list()

/// Places an atmos machine at an offset from the room's bottom left floor, facing `new_dir` when given
/datum/unit_test/room_test/pipenet_split/proc/place(type, dx, dy, new_dir)
	var/turf/T = locate(run_loc_floor_bottom_left.x + dx, run_loc_floor_bottom_left.y + dy, run_loc_floor_bottom_left.z)
	var/obj/machinery/atmospherics/A = allocate(type, T)
	if(new_dir)
		A.dir = new_dir
		if(istype(A, /obj/machinery/atmospherics/pipe/simple) || istype(A, /obj/machinery/atmospherics/binary))
			A.initialize_directions = new_dir | turn(new_dir, 180)
		else
			A.initialize_directions = new_dir
	placed += A
	return A

/// A vertical line of simple pipes at column dx, rows from_dy to to_dy
/datum/unit_test/room_test/pipenet_split/proc/place_line(dx, from_dy, to_dy)
	var/list/line = list()
	for(var/dy in from_dy to to_dy)
		line += place(/obj/machinery/atmospherics/pipe/simple/visible, dx, dy)
	return line

/// Links everything placed and builds its pipenets, the way a template load does
/datum/unit_test/room_test/pipenet_split/proc/link_placed()
	for(var/obj/machinery/atmospherics/A as anything in placed)
		A.atmos_init()

/// Builds the pipenets of everything placed.
/datum/unit_test/room_test/pipenet_split/proc/build_placed()
	for(var/obj/machinery/atmospherics/A as anything in placed)
		A.build_network()

/// Returns null when every given pipe is in exactly one live pipenet that lists it once, whose volume is its pipes' volume
/// and whose pipes are all connected; otherwise what's wrong
/datum/unit_test/room_test/pipenet_split/proc/check_pipenets(list/pipes)
	var/list/datum/pipeline/seen = list()
	for(var/obj/machinery/atmospherics/pipe/P as anything in pipes)
		if(QDELETED(P))
			continue
		if(!P.parent || QDELETED(P.parent))
			return "[P] at [P.x],[P.y] has no live pipenet"
		var/count = 0
		for(var/obj/machinery/atmospherics/pipe/M as anything in P.parent.members)
			if(M == P)
				count++
		if(count != 1)
			return "[P] at [P.x],[P.y] is listed [count] times in its pipenet"
		seen |= P.parent
	for(var/datum/pipeline/L as anything in seen)
		if(!(L in SSair.pipenets))
			return "a pipenet is missing from SSair.pipenets"
		var/volume = 0
		for(var/obj/machinery/atmospherics/pipe/M as anything in L.members)
			if(M.parent != L)
				return "[M] at [M.x],[M.y] is in a pipenet's members but points at another"
			volume += M.volume
		if(abs(L.air.volume - volume) > 0.001)
			return "a pipenet's volume is [L.air.volume], its pipes add up to [volume]"
		for(var/obj/machinery/atmospherics/machine as anything in L.other_atmosmch)
			if(istype(machine, /obj/machinery/atmospherics/pipe))
				return "[machine] at [machine.x],[machine.y] is a pipe in a pipenet's other machinery"
		if(null in L.other_airs)
			return "a pipenet's other airs hold a null"
		if(L.air in L.other_airs)
			return "a pipenet's other airs hold its own air"
		var/list/reached = list(L.members[1])
		for(var/i = 1; i <= length(reached); i++)
			var/obj/machinery/atmospherics/pipe/current = reached[i]
			for(var/obj/machinery/atmospherics/pipe/next in current.pipeline_expansion())
				if(next.parent == L)
					reached |= next
		if(length(reached) != length(L.members))
			return "a pipenet of [length(L.members)] pipes has only [length(reached)] connected"
	return null

/// Places a bent simple pipe joining the two given directions
/datum/unit_test/room_test/pipenet_split/proc/place_bend(dx, dy, bend_dir)
	var/obj/machinery/atmospherics/pipe/simple/P = place(/obj/machinery/atmospherics/pipe/simple/visible, dx, dy)
	P.dir = bend_dir
	P.initialize_directions = bend_dir
	return P

/// Every side air of a machine
/datum/unit_test/room_test/pipenet_split/proc/machine_airs(obj/machinery/atmospherics/A)
	if(istype(A, /obj/machinery/atmospherics/unary))
		var/obj/machinery/atmospherics/unary/U = A
		return list(U.air_contents)
	if(istype(A, /obj/machinery/atmospherics/binary))
		var/obj/machinery/atmospherics/binary/B = A
		return list(B.air1, B.air2)
	if(istype(A, /obj/machinery/atmospherics/trinary))
		var/obj/machinery/atmospherics/trinary/T = A
		return list(T.air1, T.air2, T.air3)
	return list()

/// Returns null when each side of the machine that has a pipenet is listed in it with its air, no other pipenet lists the machine,
/// and no pipenet lists an air of a side that isn't on it (gas would cross between pipenets through it)
/datum/unit_test/room_test/pipenet_split/proc/check_machine(obj/machinery/atmospherics/A, list/pipes)
	var/list/mine = list()
	for(var/datum/pipeline/L in A.return_pipenets())
		if(QDELETED(L))
			return "[A] points at a deleted pipenet"
		if(!(A in L.other_atmosmch))
			return "[A] isn't in its pipenet's machines"
		if(!(A.returnPipenetAir(L) in L.other_airs))
			return "[A]'s air isn't in its pipenet's airs"
		mine |= L
	var/list/datum/pipeline/nearby = mine.Copy()
	for(var/obj/machinery/atmospherics/pipe/P as anything in pipes)
		if(QDELETED(P) || !P.parent || (P.parent in mine))
			continue
		nearby |= P.parent
		if(A in P.parent.other_atmosmch)
			return "[A] is still in the machines of a pipenet it isn't on"
	for(var/datum/pipeline/L as anything in nearby)
		for(var/datum/gas_mixture/side_air as anything in machine_airs(A))
			if((side_air in L.other_airs) && side_air != A.returnPipenetAir(L))
				return "a pipenet lists the air of a side of [A] that isn't on it"
	return null

/// The pipenet of a pipe held in an untyped list
/datum/unit_test/room_test/pipenet_split/proc/net(obj/machinery/atmospherics/pipe/P)
	return P.parent

/// Returns the moles in the given pipelines' own air.
/datum/unit_test/room_test/pipenet_split/proc/total_moles(list/datum/pipeline/pipelines)
	. = 0
	for(var/datum/pipeline/L as anything in pipelines)
		. += L.air.total_moles()

/// Breaking a pipe in the middle of a line gives two pipenets, each with its pipes' share of the gas by volume
/datum/unit_test/room_test/pipenet_split/line_middle

/datum/unit_test/room_test/pipenet_split/line_middle/Run()
	var/list/line = place_line(1, 1, 6)
	link_placed()
	build_placed()
	var/datum/pipeline/before = net(line[1])
	TEST_ASSERT_NOTNULL(before, "the line has no pipenet")
	TEST_ASSERT_EQUAL(length(before.members), 6, "the line isn't one pipenet")
	before.air.set_gas(/datum/gas/oxygen, PIPESPLIT_TEST_MOLES)
	before.air.set_temperature(T20C)
	var/total_volume = before.air.volume
	var/obj/machinery/atmospherics/pipe/gone = line[3]
	var/gone_volume = gone.volume

	qdel(gone)

	var/datum/pipeline/low = net(line[1])
	var/datum/pipeline/high = net(line[6])
	TEST_ASSERT(low && high && low != high, "breaking the middle of a line didn't give two pipenets")
	TEST_ASSERT_EQUAL(net(line[2]), low, "the pipe below the break isn't with the bottom piece")
	TEST_ASSERT_EQUAL(length(low.members), 2, "the bottom piece has the wrong pipes")
	TEST_ASSERT_EQUAL(length(high.members), 3, "the top piece has the wrong pipes")
	var/problem = check_pipenets(line)
	TEST_ASSERT_NULL(problem, problem)
	var/expected_total = PIPESPLIT_TEST_MOLES * (total_volume - gone_volume) / total_volume
	var/total_after = total_moles(list(low, high))
	TEST_ASSERT(abs(total_after - expected_total) < PIPESPLIT_TEST_MOLE_ERROR, \
		"the pieces have [total_after] moles, expected [expected_total] (the gone pipe's share leaves with it)")
	for(var/datum/pipeline/L as anything in list(low, high))
		var/expected = PIPESPLIT_TEST_MOLES * L.air.volume / total_volume
		TEST_ASSERT(abs(L.air.total_moles() - expected) < PIPESPLIT_TEST_MOLE_ERROR, \
			"a piece of [L.air.volume] L has [L.air.total_moles()] moles, expected [expected] by volume")

/// Breaking the pipe at the end of a line keeps the line's pipenet, minus that pipe and its share of the gas
/datum/unit_test/room_test/pipenet_split/line_end

/datum/unit_test/room_test/pipenet_split/line_end/Run()
	var/list/line = place_line(1, 1, 5)
	link_placed()
	build_placed()
	var/datum/pipeline/before = net(line[1])
	TEST_ASSERT_NOTNULL(before, "the line has no pipenet")
	before.air.set_gas(/datum/gas/oxygen, PIPESPLIT_TEST_MOLES)
	before.air.set_temperature(T20C)
	var/total_volume = before.air.volume
	var/obj/machinery/atmospherics/pipe/gone = line[5]
	var/gone_volume = gone.volume
	var/pipenet_count = length(SSair.pipenets)
	var/turf/gone_turf = get_turf(gone)
	var/old_turf_type = gone_turf.type
	var/turf/simulated/floor/plating/pipenet_leak_recorder/recorder = gone_turf.ChangeTurf(/turf/simulated/floor/plating/pipenet_leak_recorder)
	TEST_ASSERT(istype(recorder), "the broken pipe's tile did not become a recorder tile")

	qdel(gone)
	var/leaked = recorder.leaked_moles
	recorder.ChangeTurf(old_turf_type)

	TEST_ASSERT_EQUAL(net(line[1]), before, "breaking the end of a line changed the line's pipenet")
	TEST_ASSERT(!QDELETED(before), "breaking the end of a line deleted the line's pipenet")
	TEST_ASSERT_EQUAL(length(before.members), 4, "the line's pipenet has the wrong pipes")
	TEST_ASSERT_EQUAL(length(SSair.pipenets), pipenet_count, "breaking the end of a line made or lost a pipenet")
	var/problem = check_pipenets(line)
	TEST_ASSERT_NULL(problem, problem)
	var/expected = PIPESPLIT_TEST_MOLES * (total_volume - gone_volume) / total_volume
	TEST_ASSERT(abs(before.air.total_moles() - expected) < PIPESPLIT_TEST_MOLE_ERROR, \
		"the line has [before.air.total_moles()] moles, expected [expected]")
	var/expected_leak = PIPESPLIT_TEST_MOLES * gone_volume / total_volume
	TEST_ASSERT(abs(leaked - expected_leak) < PIPESPLIT_TEST_MOLE_ERROR, \
		"the broken pipe leaked [leaked] moles into its tile, expected its share of [expected_leak]")

/// Counts the moles released into it, so a test can see a broken pipe's gas leak out
/turf/simulated/floor/plating/pipenet_leak_recorder
	/// Total moles blind_release_air() has released into this tile
	var/leaked_moles = 0

/turf/simulated/floor/plating/pipenet_leak_recorder/blind_release_air(datum/gas_mixture/air)
	if(air)
		leaked_moles += air.total_moles()
	return ..()

/// Breaking a manifold with a pipe on each of its three sides gives three pipenets
/datum/unit_test/room_test/pipenet_split/manifold

/datum/unit_test/room_test/pipenet_split/manifold/Run()
	// The manifold faces south, so it joins east, north and west
	var/obj/machinery/atmospherics/pipe/manifold/M = place(/obj/machinery/atmospherics/pipe/manifold/visible, 4, 2)
	var/list/north = place_line(4, 3, 4)
	var/list/east = list(place(/obj/machinery/atmospherics/pipe/simple/visible, 5, 2, EAST), place(/obj/machinery/atmospherics/pipe/simple/visible, 6, 2, EAST))
	var/list/west = list(place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 2, EAST), place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 2, EAST))
	link_placed()
	build_placed()
	TEST_ASSERT(M.parent && length(M.parent.members) == 7, "the manifold and its three arms aren't one pipenet")

	qdel(M)

	var/datum/pipeline/N = net(north[1])
	var/datum/pipeline/E = net(east[1])
	var/datum/pipeline/W = net(west[1])
	TEST_ASSERT(N && E && W && N != E && N != W && E != W, "breaking the manifold didn't give three pipenets")
	TEST_ASSERT(net(north[2]) == N && net(east[2]) == E && net(west[2]) == W, "an arm is split from itself")
	var/problem = check_pipenets(north + east + west)
	TEST_ASSERT_NULL(problem, problem)

/// The split walk follows multi-z links: a loop through the deck above stays one pipenet, and breaking a link splits it by those links
/datum/unit_test/room_test/pipenet_split/multiz

/datum/unit_test/room_test/pipenet_split/multiz/Run()
	// Lower deck at column 2, upper deck at column 5, hand-linked because the test level has nothing above it
	var/obj/machinery/atmospherics/pipe/multiz/low_south = place(/obj/machinery/atmospherics/pipe/multiz, 2, 0, NORTH)
	var/list/lower = place_line(2, 1, 3)
	var/obj/machinery/atmospherics/pipe/multiz/low_north = place(/obj/machinery/atmospherics/pipe/multiz, 2, 4, SOUTH)
	var/obj/machinery/atmospherics/pipe/multiz/high_south = place(/obj/machinery/atmospherics/pipe/multiz, 5, 0, NORTH)
	var/list/upper = place_line(5, 1, 3)
	var/obj/machinery/atmospherics/pipe/multiz/high_north = place(/obj/machinery/atmospherics/pipe/multiz, 5, 4, SOUTH)
	link_placed()
	low_south.above = high_south
	high_south.below = low_south
	low_north.above = high_north
	high_north.below = low_north
	build_placed()
	var/list/all_pipes = placed.Copy()
	TEST_ASSERT(low_south.parent && length(low_south.parent.members) == 10, "the two decks aren't one pipenet")

	// Both sides of the break still meet through the deck above
	qdel(lower[2])
	TEST_ASSERT(net(lower[1]) && net(lower[1]) == net(lower[3]), "breaking the lower deck split a loop that goes on through the deck above")
	var/datum/pipeline/loop = net(lower[1])
	TEST_ASSERT_EQUAL(length(loop.members), 9, "the loop's pipenet has the wrong pipes")
	var/problem = check_pipenets(all_pipes)
	TEST_ASSERT_NULL(problem, problem)

	// Now the only way from the south end of the lower deck is up, so taking that link away cuts it off
	qdel(high_south)
	var/datum/pipeline/cut = net(lower[1])
	var/datum/pipeline/rest = net(upper[1])
	TEST_ASSERT(cut && rest && cut != rest, "breaking the multi-z link didn't split the pipenet")
	TEST_ASSERT_EQUAL(low_south.parent, cut, "the lower multi-z pipe isn't with its own deck's piece")
	TEST_ASSERT_EQUAL(length(cut.members), 2, "the cut-off lower piece has the wrong pipes")
	TEST_ASSERT(net(lower[3]) == rest && low_north.parent == rest && high_north.parent == rest, "the rest isn't one pipenet across its multi-z link")
	TEST_ASSERT_EQUAL(length(rest.members), 6, "the rest has the wrong pipes")
	problem = check_pipenets(all_pipes)
	TEST_ASSERT_NULL(problem, problem)

/// Machines on a cut-off piece point at that piece's pipenet at once, and a side whose own pipe broke leaves its pipenet
/datum/unit_test/room_test/pipenet_split/machines

/datum/unit_test/room_test/pipenet_split/machines/Run()
	// Column 1: vent below, five pipes, vent above
	var/obj/machinery/atmospherics/unary/vent_pump/vent_low = place(/obj/machinery/atmospherics/unary/vent_pump, 1, 0, NORTH)
	var/list/line = place_line(1, 1, 5)
	var/obj/machinery/atmospherics/unary/vent_pump/vent_high = place(/obj/machinery/atmospherics/unary/vent_pump, 1, 6, SOUTH)
	// Column 3: three pipes, a pump facing south (in from the north), three pipes
	var/list/below_pump = place_line(3, 0, 2)
	// Column 5: a vent facing north with three pipes above it (a pipe left with no neighbour falls apart)
	var/obj/machinery/atmospherics/unary/vent_pump/vent_solo = place(/obj/machinery/atmospherics/unary/vent_pump, 5, 0, NORTH)
	var/list/above_vent = place_line(5, 1, 3)
	var/obj/machinery/atmospherics/binary/pump/pump = place(/obj/machinery/atmospherics/binary/pump, 3, 3, SOUTH)
	var/list/above_pump = place_line(3, 4, 6)
	link_placed()
	build_placed()
	var/list/pipes = line + below_pump + above_pump + above_vent
	TEST_ASSERT(vent_low.parent && vent_low.parent == vent_high.parent, "the vents aren't on the line's pipenet")
	TEST_ASSERT(pump.parent1 == net(above_pump[1]) && pump.parent2 == net(below_pump[3]), "the pump isn't on both its pipenets")
	TEST_ASSERT(vent_solo.parent && vent_solo.parent == net(above_vent[2]), "the lone vent isn't on its pipes' pipenet")

	qdel(line[3])
	TEST_ASSERT(vent_low.parent && vent_low.parent == net(line[1]), "the lower vent isn't on its piece's pipenet")
	TEST_ASSERT(vent_high.parent && vent_high.parent == net(line[5]), "the upper vent isn't on its piece's pipenet")
	TEST_ASSERT(vent_low.parent != vent_high.parent, "the vents are still on one pipenet")
	var/problem = check_machine(vent_low, pipes) || check_machine(vent_high, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

	// The pipe next to the pump's north side goes, leaving that pipe alone with the pump
	qdel(above_pump[2])
	TEST_ASSERT(pump.parent1 && pump.parent1 == net(above_pump[1]), "the pump's north side isn't on its piece's pipenet")
	TEST_ASSERT(pump.parent1 != net(above_pump[3]), "the pump's north side is still on the cut-off pipe's pipenet")
	problem = check_machine(pump, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

	// The pipe on the pump's south side goes: that side has no pipe, so it has no pipenet and leaves the old one,
	// which lives on with the two pipes further south
	var/datum/pipeline/south = net(below_pump[1])
	qdel(below_pump[3])
	TEST_ASSERT_NULL(pump.parent2, "the pump's south side has no pipe but still has a pipenet")
	TEST_ASSERT(!QDELETED(south) && net(below_pump[2]) == south, "the pipes south of the pump lost their pipenet")
	TEST_ASSERT(!(pump in south.other_atmosmch) && !(pump.air2 in south.other_airs), "the pump is still listed on the pipenet its south side left")
	problem = check_machine(pump, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

	// The pipe the lone vent sits on goes: the vent has no pipenet and leaves the one the pipes above keep
	var/datum/pipeline/vent_old = net(above_vent[2])
	qdel(above_vent[1])
	TEST_ASSERT_NULL(vent_solo.parent, "the vent has no pipe but still has a pipenet")
	TEST_ASSERT(!QDELETED(vent_old) && net(above_vent[2]) == vent_old, "the pipes above the vent lost their pipenet")
	TEST_ASSERT_EQUAL(length(vent_old.members), 2, "the pipenet above the vent has the wrong pipes")
	TEST_ASSERT(!(vent_solo in vent_old.other_atmosmch) && !(vent_solo.air_contents in vent_old.other_airs), "the vent is still listed on the pipenet it left")
	problem = check_machine(vent_solo, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

/// A pump whose two sides are on one pipenet stays listed on it while one side is still there
/datum/unit_test/room_test/pipenet_split/machine_on_a_loop

/// A loop from a pump's north side back to its south side, the pump at (dx, 3) facing south
/datum/unit_test/room_test/pipenet_split/machine_on_a_loop/proc/place_loop(dx)
	return list(place_bend(dx, 4, SOUTHEAST), place_bend(dx + 1, 4, SOUTHWEST), place(/obj/machinery/atmospherics/pipe/simple/visible, dx + 1, 3), \
		place_bend(dx + 1, 2, NORTHWEST), place_bend(dx, 2, NORTHEAST))

/datum/unit_test/room_test/pipenet_split/machine_on_a_loop/Run()
	var/obj/machinery/atmospherics/binary/pump/split_pump = place(/obj/machinery/atmospherics/binary/pump, 1, 3, SOUTH)
	var/list/split_loop = place_loop(1)
	var/obj/machinery/atmospherics/binary/pump/cut_pump = place(/obj/machinery/atmospherics/binary/pump, 4, 3, SOUTH)
	var/list/cut_loop = place_loop(4)
	link_placed()
	build_placed()
	var/list/pipes = split_loop + cut_loop
	TEST_ASSERT(split_pump.parent1 && split_pump.parent1 == split_pump.parent2, "the first pump's sides aren't on one pipenet")
	TEST_ASSERT(cut_pump.parent1 && cut_pump.parent1 == cut_pump.parent2, "the second pump's sides aren't on one pipenet")

	// The far side of the first loop goes: each side of the pump is on its own piece, and the pipenet kept still lists the pump
	qdel(split_loop[3])
	TEST_ASSERT(split_pump.parent1 && split_pump.parent1 == net(split_loop[1]), "the first pump's north side isn't on its piece's pipenet")
	TEST_ASSERT(split_pump.parent2 && split_pump.parent2 == net(split_loop[5]), "the first pump's south side isn't on its piece's pipenet")
	TEST_ASSERT(split_pump.parent1 != split_pump.parent2, "the first pump's sides are still on one pipenet")
	var/problem = check_machine(split_pump, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

	// The pipe on the second pump's north side goes: that side has no pipenet, and the south side keeps the pump on the loop's
	var/datum/pipeline/loop = cut_pump.parent2
	qdel(cut_loop[1])
	TEST_ASSERT_NULL(cut_pump.parent1, "the second pump's north side has no pipe but still has a pipenet")
	TEST_ASSERT(!QDELETED(loop) && cut_pump.parent2 == loop, "the second pump's south side lost its pipenet")
	TEST_ASSERT(cut_pump in loop.other_atmosmch, "the second pump left the pipenet its south side is still on")
	TEST_ASSERT((cut_pump.air2 in loop.other_airs) && !(cut_pump.air1 in loop.other_airs), "the loop's pipenet lists the wrong side air of the second pump")
	problem = check_machine(cut_pump, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

/// A pump whose two sides are on one loop moves both sides to the pipenet the loop merges into when a pipe joins it to a line
/datum/unit_test/room_test/pipenet_split/machine_on_a_merged_loop

/datum/unit_test/room_test/pipenet_split/machine_on_a_merged_loop/Run()
	// The loop of machine_on_a_loop with a manifold on its east side, whose free arm points at a line that starts a tile away
	var/obj/machinery/atmospherics/binary/pump/pump = place(/obj/machinery/atmospherics/binary/pump, 1, 3, SOUTH)
	var/obj/machinery/atmospherics/pipe/manifold/manifold = place(/obj/machinery/atmospherics/pipe/manifold/visible, 2, 3)
	manifold.dir = WEST
	manifold.initialize_directions = NORTH|EAST|SOUTH
	var/list/loop = list(place_bend(1, 4, SOUTHEAST), place_bend(2, 4, SOUTHWEST), manifold, place_bend(2, 2, NORTHWEST), place_bend(1, 2, NORTHEAST))
	var/list/line = list(place(/obj/machinery/atmospherics/pipe/simple/visible, 4, 3, EAST), place(/obj/machinery/atmospherics/pipe/simple/visible, 5, 3, EAST))
	link_placed()
	build_placed()
	var/datum/pipeline/loop_net = pump.parent1
	TEST_ASSERT(loop_net && pump.parent2 == loop_net && net(manifold) == loop_net, "the pump's sides and the manifold aren't on one pipenet")
	TEST_ASSERT(net(line[1]) && net(line[1]) != loop_net, "the line isn't a pipenet of its own")

	// Laid the way a pipe built in the round joins its neighbours; its east neighbour comes first, so the loop is the pipenet merged away
	var/obj/machinery/atmospherics/pipe/filler = place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 3, EAST)
	filler.initialize_atmos_network()
	var/datum/pipeline/joined = filler.parent
	TEST_ASSERT(joined && QDELETED(loop_net) && net(line[1]) == joined && net(manifold) == joined, "laying the pipe didn't merge the loop into the line's pipenet")
	TEST_ASSERT(pump.parent1 == joined, "the pump's north side isn't on the merged pipenet")
	TEST_ASSERT(pump.parent2 == joined, "the pump's south side isn't on the merged pipenet")
	var/problem = check_machine(pump, loop + line + filler) || check_pipenets(loop + line + filler)
	TEST_ASSERT_NULL(problem, problem)

/// A three-sided machine: a split moves the side on the cut-off piece, and each side whose own pipe goes leaves its pipenet
/datum/unit_test/room_test/pipenet_split/trinary

/datum/unit_test/room_test/pipenet_split/trinary/Run()
	// The mixer faces south: input 1 from the north, input 2 from the west, output to the south
	var/obj/machinery/atmospherics/trinary/mixer/mixer = place(/obj/machinery/atmospherics/trinary/mixer, 3, 3)
	var/list/north = place_line(3, 4, 5) + list(place_bend(3, 6, SOUTHEAST), place(/obj/machinery/atmospherics/pipe/simple/visible, 4, 6, EAST), \
		place(/obj/machinery/atmospherics/pipe/simple/visible, 5, 6, EAST), place(/obj/machinery/atmospherics/pipe/simple/visible, 6, 6, EAST))
	var/list/west = list(place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 3, EAST), place(/obj/machinery/atmospherics/pipe/simple/visible, 1, 3, EAST), \
		place(/obj/machinery/atmospherics/pipe/simple/visible, 0, 3, EAST))
	var/list/south = place_line(3, 0, 2)
	link_placed()
	build_placed()
	var/list/pipes = north + west + south
	TEST_ASSERT(mixer.parent1 == net(north[1]) && mixer.parent2 == net(west[1]) && mixer.parent3 == net(south[3]), "the mixer isn't on its three pipenets")

	// The north line breaks away from the mixer: its input 1 is on the piece next to it
	qdel(north[4])
	TEST_ASSERT(mixer.parent1 && mixer.parent1 == net(north[1]) && mixer.parent1 != net(north[5]), "the mixer's input 1 isn't on its piece's pipenet")
	var/problem = check_machine(mixer, pipes) || check_pipenets(pipes)
	TEST_ASSERT_NULL(problem, problem)

	// Each side's own pipe goes: that side has no pipenet and leaves the one the pipes beyond it keep
	var/list/own_pipes = list(north[1], west[1], south[3])
	var/list/beyond = list(north[2], west[2], south[2])
	for(var/side in 1 to 3)
		var/datum/pipeline/old = net(beyond[side])
		qdel(own_pipes[side])
		var/list/parents = list(mixer.parent1, mixer.parent2, mixer.parent3)
		var/list/airs = list(mixer.air1, mixer.air2, mixer.air3)
		TEST_ASSERT_NULL(parents[side], "the mixer's side [side] has no pipe but still has a pipenet")
		TEST_ASSERT(!QDELETED(old) && net(beyond[side]) == old, "the pipes beyond the mixer's side [side] lost their pipenet")
		TEST_ASSERT(!(mixer in old.other_atmosmch) && !(airs[side] in old.other_airs), "the mixer is still listed on the pipenet its side [side] left")
		problem = check_machine(mixer, pipes) || check_pipenets(pipes)
		TEST_ASSERT_NULL(problem, problem)

/// Valves and connectors stay in reconcile_machinery of exactly the pipenets they're on after a split
/datum/unit_test/room_test/pipenet_split/reconcile_split

/datum/unit_test/room_test/pipenet_split/reconcile_split/Run()
	// Column 2: pipe, valve facing south (in from the north), three pipes, connector facing south
	var/obj/machinery/atmospherics/pipe/bottom = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	var/obj/machinery/atmospherics/binary/valve/valve = place(/obj/machinery/atmospherics/binary/valve, 2, 2, SOUTH)
	var/list/line = place_line(2, 3, 5)
	var/obj/machinery/atmospherics/unary/portables_connector/connector = place(/obj/machinery/atmospherics/unary/portables_connector, 2, 6, SOUTH)
	link_placed()
	build_placed()
	var/datum/pipeline/top = net(line[1])
	TEST_ASSERT(top && (valve in top.reconcile_machinery) && (connector in top.reconcile_machinery), "the valve and connector aren't in the pipenet's reconcile list")
	TEST_ASSERT(bottom.parent && (valve in bottom.parent.reconcile_machinery), "the valve isn't in its other pipenet's reconcile list")

	qdel(line[2])
	var/datum/pipeline/valve_side = net(line[1])
	var/datum/pipeline/connector_side = net(line[3])
	TEST_ASSERT(valve_side && connector_side && valve_side != connector_side, "the break didn't split the pipenet")
	TEST_ASSERT(valve in valve_side.reconcile_machinery, "the valve isn't in its piece's reconcile list")
	TEST_ASSERT(!(valve in connector_side.reconcile_machinery), "the valve is still in the reconcile list of the piece it isn't on")
	TEST_ASSERT(connector in connector_side.reconcile_machinery, "the connector isn't in its piece's reconcile list")
	TEST_ASSERT(!(connector in valve_side.reconcile_machinery), "the connector is still in the reconcile list of the piece it isn't on")
	TEST_ASSERT(valve in bottom.parent.reconcile_machinery, "the split changed the valve's other pipenet")

/// Valves and connectors are listed once in the pipenet two pipenets merge into
/datum/unit_test/room_test/pipenet_split/reconcile_merge

/datum/unit_test/room_test/pipenet_split/reconcile_merge/Run()
	// Column 2 as in reconcile_split, with a gap at row 4 that a new pipe fills
	place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	var/obj/machinery/atmospherics/binary/valve/valve = place(/obj/machinery/atmospherics/binary/valve, 2, 2, SOUTH)
	var/obj/machinery/atmospherics/pipe/valve_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 3)
	var/obj/machinery/atmospherics/pipe/connector_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 5)
	var/obj/machinery/atmospherics/unary/portables_connector/connector = place(/obj/machinery/atmospherics/unary/portables_connector, 2, 6, SOUTH)
	link_placed()
	build_placed()
	TEST_ASSERT(valve_pipe.parent && connector_pipe.parent && valve_pipe.parent != connector_pipe.parent, "the two sides of the gap are one pipenet")

	// Filled the way a pipe built in the round joins its neighbours
	var/obj/machinery/atmospherics/pipe/filler = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 4)
	filler.initialize_atmos_network()
	var/datum/pipeline/joined = filler.parent
	TEST_ASSERT(joined && valve_pipe.parent == joined && connector_pipe.parent == joined, "filling the gap didn't merge the two pipenets")
	var/valves = 0
	var/connectors = 0
	for(var/obj/machinery/atmospherics/A as anything in joined.reconcile_machinery)
		if(A == valve)
			valves++
		else if(A == connector)
			connectors++
	TEST_ASSERT_EQUAL(valves, 1, "the merged pipenet lists the valve a different number of times in its reconcile list")
	TEST_ASSERT_EQUAL(connectors, 1, "the merged pipenet lists the connector a different number of times in its reconcile list")

	// A valve taken apart leaves the reconcile list of the pipenet it was on
	qdel(valve)
	TEST_ASSERT(!QDELETED(joined) && valve_pipe.parent == joined, "taking the valve apart cost the merged pipes their pipenet")
	TEST_ASSERT(!(valve in joined.reconcile_machinery), "the merged pipenet still lists the valve that was taken apart")

/// reconcile_air() joins the airs of open valves, the open sides of a switching valve and a connected canister, through each type's add_reconcile_air().
/datum/unit_test/room_test/pipenet_split/reconcile
	abstract_type = /datum/unit_test/room_test/pipenet_split/reconcile
	/// Redraws seen by count_redraw()
	var/redraws = 0

/// Puts the given moles of oxygen at 20 C into each mixture.
/datum/unit_test/room_test/pipenet_split/reconcile/proc/fill(list/datum/gas_mixture/airs, list/moles)
	for(var/i in 1 to length(airs))
		var/datum/gas_mixture/air = airs[i]
		air.set_gas(/datum/gas/oxygen, moles[i])
		air.set_temperature(T20C)

/// Returns the oxygen in a pipeline's own air, in moles.
/datum/unit_test/room_test/pipenet_split/reconcile/proc/o2(datum/pipeline/P)
	return P.air.get_gas(/datum/gas/oxygen)

/datum/unit_test/room_test/pipenet_split/reconcile/valve

/datum/unit_test/room_test/pipenet_split/reconcile/valve/Run()
	var/obj/machinery/atmospherics/pipe/top_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 3)
	var/obj/machinery/atmospherics/binary/valve/valve = place(/obj/machinery/atmospherics/binary/valve, 2, 2, SOUTH)
	var/obj/machinery/atmospherics/pipe/bottom_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	link_placed()
	build_placed()
	var/datum/pipeline/top = net(top_pipe)
	var/datum/pipeline/bottom = net(bottom_pipe)
	TEST_ASSERT(top && bottom && top != bottom, "the valve doesn't separate two pipenets")
	fill(list(top.air, bottom.air, valve.air1, valve.air2), list(100, 0, 0, 0))
	bottom.reconcile_air()
	TEST_ASSERT_EQUAL(o2(top), 100, "closed valve: the top lost gas")
	valve.open = TRUE
	bottom.reconcile_air()
	TEST_ASSERT(o2(bottom) > 1, "open valve: the bottom got [o2(bottom)] mol")
	TEST_ASSERT(o2(top) < 99, "open valve: the top kept [o2(top)] mol")

/datum/unit_test/room_test/pipenet_split/reconcile/tvalve

/datum/unit_test/room_test/pipenet_split/reconcile/tvalve/Run()
	// Faces south: side 1 north, side 2 west, side 3 south
	var/obj/machinery/atmospherics/trinary/tvalve/tvalve = place(/obj/machinery/atmospherics/trinary/tvalve, 3, 3)
	var/obj/machinery/atmospherics/pipe/north_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 4)
	var/obj/machinery/atmospherics/pipe/west_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 3, EAST)
	var/obj/machinery/atmospherics/pipe/south_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 2)
	link_placed()
	build_placed()
	var/datum/pipeline/north = net(north_pipe)
	var/datum/pipeline/west = net(west_pipe)
	var/datum/pipeline/south = net(south_pipe)
	TEST_ASSERT(north && tvalve.parent1 == north && tvalve.parent2 == west && tvalve.parent3 == south, "the switching valve isn't on its three pipenets")
	var/list/airs = list(north.air, west.air, south.air, tvalve.air1, tvalve.air2, tvalve.air3)

	tvalve.state = 0
	fill(airs, list(100, 0, 0, 0, 0, 0))
	north.reconcile_air()
	TEST_ASSERT(o2(south) > 1, "straight, from north: south got [o2(south)] mol")
	TEST_ASSERT_EQUAL(o2(west), 0, "straight, from north: west got gas")

	fill(airs, list(0, 100, 0, 0, 0, 0))
	west.reconcile_air()
	TEST_ASSERT_EQUAL(o2(north), 0, "straight, from the closed west side: north got gas")
	TEST_ASSERT_EQUAL(o2(south), 0, "straight, from the closed west side: south got gas")

	tvalve.state = 1
	fill(airs, list(100, 0, 0, 0, 0, 0))
	north.reconcile_air()
	TEST_ASSERT(o2(west) > 1, "side, from north: west got [o2(west)] mol")
	TEST_ASSERT_EQUAL(o2(south), 0, "side, from north: south got gas")

	fill(airs, list(0, 0, 100, 0, 0, 0))
	south.reconcile_air()
	TEST_ASSERT_EQUAL(o2(north), 0, "side, from the closed south side: north got gas")
	TEST_ASSERT_EQUAL(o2(west), 0, "side, from the closed south side: west got gas")

/datum/unit_test/room_test/pipenet_split/reconcile/connector

/datum/unit_test/room_test/pipenet_split/reconcile/connector/Run()
	var/obj/machinery/atmospherics/unary/portables_connector/connector = place(/obj/machinery/atmospherics/unary/portables_connector, 2, 2, SOUTH)
	var/obj/machinery/atmospherics/pipe/pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	link_placed()
	build_placed()
	var/datum/pipeline/line = net(pipe)
	TEST_ASSERT(line && connector.parent == line, "the connector isn't on the pipe's pipenet")
	var/obj/machinery/portable_atmospherics/canister/canister = allocate(/obj/machinery/portable_atmospherics/canister, locate(run_loc_floor_bottom_left.x + 4, run_loc_floor_bottom_left.y + 1, run_loc_floor_bottom_left.z))
	fill(list(line.air, connector.air_contents, canister.air_contents), list(0, 0, 100))
	line.reconcile_air()
	TEST_ASSERT_EQUAL(o2(line), 0, "no canister: the pipenet got gas")
	connector.connected_device = canister
	line.reconcile_air()
	connector.connected_device = null
	TEST_ASSERT(o2(line) > 1, "connected canister: the pipenet got [o2(line)] mol")

/// Counts the redraws of what a test watches
/datum/unit_test/room_test/pipenet_split/reconcile/proc/count_redraw(datum/source)
	SIGNAL_HANDLER
	redraws++

/// A connected canister is redrawn only when its pressure light or window would change
/datum/unit_test/room_test/pipenet_split/reconcile/canister_redraw

/datum/unit_test/room_test/pipenet_split/reconcile/canister_redraw/Run()
	var/obj/machinery/atmospherics/unary/portables_connector/connector = place(/obj/machinery/atmospherics/unary/portables_connector, 2, 2, SOUTH)
	var/obj/machinery/atmospherics/pipe/pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	link_placed()
	build_placed()
	var/datum/pipeline/line = net(pipe)
	TEST_ASSERT_NOTNULL(line, "the pipe has no pipenet")
	var/obj/machinery/portable_atmospherics/canister/canister = allocate(/obj/machinery/portable_atmospherics/canister, get_turf(connector))
	TEST_ASSERT(canister.connected_port == connector, "the canister didn't connect")
	RegisterSignal(canister, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(count_redraw))
	fill(list(line.air, connector.air_contents, canister.air_contents), list(0, 0, 100))
	line.reconcile_air()
	connector.process_atmos()
	TEST_ASSERT_EQUAL(canister.drawn_overlay_state, canister.overlay_state(0), "the canister doesn't show its connector and the lowest pressure light")
	TEST_ASSERT(shows_overlay(canister, "can-0"), "the canister doesn't draw the can-0 light at 1 atm")
	var/start_redraws = redraws

	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws, "the canister was redrawn with nothing changed")

	canister.air_contents.adjust_gas(/datum/gas/oxygen, 10)
	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws, "the canister was redrawn without its pressure light changing")

	line.air.set_gas(/datum/gas/oxygen, 3000)
	line.reconcile_air()
	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 1, "the canister wasn't redrawn once after a share moved its pressure light")
	TEST_ASSERT_EQUAL(canister.drawn_overlay_state, canister.overlay_state(3), "the canister doesn't show the highest pressure light after the share")
	TEST_ASSERT(shows_overlay(canister, "can-3") && !shows_overlay(canister, "can-0"), "the canister doesn't draw only the can-3 light after the share")

	canister.air_contents.adjust_gas(/datum/gas/plasma, 5)
	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 2, "the canister wasn't redrawn when plasma became visible in its window")
	TEST_ASSERT_EQUAL(length(canister.drawn_visuals), 1, "the canister's window doesn't show the plasma")

	canister.air_contents.set_gas(/datum/gas/plasma, 5.4)
	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 3, "the canister wasn't redrawn when the plasma in its window got denser")

	canister.air_contents.set_gas(/datum/gas/plasma, 5.45)
	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 3, "the canister was redrawn with the plasma in its window at the same density")

	canister.update_greyscale()
	connector.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 4, "the canister wasn't redrawn after a recolor")

/// Whether one of the atom's drawn overlays has this icon state
/datum/unit_test/room_test/pipenet_split/reconcile/canister_redraw/proc/shows_overlay(atom/thing, state)
	for(var/mutable_appearance/overlay as anything in thing.overlays)
		if(overlay.icon_state == state)
			return TRUE
	return FALSE

/// A meter is redrawn only when its icon state or color would change
/datum/unit_test/room_test/pipenet_split/reconcile/meter_redraw

/datum/unit_test/room_test/pipenet_split/reconcile/meter_redraw/Run()
	var/list/pipes = place_line(2, 1, 2)
	link_placed()
	build_placed()
	var/obj/machinery/atmospherics/pipe/pipe = pipes[1]
	var/datum/pipeline/line = net(pipe)
	TEST_ASSERT_NOTNULL(line, "the pipes have no pipenet")
	var/obj/machinery/atmospherics/meter/meter = allocate(/obj/machinery/atmospherics/meter, get_turf(pipe))
	TEST_ASSERT(meter.target == pipe, "the meter isn't on the pipe")
	RegisterSignal(meter, COMSIG_ATOM_UPDATE_ICON_STATE, PROC_REF(count_redraw))
	meter.stat = NONE
	var/one_atmosphere_moles = ONE_ATMOSPHERE * line.air.volume / (R_IDEAL_GAS_EQUATION * T20C)
	fill(list(line.air), list(one_atmosphere_moles))
	meter.process_atmos()
	var/list/display = meter.display_state()
	TEST_ASSERT(meter.icon_state == display[1] && meter.greyscale_colors == display[2], "the meter shows [meter.icon_state] [meter.greyscale_colors], not [display[1]] [display[2]]")
	TEST_ASSERT(meter.icon_state == "meter1_3" && meter.greyscale_colors == COLOR_VIBRANT_LIME, "the meter shows [meter.icon_state] [meter.greyscale_colors] at 1 atm and 20 C, not meter1_3 [COLOR_VIBRANT_LIME]")
	var/start_redraws = redraws

	meter.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws, "the meter was redrawn with nothing changed")

	line.air.adjust_gas(/datum/gas/oxygen, one_atmosphere_moles * 0.01)
	meter.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws, "the meter was redrawn without its display changing")

	line.air.set_gas(/datum/gas/oxygen, one_atmosphere_moles * 10)
	meter.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 1, "the meter wasn't redrawn once when the pressure step changed")
	TEST_ASSERT_EQUAL(meter.icon_state, "meter2_2", "the meter shows the wrong pressure step at 10 atm")

	line.air.set_temperature(HEAT_WARNING_3 + 100)
	line.air.set_gas(/datum/gas/oxygen, one_atmosphere_moles * 10 * T20C / (HEAT_WARNING_3 + 100))
	meter.process_atmos()
	TEST_ASSERT_EQUAL(redraws, start_redraws + 2, "the meter wasn't redrawn when only its color changed")
	TEST_ASSERT_EQUAL(meter.greyscale_colors, COLOR_RED, "the meter doesn't show a hot pipe")

	var/warm = (HEAT_WARNING_2 + HEAT_WARNING_3) / 2
	line.air.set_temperature(warm)
	line.air.set_gas(/datum/gas/oxygen, one_atmosphere_moles * 10 * T20C / warm)
	meter.process_atmos()
	TEST_ASSERT_EQUAL(meter.greyscale_colors, COLOR_ORANGE, "the meter doesn't show a pipe between the second and third heat warnings")

	meter.stat |= NOPOWER
	meter.process_atmos()
	TEST_ASSERT_EQUAL(meter.icon_state, "meter", "an unpowered meter still shows a reading")

#undef PIPESPLIT_TEST_MOLES
#undef PIPESPLIT_TEST_MOLE_ERROR
