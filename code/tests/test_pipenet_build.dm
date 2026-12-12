// Pipes and machines put down mid-round join the pipenets around them through on_construction(), the way a wrench or an RPD does.
// The side they connect to may have no pipenet yet: a machine's open side, or a pipe that was laid on its own.
// A runtime in a step ends only the proc it happens in, as on a live server; the test counts them and fails at its end.

/// Shared helpers; the tests are its subtypes.
/datum/unit_test/room_test/pipenet_build
	abstract_type = /datum/unit_test/room_test/pipenet_build
	/// Everything this test put down, in order
	var/list/obj/machinery/atmospherics/placed = list()
	/// Runtimes caught in the steps, as text
	var/list/runtimes = list()

/datum/unit_test/room_test/pipenet_build/proc/turf_at(dx, dy)
	return locate(run_loc_floor_bottom_left.x + dx, run_loc_floor_bottom_left.y + dy, run_loc_floor_bottom_left.z)

/// The directions a machine of this type connects to when facing `new_dir`
/datum/unit_test/room_test/pipenet_build/proc/connect_dirs(type, new_dir)
	if(ispath(type, /obj/machinery/atmospherics/pipe/simple) || ispath(type, /obj/machinery/atmospherics/binary))
		return new_dir | turn(new_dir, 180)
	return new_dir

/// Puts a machine down without linking it, for a map-like start that link_and_build() then links
/datum/unit_test/room_test/pipenet_build/proc/map_place(type, dx, dy, new_dir = NORTH)
	var/obj/machinery/atmospherics/A = allocate(type, turf_at(dx, dy))
	A.dir = new_dir
	A.initialize_directions = connect_dirs(type, new_dir)
	placed += A
	return A

/// Links everything put down so far and builds its pipenets, the way a map or template load does
/datum/unit_test/room_test/pipenet_build/proc/link_and_build()
	for(var/obj/machinery/atmospherics/A as anything in placed)
		A.atmos_init()
	for(var/obj/machinery/atmospherics/A as anything in placed)
		A.build_network()

/// Puts a machine down mid-round, the way wrenching a pipe item does
/datum/unit_test/room_test/pipenet_build/proc/construct(type, dx, dy, new_dir = NORTH)
	var/obj/machinery/atmospherics/A = allocate(type, turf_at(dx, dy))
	placed += A
	var/runtimes_before = GLOB.total_runtimes
	A.on_construction(new_dir, connect_dirs(type, new_dir))
	settle()
	note("placing [A] at [dx],[dy]", runtimes_before)
	return A

/// Takes a machine away mid-round, the way unwrenching it does
/datum/unit_test/room_test/pipenet_build/proc/remove(obj/machinery/atmospherics/A)
	var/where = "[A.x - run_loc_floor_bottom_left.x],[A.y - run_loc_floor_bottom_left.y]"
	var/runtimes_before = GLOB.total_runtimes
	qdel(A)
	settle()
	note("removing [A] at [where]", runtimes_before)

/// Logs a step: its runtimes, what's wrong with the network after it, and the moles on our pipes' pipenets
/datum/unit_test/room_test/pipenet_build/proc/note(what, runtimes_before)
	var/new_runtimes = GLOB.total_runtimes - runtimes_before
	if(new_runtimes)
		runtimes += "[what]: [new_runtimes] runtime(s)"
	var/problem = check_network()
	log_world("[type] after [what]: runtimes +[new_runtimes], network: [problem || "ok"], moles on its pipes' pipenets: [pipe_moles()]")

/// Moles in the pipenets our pipes point at, each counted once
/datum/unit_test/room_test/pipenet_build/proc/pipe_moles()
	var/list/datum/pipeline/nets = list()
	for(var/obj/machinery/atmospherics/pipe/P in placed)
		if(!QDELETED(P) && P.parent)
			nets |= P.parent
	. = 0
	for(var/datum/pipeline/L as anything in nets)
		. += L.air.total_moles()

