import {
  Box,
  Button,
  LabeledList,
  NumberInput,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { capitalize } from 'tgui-core/string';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type SpaceHeaterData = {
  chemHacked: BooleanLike;
  beaker: BooleanLike;
  hasPowercell: BooleanLike;
  on: BooleanLike;
  powerLevel: number;
  targetTemp: number;
  currentTemp: number;
  open: BooleanLike;
  mode: string;
  minTemp: number;
  maxTemp: number;
};

export const SpaceHeater = (_props: unknown) => {
  const { act, data } = useBackend<SpaceHeaterData>();
  const {
    chemHacked,
    beaker,
    hasPowercell,
    on,
    powerLevel,
    targetTemp,
    currentTemp,
    open,
    mode,
    minTemp,
    maxTemp,
  } = data;
  return (
    <Window width={400} height={305}>
      <Window.Content>
        <Section
          title="Power"
          buttons={
            <>
              {!!chemHacked && (
                <Button
                  icon="eject"
                  content="Eject beaker"
                  disabled={!beaker}
                  onClick={() => act('ejectBeaker')}
                />
              )}
              <Button
                icon="eject"
                content="Eject Cell"
                disabled={!hasPowercell || !open}
                onClick={() => act('eject')}
              />
              <Button
                icon={on ? 'power-off' : 'times'}
                content={on ? 'On' : 'Off'}
                selected={on}
                disabled={!hasPowercell}
                onClick={() => act('power')}
              />
            </>
          }
        >
          <LabeledList>
            <LabeledList.Item
              label="Cell"
              color={!hasPowercell ? 'bad' : undefined}
            >
              {(hasPowercell && (
                <ProgressBar
                  value={powerLevel / 100}
                  ranges={{
                    good: [0.6, Infinity],
                    average: [0.3, 0.6],
                    bad: [-Infinity, 0.3],
                  }}
                >
                  {`${powerLevel}%`}
                </ProgressBar>
              )) ||
                'None'}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Thermostat">
          <LabeledList>
            <LabeledList.Item label="Current Temperature">
              <Box
                fontSize="18px"
                color={
                  Math.abs(targetTemp - currentTemp) > 50
                    ? 'bad'
                    : Math.abs(targetTemp - currentTemp) > 20
                      ? 'average'
                      : 'good'
                }
              >
                {currentTemp}°C
              </Box>
            </LabeledList.Item>
            <LabeledList.Item label="Target Temperature">
              {(open && (
                <NumberInput
                  animated
                  value={parseFloat(targetTemp.toString())}
                  width="65px"
                  unit="°C"
                  step={1}
                  minValue={minTemp}
                  maxValue={maxTemp}
                  onChange={(value) =>
                    act('target', {
                      target: value,
                    })
                  }
                />
              )) ||
                `${targetTemp}°C`}
            </LabeledList.Item>
            <LabeledList.Item label="Mode">
              {(!open && capitalize(mode)) || (
                <>
                  <Button
                    icon="thermometer-half"
                    content="Auto"
                    selected={mode === 'auto'}
                    onClick={() =>
                      act('mode', {
                        mode: 'auto',
                      })
                    }
                  />
                  <Button
                    icon="fire-alt"
                    content="Heat"
                    selected={mode === 'heat'}
                    onClick={() =>
                      act('mode', {
                        mode: 'heat',
                      })
                    }
                  />
                  <Button
                    icon="fan"
                    content="Cool"
                    selected={mode === 'cool'}
                    onClick={() =>
                      act('mode', {
                        mode: 'cool',
                      })
                    }
                  />
                </>
              )}
            </LabeledList.Item>
            <LabeledList.Divider />
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
