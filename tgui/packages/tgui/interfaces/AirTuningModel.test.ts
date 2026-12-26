import { describe, expect, it } from 'bun:test';
import { estimateOutcomes } from './AirTuningModel';

// The outcomes of the model this one is ported from: breach, spread, pull,
// room time, hall time, neighbour at the seal, neighbour trips, throw reach, slip reach.
const REFERENCE = [
  [3.65, 1, 1, 0.641509, 5.990132, 0.559393, true, 3, 6],
  [1, 1, 1, 1.372006, 12.532108, 0.675679, true, 1, 3],
  [0.5, 0.5, 1, 2.633643, 24.949615, 0.839414, false, 1, 2],
  [0.25, 0.5, 0.5, 4.636616, 42.96992, 0.850599, false, 0, 1],
  [0.25, 1, 1, 4.377588, 39.562696, 0.772825, true, 0, 1],
  [1, 0.25, 1, 2.150086, 22.753914, 0.890819, false, 1, 2],
  [1, 1.5, 1, 1.285466, 11.396334, 0.605952, true, 1, 3],
  [1, 1, 0, 1.372006, 12.532108, 0.675679, true, 0, 0],
  [1, 1, 0.5, 1.372006, 12.532108, 0.675679, true, 1, 2],
  [1, 1, 2, 1.372006, 12.532108, 0.675679, true, 2, 4],
  [0.25, 0.25, 1, 5.154655, 49.784366, 0.914058, false, 0, 1],
  [3.65, 1.5, 1, 0.554107, 4.854221, 0.43827, true, 3, 7],
  [3.65, 0.25, 1, 1.422191, 16.212245, 0.878416, false, 2, 2],
  [0.25, 1.5, 1, 4.291243, 38.426954, 0.746618, true, 0, 1],
] as const;

describe('estimateOutcomes', () => {
  for (const row of REFERENCE) {
    const [breach, spread, pull, room, hall, seal, trips, thrown, slips] = row;
    it(`matches the reference at breach ${breach}, spread ${spread}, pull ${pull}`, () => {
      const outcomes = estimateOutcomes({ breach, spread, pull });
      expect(outcomes.roomTime).toBeCloseTo(room, 6);
      expect(outcomes.hallTime).toBeCloseTo(hall, 6);
      expect(outcomes.neighbourAtSeal).toBeCloseTo(seal, 6);
      expect(outcomes.neighbourTrips).toBe(trips);
      expect(outcomes.throwReach).toBe(thrown);
      expect(outcomes.slipReach).toBe(slips);
    });
  }
});