/// Builds what SSair would build before its next pipenet run. Only a base with SSair.pipenets_to_build (a deferred build stage) has any.
/datum/unit_test/room_test/pipenet_build/proc/settle()
	if(!("pipenets_to_build" in SSair.vars))
		return
	var/list/to_build = SSair.vars["pipenets_to_build"]
	for(var/obj/machinery/atmospherics/A as anything in to_build.Copy())
		to_build -= A
		if(!QDELETED(A))
			A.build_network()

/// Returns null when every pipe put down is in one live pipenet that lists it once and holds its volume, and every side of every machine
/// put down that has something on it is in a live pipenet that lists the machine and that side's air, the same one as the pipe on that side;
/// otherwise what's wrong
/datum/unit_test/room_test/pipenet_build/proc/check_network()
	var/list/datum/pipeline/seen = list()
	for(var/obj/machinery/atmospherics/A as anything in placed)
		if(QDELETED(A))
			continue
		var/where = "[A] at [A.x - run_loc_floor_bottom_left.x],[A.y - run_loc_floor_bottom_left.y]"
		if(istype(A, /obj/machinery/atmospherics/pipe))
			var/obj/machinery/atmospherics/pipe/P = A
			if(!P.parent || QDELETED(P.parent))
				return "[where] has no pipenet"
			var/count = 0
			for(var/obj/machinery/atmospherics/pipe/M as anything in P.parent.members)
				if(M == P)
					count++
			if(count != 1)
				return "[where] is listed [count] times in its pipenet"
			seen |= P.parent
			continue
		for(var/obj/machinery/atmospherics/node as anything in A.pipeline_expansion())
			if(!node)
				continue
			var/datum/pipeline/side = A.returnPipenet(node)
			if(!side || QDELETED(side))
				return "[where] has no pipenet on its side to [node]"
			if(!(A in side.other_atmosmch))
				return "[where] isn't in the machines of its pipenet on its side to [node]"
			if(!(A.returnPipenetAir(side) in side.other_airs))
				return "[where]'s air on its side to [node] isn't in that pipenet's airs"
			if(istype(node, /obj/machinery/atmospherics/pipe))
				var/obj/machinery/atmospherics/pipe/node_pipe = node
				if(node_pipe.parent != side)
					return "[where] is on another pipenet than the pipe on its side to [node]"
			seen |= side
	for(var/datum/pipeline/L as anything in seen)
		if(!(L in SSair.pipenets))
			return "a pipenet is missing from SSair.pipenets"
		var/volume = 0
		for(var/obj/machinery/atmospherics/pipe/M as anything in L.members)
			if(M.parent != L)
				return "[M] is in a pipenet's members but points at another"
			volume += M.volume
		if(abs(L.air.volume - volume) > 0.001)
			return "a pipenet's volume is [L.air.volume], its pipes add up to [volume]"
		if(null in L.other_airs)
			return "a pipenet's airs hold a null"
		for(var/obj/machinery/atmospherics/M as anything in L.other_atmosmch)
			if(QDELETED(M))
				continue
			var/on_it = FALSE
			for(var/obj/machinery/atmospherics/node as anything in M.pipeline_expansion())
				if(node && M.returnPipenet(node) == L)
					on_it = TRUE
					break
			if(!on_it)
				return "[M] is in a pipenet's machines but on none of its sides"
	// No pipe of ours is also listed by a pipenet it doesn't point at
	for(var/datum/pipeline/L as anything in SSair.pipenets)
		for(var/obj/machinery/atmospherics/pipe/M as anything in L.members)
			if((M in placed) && M.parent != L)
				return "[M] is listed by a pipenet it isn't on"
	return null

/// Asserts the steps ran without a runtime and left a consistent network
/datum/unit_test/room_test/pipenet_build/proc/check_all(what)
	if(length(runtimes))
		TEST_FAIL("[what]: [jointext(runtimes, "; ")]")
	var/problem = check_network()
	if(problem)
		TEST_FAIL("[what]: [problem]")

