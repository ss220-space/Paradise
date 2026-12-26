/**
 * Estimates how a breach plays out at given air settings.
 *
 * A lumped model fitted to MILLA's flux air model at 0.1 s air cycles and the
 * default wind push thresholds. Times are game seconds, pressures are
 * fractions of one atmosphere, reaches are tiles from the hole.
 */

export type AirAxes = {
  breach: number;
  spread: number;
  pull: number;
};

export type AirOutcomes = {
  /** When a 10x10 room is down to 10% pressure. */
  roomTime: number;
  /** When a 30x30 hall is down to 10% pressure. */
  hallTime: number;
  /** What a 10x10 room next door has left when the firelock seals. */
  neighbourAtSeal: number;
  /** Whether that is low enough to trip the next room's air alarm. */
  neighbourTrips: boolean;
  /** How far from the hole a standing human is thrown. */
  throwReach: number;
  /** How far from the hole a standing human slips. */
  slipReach: number;
};

/** The pressure fraction under which an air alarm trips. */
export const ALARM_TRIP_FRACTION = 0.8;

const TICK = 0.1;
const TILE_CONDUCTANCE = 100 / 0.15;
const VENT_CONDUCTANCE = 230;

type Room = { tiles: number; resistance: number };
const ROOM: Room = { tiles: 100, resistance: 0.7498 };
const HALL: Room = { tiles: 900, resistance: 1.0961 };

/** Resistances of a breached 10x10 room, of its neighbour behind one doorway, and their shared part. */
const BREACHED_RESISTANCE = 0.75;
const NEIGHBOUR_RESISTANCE = 3.5;
const SHARED_RESISTANCE = 0.162;
const DEPARTMENT_ROOM_TILES = 100;
/** Mean wait for the machinery pass that trips the alarm, plus the time a firelock takes to become airtight. */
const SEAL_DELAY = 0.125 + 0.5;

/** The wind's dynamic pressure 1 to 6 tiles from the hole at breach speed 1 and spread 1. */
const WIND_AT_1 = [33292, 4079, 1080, 490, 290, 244];
const WIND_RESISTANCE = 1.07;
const WIND_MAX_REACH = 15;
const WIND_FALLOFF = 2.7;
const THROW_WIND = 4800;
const SLIP_WIND = 800;

const timeToTenth = (breach: number, spread: number, room: Room) => {
  const tau =
    room.tiles *
    (1 / (VENT_CONDUCTANCE * breach) +
      room.resistance / (TILE_CONDUCTANCE * spread));
  return (TICK * Math.log(10)) / Math.log(1 + TICK / tau);
};

const neighbourAtSeal = (breach: number, spread: number) => {
  const tile = TILE_CONDUCTANCE * spread;
  const z11 = 1 / (VENT_CONDUCTANCE * breach) + BREACHED_RESISTANCE / tile;
  const z12 = SHARED_RESISTANCE / tile;
  const z22 = NEIGHBOUR_RESISTANCE / tile;
  const det = z11 * z22 - z12 * z12;
  const g11 = z22 / det;
  const g12 = -z12 / det;
  const g22 = z11 / det;
  const step = TICK / DEPARTMENT_ROOM_TILES;
  const a11 = 1 - step * (2 * g12 - g11 - g22);
  const a12 = -step * (g22 - g12);
  const a22 = 1 + step * g22;
  const d = a11 * a22 - a12 * a12;

  let breached = 1;
  const neighbour = [1];
  const tick = () => {
    const last = neighbour[neighbour.length - 1];
    neighbour.push((a11 * last - a12 * breached) / d);
    breached = (a22 * breached - a12 * last) / d;
  };
  while (breached >= ALARM_TRIP_FRACTION) {
    tick();
  }
  const seal = (neighbour.length - 1) * TICK + SEAL_DELAY;
  const sealTick = Math.floor(seal / TICK);
  while (neighbour.length <= sealTick + 1) {
    tick();
  }
  const part = seal / TICK - sealTick;
  return neighbour[sealTick] ** (1 - part) * neighbour[sealTick + 1] ** part;
};

const windByTile = (breach: number, spread: number) => {
  const conductance = (breach: number, spread: number) =>
    1 /
    (1 / (VENT_CONDUCTANCE * breach) +
      WIND_RESISTANCE / (TILE_CONDUCTANCE * spread));
  const flow = conductance(breach, spread) / conductance(1, 1);
  const far = flow ** 2;
  const atHole = flow * breach;
  const wind = WIND_AT_1.map((value, index) => {
    if (index === 0) return value * atHole;
    if (index === 1) return value * Math.sqrt(atHole * far);
    return value * far;
  });
  const last = wind.length;
  for (let tile = last + 1; tile <= WIND_MAX_REACH; tile++) {
    wind.push(wind[last - 1] * (last / tile) ** WIND_FALLOFF);
  }
  return wind;
};

const reachOf = (wind: number[], line: number) => {
  const reach = wind.findIndex((value) => value < line);
  return reach === -1 ? wind.length : reach;
};

export const estimateOutcomes = (axes: AirAxes): AirOutcomes => {
  const { breach, spread, pull } = axes;
  const neighbour = neighbourAtSeal(breach, spread);
  const wind = windByTile(breach, spread);
  return {
    roomTime: timeToTenth(breach, spread, ROOM),
    hallTime: timeToTenth(breach, spread, HALL),
    neighbourAtSeal: neighbour,
    neighbourTrips: neighbour < ALARM_TRIP_FRACTION,
    throwReach: reachOf(wind, THROW_WIND / pull),
    slipReach: reachOf(wind, SLIP_WIND / pull),
  };
};
