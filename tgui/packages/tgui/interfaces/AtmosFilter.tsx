import {
  Button,
  LabeledList,
  NumberInput,
  Section,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { useBackend } from '../backend';
import { GASES } from '../constants';
import { Window } from '../layouts';

type AtmosData = {
  filter_type: Record<string, BooleanLike>;
} & AtmosBase;

export interface AtmosBase {
  on: boolean;
  pressure: number;
  max_pressure: number;
}

export const AtmosFilter = (props: unknown) => {
  const { act, data } = useBackend<AtmosData>();
  const { on, rate, max_rate, filter_types } = data;

  return (
    <Window width={380} height={220}>
      <Window.Content>
        <Section>
          <LabeledList>
            <LabeledList.Item label="Power">
              <Button
                icon={on ? 'power-off' : 'power-off'}
                color={on ? null : 'red'}
                selected={on}
                onClick={() => act('power')}
              >
                {on ? 'On' : 'Off'}
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Rate">
              <Button
                icon="fast-backward"
                textAlign="center"
                disabled={rate === 0}
                width={2.2}
                onClick={() =>
                  act('rate', {
                    rate: 'min',
                  })
                }
              />
              <NumberInput
                animated
                unit="kPa"
                width={6.1}
                lineHeight={1.5}
                step={10}
                minValue={0}
                maxValue={max_rate}
                tickWhileDragging
                value={rate}
                onChange={(value) =>
                  act('rate', {
                    rate: value,
                  })
                }
              />
              <Button
                icon="fast-forward"
                textAlign="center"
                disabled={rate === max_rate}
                width={2.2}
                onClick={() =>
                  act('rate', {
                    rate: 'max',
                  })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label="Filter">
              {GASES.map((filter) => (
                <Button
                  key={filter.label}
                  selected={filter.path in filter_types}
                  onClick={() =>
                    act('toggle_filter', {
                      val: filter.path,
                    })
                  }
                >
                  {filter.label}
                </Button>
              ))}
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