/// A pipe wrenched onto the open side of a pump, then another past it: they and that side of the pump become one pipenet
/datum/unit_test/room_test/pipenet_build/pump_open_side

/datum/unit_test/room_test/pipenet_build/pump_open_side/Run()
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 2)
	var/obj/machinery/atmospherics/binary/pump/pump = map_place(/obj/machinery/atmospherics/binary/pump, 2, 3, NORTH)
	link_and_build()
	var/obj/machinery/atmospherics/pipe/simple/first = construct(/obj/machinery/atmospherics/pipe/simple/visible, 2, 4)
	var/obj/machinery/atmospherics/pipe/simple/second = construct(/obj/machinery/atmospherics/pipe/simple/visible, 2, 5)
	check_all("pipes on a pump's open side")
	if(!(first.parent && first.parent == second.parent && pump.parent2 == first.parent))
		TEST_FAIL("the new pipes and the pump's side aren't one pipenet")

/// A pipe wrenched onto a connector that had nothing on it joins it into a pipenet
/datum/unit_test/room_test/pipenet_build/connector_open_side

/datum/unit_test/room_test/pipenet_build/connector_open_side/Run()
	var/obj/machinery/atmospherics/unary/portables_connector/connector = map_place(/obj/machinery/atmospherics/unary/portables_connector, 4, 1, NORTH)
	link_and_build()
	var/obj/machinery/atmospherics/pipe/simple/pipe = construct(/obj/machinery/atmospherics/pipe/simple/visible, 4, 2)
	check_all("a pipe on a connector")
	if(!(pipe.parent && connector.parent == pipe.parent))
		TEST_FAIL("the connector isn't on the new pipe's pipenet")

/// A pipe wrenched down on its own, then one next to it: one pipenet of both
/datum/unit_test/room_test/pipenet_build/next_to_lone_pipe

/datum/unit_test/room_test/pipenet_build/next_to_lone_pipe/Run()
	var/obj/machinery/atmospherics/pipe/simple/lone = construct(/obj/machinery/atmospherics/pipe/simple/visible, 6, 1)
	var/obj/machinery/atmospherics/pipe/simple/next = construct(/obj/machinery/atmospherics/pipe/simple/visible, 6, 2)
	check_all("a pipe next to a lone pipe")
	if(!(lone.parent && lone.parent == next.parent))
		TEST_FAIL("the two pipes aren't one pipenet")

/// A pipe wrenched down between a line that has a pipenet (north) and a lone pipe (south): one pipenet of all of them
/datum/unit_test/room_test/pipenet_build/between_line_and_lone_pipe

/datum/unit_test/room_test/pipenet_build/between_line_and_lone_pipe/Run()
	var/obj/machinery/atmospherics/pipe/simple/line_low = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 8, 3)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 8, 4)
	link_and_build()
	var/obj/machinery/atmospherics/pipe/simple/lone = construct(/obj/machinery/atmospherics/pipe/simple/visible, 8, 1)
	var/obj/machinery/atmospherics/pipe/simple/middle = construct(/obj/machinery/atmospherics/pipe/simple/visible, 8, 2)
	check_all("a pipe between a line and a lone pipe")
	if(!(lone.parent && lone.parent == middle.parent && middle.parent == line_low.parent))
		TEST_FAIL("the line and the two new pipes aren't one pipenet")

/// The pipe next to a pump is unwrenched and a new one wrenched in its place: the pump's side is back on the line's pipenet
/datum/unit_test/room_test/pipenet_build/replace_next_to_pump

