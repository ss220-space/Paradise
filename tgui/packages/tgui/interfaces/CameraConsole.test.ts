import { describe, expect, it } from 'bun:test';
import { selectCameras } from './CameraConsole';

const camera = (name: string, ref: string) => ({
  name,
  x: 1,
  y: 1,
  z: 1,
  ref,
  status: 1,
});

describe('selectCameras', () => {
  it('sorts cameras by name, ignoring case', () => {
    const cameras = [
      camera('Медбей', 'a'),
      camera('bridge', 'b'),
      camera('Armory', 'c'),
      camera('мостик', 'd'),
      camera('Cargo', 'e'),
    ];
    expect(selectCameras(cameras).map((cam) => cam.ref)).toEqual([
      'c',
      'b',
      'e',
      'a',
      'd',
    ]);
  });

  it('keeps the order of cameras with the same name', () => {
    const cameras = [
      camera('hall', 'a'),
      camera('Armory', 'b'),
      camera('Hall', 'c'),
    ];
    expect(selectCameras(cameras).map((cam) => cam.ref)).toEqual([
      'b',
      'a',
      'c',
    ]);
  });

  it('sorts punctuation after letters, as BYOND does', () => {
    const cameras = [camera('Cam_1', 'a'), camera('CamA', 'b')];
    expect(selectCameras(cameras).map((cam) => cam.ref)).toEqual(['b', 'a']);
  });

  it('sorts search results and drops cameras without a name', () => {
    const cameras = [
      camera('Hall 2', 'a'),
      camera('', 'b'),
      camera('Cargo', 'c'),
      camera('hall 1', 'd'),
    ];
    expect(selectCameras(cameras, 'hall').map((cam) => cam.ref)).toEqual([
      'd',
      'a',
    ]);
  });
});
