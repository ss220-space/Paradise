import { LabeledList, ProgressBar, Section, Stack } from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';

import { useBackend } from '../backend';
import { GASES } from '../constants';
import { Window } from '../layouts';
import { AtmosHandbookContent } from './common/AtmosHandbook';
import { type AtmosMachine, AtmosMachineView } from './common/AtmosMachine';

type AtmosTankControlData = {
  sensors: Sensor[];
  inlets?: AtmosMachine[];
  outlets?: AtmosMachine[];
};

type Sensor = {
  name: string;
  pressure: number;
  temperature: number;
};

export const AtmosTankControl = (props) => {
  const { data } = useBackend<AtmosTankControlData>();

  const sensors_list = data.sensors || [];

  const isValidNumber = (value: unknown): value is number => {
    return typeof value === 'number' && !Number.isNaN(value);
  };

  return (
    <Window width={400} height={600}>
      <Window.Content scrollable>
        <Stack vertical fill>
          <Stack.Item>
            {sensors_list.map((s, index) => (
              <Section key={index} title={s.name} scrollable>
                <LabeledList>
                  {isValidNumber(s.pressure) ? (
                    <LabeledList.Item label="Pressure">
                      {s.pressure} kpa
                    </LabeledList.Item>
                  ) : (
                    ''
                  )}
                  {isValidNumber(s.pressure) ? (
                    <LabeledList.Item label="Temperature">
                      {s.temperature} K
                    </LabeledList.Item>
                  ) : (
                    ''
                  )}

                  {GASES.map((g) =>
                    s[g.path] ? (
                      <LabeledList.Item key={g.id} label={g.label}>
                        <ProgressBar
                          color={g.color}
                          value={s[g.path]}
                          minValue={0}
                          maxValue={100}
                        >
                          {`${toFixed(s[g.path], 2)}%`}
                        </ProgressBar>
                      </LabeledList.Item>
                    ) : (
                      ''
                    ),
                  )}
                </LabeledList>
              </Section>
            ))}
          </Stack.Item>
          <Stack.Item>
            <Section title="Inlets" scrollable>
              {data.inlets?.map((inlet) => (
                <AtmosMachineView key={inlet.uid} {...inlet} />
              ))}
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Section title="Outlets" scrollable>
              {data.outlets?.map((outlet) => (
                <AtmosMachineView key={outlet.uid} {...outlet} />
              ))}
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <AtmosHandbookContent />
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