/datum/unit_test/room_test/pipenet_build/replace_next_to_pump/Run()
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 10, 1)
	var/obj/machinery/atmospherics/binary/pump/pump = map_place(/obj/machinery/atmospherics/binary/pump, 10, 2, NORTH)
	var/obj/machinery/atmospherics/pipe/simple/old = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 10, 3)
	var/obj/machinery/atmospherics/pipe/simple/far = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 10, 4)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 10, 5)
	link_and_build()
	remove(old)
	var/obj/machinery/atmospherics/pipe/simple/replaced = construct(/obj/machinery/atmospherics/pipe/simple/visible, 10, 3)
	check_all("a pipe put back next to a pump")
	if(!(replaced.parent && replaced.parent == far.parent && pump.parent2 == far.parent))
		TEST_FAIL("the new pipe, the line and the pump's side aren't one pipenet")

/// A lone pipe joined to a line, then a pipe taken off the far end of the line, then a pipe put on the lone pipe's free side:
/// one pipenet, no runtime, and the line's gas still on its pipes
/datum/unit_test/room_test/pipenet_build/lone_pipe_after_removal

/datum/unit_test/room_test/pipenet_build/lone_pipe_after_removal/Run()
	var/obj/machinery/atmospherics/pipe/simple/line_low = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 12, 3)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 12, 4)
	var/obj/machinery/atmospherics/pipe/simple/line_end = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 12, 5)
	link_and_build()
	line_low.parent.air.set_gas(/datum/gas/oxygen, 100)
	line_low.parent.air.set_temperature(T20C)
	var/obj/machinery/atmospherics/pipe/simple/lone = construct(/obj/machinery/atmospherics/pipe/simple/visible, 12, 1)
	construct(/obj/machinery/atmospherics/pipe/simple/visible, 12, 2)
	remove(line_end)
	var/moles_before = pipe_moles()
	var/obj/machinery/atmospherics/pipe/simple/last = construct(/obj/machinery/atmospherics/pipe/simple/visible, 12, 0)
	check_all("a pipe on a lone pipe joined to a line")
	if(!(last.parent && last.parent == lone.parent && lone.parent == line_low.parent))
		TEST_FAIL("the line and the new pipes aren't one pipenet")
	if(abs(pipe_moles() - moles_before) > 0.01)
		TEST_FAIL("the last pipe changed the moles on the pipes' pipenets from [moles_before] to [pipe_moles()]")

/// The same with the pump on the other end of the replaced pipe, so the new pipe handles the pump before the line
/datum/unit_test/room_test/pipenet_build/replace_next_to_pump_north

/datum/unit_test/room_test/pipenet_build/replace_next_to_pump_north/Run()
	var/obj/machinery/atmospherics/pipe/simple/far = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 1, 1)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 1, 2)
	var/obj/machinery/atmospherics/pipe/simple/old = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 1, 3)
	var/obj/machinery/atmospherics/binary/pump/pump = map_place(/obj/machinery/atmospherics/binary/pump, 1, 4, NORTH)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 1, 5)
	link_and_build()
	remove(old)
	var/obj/machinery/atmospherics/pipe/simple/replaced = construct(/obj/machinery/atmospherics/pipe/simple/visible, 1, 3)
	check_all("a pipe put back next to a pump, pump north of it")
	if(!(replaced.parent && replaced.parent == far.parent && pump.parent1 == far.parent))
		TEST_FAIL("the new pipe, the line and the pump's side aren't one pipenet")

/// A pump side left with no pipenet while its pipe has one, as earlier runtimes left them on a running server.
/// The pipe on its other side is removed, so the pump builds a pipenet on the broken side, into the line's pipes:
/// the line's pipenet joins it whole, with its gas and its connector.
/datum/unit_test/room_test/pipenet_build/rebuild_into_live_pipenet

/datum/unit_test/room_test/pipenet_build/rebuild_into_live_pipenet/Run()
	var/obj/machinery/atmospherics/pipe/simple/other_side = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 1)
	var/obj/machinery/atmospherics/binary/pump/pump = map_place(/obj/machinery/atmospherics/binary/pump, 3, 2, NORTH)
	var/obj/machinery/atmospherics/pipe/simple/line_low = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 3)
	map_place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 4)
	var/obj/machinery/atmospherics/unary/portables_connector/connector = map_place(/obj/machinery/atmospherics/unary/portables_connector, 3, 5, SOUTH)
	link_and_build()
	var/datum/pipeline/line = line_low.parent
	line.air.set_gas(/datum/gas/oxygen, 100)
	line.air.set_temperature(T20C)
	pump.nullifyPipenet(line)
	var/moles_before = pipe_moles()
	remove(other_side)
	check_all("a pump rebuilding its broken side into a live pipenet")
	if(!QDELETED(line))
		TEST_FAIL("the line's old pipenet is still there")
	if(!(line_low.parent && pump.parent2 == line_low.parent && connector.parent == line_low.parent))
		TEST_FAIL("the line, the pump's side and the connector aren't one pipenet")
	else if(!(connector in line_low.parent.reconcile_machinery))
		TEST_FAIL("the connector isn't in its new pipenet's reconcile_machinery")
	if(abs(pipe_moles() - moles_before) > 0.01)
		TEST_FAIL("rebuilding the pump's side changed the moles on the pipes' pipenets from [moles_before] to [pipe_moles()]")

/// A thermomachine or reactor gas node at the end of a joined line is turned with its panel open, the way its wrench_act() does it.
/// Afterwards it is only on the pipenet of the pipe it now faces, if that pipe's connect type matches; the old line no longer lists it or its air,
/// the old pipe no longer points at it, and each line keeps its own gas. The subtypes set the machine and what it is turned toward.
/datum/unit_test/room_test/pipenet_build/machine_turn
	abstract_type = /datum/unit_test/room_test/pipenet_build/machine_turn
	/// The machine turned
	var/machine_type
	/// "lone": a pipe with nothing on it; "line": a line with its own pipenet; "none": an empty tile;
	/// "same": the direction it already faces, on a line of a single pipe; "from_none": it faces an empty tile and is turned toward a lone pipe;
	/// "supply": a supply line with its own pipenet, which the machine's connect types don't match;
	/// "stub": an empty tile, turned away from a pipe whose only connection is the machine, then turned back
	var/target

/datum/unit_test/room_test/pipenet_build/machine_turn/Run()
	if(target == "from_none")
		run_from_nothing()
		return
	var/is_same = (target == "same")
	if(!is_same && target != "stub")
		map_place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 1)
	var/obj/machinery/atmospherics/pipe/simple/old_pipe = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 2)
	var/obj/machinery/atmospherics/unary/machine = map_place(machine_type, 2, 3, SOUTH)
	var/obj/machinery/atmospherics/pipe/simple/new_pipe
	var/obj/machinery/atmospherics/pipe/simple/new_line_end
	switch(target)
		if("lone")
			new_pipe = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 3, EAST)
		if("line")
			new_pipe = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 3, EAST)
			new_line_end = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 4, 3, EAST)
		if("supply")
			// Two pipes, since a pipe with nothing connected gets no pipenet
			new_pipe = map_place(/obj/machinery/atmospherics/pipe/simple/visible/supply, 3, 3, EAST)
			new_line_end = map_place(/obj/machinery/atmospherics/pipe/simple/visible/supply, 4, 3, EAST)
	link_and_build()
	var/datum/pipeline/old_line = old_pipe.parent
	if(!(old_line && machine.parent == old_line))
		TEST_FAIL("[machine_type] isn't on its line's pipenet before the turn")
		return
	old_line.air.set_gas(/datum/gas/oxygen, 100)
	old_line.air.set_temperature(T20C)
	machine.air_contents.set_gas(/datum/gas/oxygen, 10)
	machine.air_contents.set_temperature(T20C)
	var/datum/pipeline/new_line = new_line_end?.parent
	if(new_line)
		new_line.air.set_gas(/datum/gas/oxygen, 40)
		new_line.air.set_temperature(T20C)

	var/runtimes_before = GLOB.total_runtimes
	var/new_dir = is_same ? SOUTH : EAST
	turn_machine(machine, new_dir)
	note("turning [machine] toward [target]", runtimes_before)

	var/what = "[machine_type] turned toward [target]"
	check_all(what)
	if(abs(machine.air_contents.total_moles() - 10) > 0.01)
		TEST_FAIL("[what]: the machine's own gas went from 10 to [machine.air_contents.total_moles()] mol")
	if(QDELETED(old_pipe))
		TEST_FAIL("[what]: the pipe it faced before was deleted")
		return
	if(is_same)
		// Picking the direction it already faces keeps it on its pipe
		if(!(machine.node == old_pipe && machine.parent == old_pipe.parent))
			TEST_FAIL("[what]: it isn't on its pipe and that pipe's pipenet any more")
		return
	if(machine in old_pipe.pipeline_expansion())
		TEST_FAIL("[what]: the pipe it faced before still points at it")
	if(machine in old_line.other_atmosmch)
		TEST_FAIL("[what]: the old line's pipenet still lists it in its machines")
	if(machine in old_line.reconcile_machinery)
		TEST_FAIL("[what]: the old line's pipenet still lists it in its reconcile_machinery")
	if(machine.air_contents in old_line.other_airs)
		TEST_FAIL("[what]: the old line's pipenet still shares its air")
	if(!old_pipe.parent)
		TEST_FAIL("[what]: the pipe it faced before has no pipenet")
		return
	if(abs(old_pipe.parent.air.total_moles() - 100) > 0.01)
		TEST_FAIL("[what]: the old line's gas went from 100 to [old_pipe.parent.air.total_moles()] mol")
	if(target == "stub")
		turn_back_to_stub(machine, old_pipe)
		return
	if(target == "supply")
		if(machine.node || machine.parent)
			TEST_FAIL("[what]: it took node [machine.node] and pipenet [machine.parent] from a pipe of another connect type")
		if(new_pipe.parent && (machine in new_pipe.parent.other_atmosmch))
			TEST_FAIL("[what]: the supply line's pipenet lists it in its machines")
		if(new_line_end.parent && abs(new_line_end.parent.air.total_moles() - 40) > 0.01)
			TEST_FAIL("[what]: the supply line's gas went from 40 to [new_line_end.parent.air.total_moles()] mol")
		return
	if(!new_pipe)
		if(machine.node || machine.parent)
			TEST_FAIL("[what]: facing an empty tile it still has node [machine.node] and pipenet [machine.parent]")
		else if(istype(machine, /obj/machinery/atmospherics/unary/thermomachine))
			// With no pipenet it still heats its own air, without a runtime
			var/obj/machinery/atmospherics/unary/thermomachine/thermo = machine
			thermo.on = TRUE
			thermo.cooling = FALSE
			thermo.target_temperature = T20C + 100
			var/runtimes_before_heat = GLOB.total_runtimes
			thermo.process_atmos(1)
			note("heating [thermo] with no pipenet", runtimes_before_heat)
			check_all("[what], then heating")
			if(thermo.air_contents.temperature() <= T20C)
				TEST_FAIL("[what]: heating with no pipenet left its air at [thermo.air_contents.temperature()] K")
		return
	if(!(machine.node == new_pipe && new_pipe.parent && machine.parent == new_pipe.parent))
		TEST_FAIL("[what]: it isn't on the pipe it faces and that pipe's pipenet")
	if(new_line && abs(new_line_end.parent.air.total_moles() - 40) > 0.01)
		TEST_FAIL("[what]: the new line's gas went from 40 to [new_line_end.parent.air.total_moles()] mol")

/// Turns the machine's connector to `new_dir` through its own turn_connector().
/datum/unit_test/room_test/pipenet_build/machine_turn/proc/turn_machine(obj/machinery/atmospherics/unary/machine, new_dir)
	if(istype(machine, /obj/machinery/atmospherics/unary/thermomachine))
		var/obj/machinery/atmospherics/unary/thermomachine/thermo = machine
		thermo.turn_connector(new_dir)
	else
		var/obj/machinery/atmospherics/unary/reactor_gas_node/gas_node = machine
		gas_node.turn_connector(new_dir)

/// The machine, turned away from a pipe it was the only connection of, is turned back: it is on that pipe and its pipenet again.
/// Arguments:
/// * machine - the machine, now facing east
/// * old_pipe - the pipe south of it, which kept its pipenet with 100 mol
/datum/unit_test/room_test/pipenet_build/machine_turn/proc/turn_back_to_stub(obj/machinery/atmospherics/unary/machine, obj/machinery/atmospherics/pipe/simple/old_pipe)
	var/what = "[machine_type] turned back to its pipe"
	if(machine.node || machine.parent)
		TEST_FAIL("[machine_type] turned away from its pipe: it still has node [machine.node] and pipenet [machine.parent]")
	var/runtimes_before = GLOB.total_runtimes
	turn_machine(machine, SOUTH)
	note("turning [machine] back", runtimes_before)
	check_all(what)
	if(QDELETED(old_pipe))
		TEST_FAIL("[what]: the pipe was deleted")
		return
	if(!(machine.node == old_pipe && old_pipe.parent && machine.parent == old_pipe.parent))
		TEST_FAIL("[what]: it isn't on the pipe and that pipe's pipenet: node [machine.node], pipenet [machine.parent], the pipe's pipenet [old_pipe.parent]")
		return
	if(!(machine in old_pipe.pipeline_expansion()))
		TEST_FAIL("[what]: the pipe doesn't point at it")
	if(abs(old_pipe.parent.air.total_moles() - 100) > 0.01)
		TEST_FAIL("[what]: the pipe's gas went from 100 to [old_pipe.parent.air.total_moles()] mol")

/// The machine faces an empty tile, so it has no node or pipenet, and is turned toward a lone pipe: it joins that pipe's pipenet.
/datum/unit_test/room_test/pipenet_build/machine_turn/proc/run_from_nothing()
	var/obj/machinery/atmospherics/unary/machine = map_place(machine_type, 2, 3, SOUTH)
	var/obj/machinery/atmospherics/pipe/simple/new_pipe = map_place(/obj/machinery/atmospherics/pipe/simple/visible, 3, 3, EAST)
	link_and_build()
	var/what = "[machine_type] facing nothing turned toward a pipe"
	if(machine.node || machine.parent)
		TEST_FAIL("[what]: it has node [machine.node] and pipenet [machine.parent] before the turn")
		return
	var/runtimes_before = GLOB.total_runtimes
	turn_machine(machine, EAST)
	note("turning [machine] from nothing", runtimes_before)
	check_all(what)
	if(!(machine.node == new_pipe && new_pipe.parent && machine.parent == new_pipe.parent))
		TEST_FAIL("[what]: it isn't on the pipe it faces and that pipe's pipenet")

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_from_nothing
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "from_none"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_from_nothing
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "from_none"

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_from_stub
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "stub"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_from_stub
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "stub"

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_to_lone_pipe
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "lone"

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_to_line
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "line"

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_to_nothing
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "none"

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_same_dir
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "same"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_to_lone_pipe
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "lone"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_to_line
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "line"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_to_nothing
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "none"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_same_dir
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "same"

/datum/unit_test/room_test/pipenet_build/machine_turn/thermo_to_supply_pipe
	machine_type = /obj/machinery/atmospherics/unary/thermomachine
	target = "supply"

/datum/unit_test/room_test/pipenet_build/machine_turn/gas_node_to_supply_pipe
	machine_type = /obj/machinery/atmospherics/unary/reactor_gas_node
	target = "supply"
