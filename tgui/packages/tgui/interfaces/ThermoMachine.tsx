import {
  AnimatedNumber,
  Button,
  LabeledList,
  NumberInput,
  Section,
} from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type ThermoMachineData = {
  on: boolean;
  pressure: number;
  temperature: number;
  min: number;
  max: number;
  target: number;
  initial: number;
};

export const ThermoMachine = (_props: unknown) => {
  const { act, data } = useBackend<ThermoMachineData>();
  const { on, pressure, temperature, min, max, target, initial } = data;
  return (
    <Window width={300} height={350}>
      <Window.Content>
        <Section title="Статус">
          <LabeledList>
            <LabeledList.Item label="Температура">
              <AnimatedNumber
                value={temperature}
                format={(value) => toFixed(value, 2)}
              />
              {' K'}
            </LabeledList.Item>
            <LabeledList.Item label="Давление">
              <AnimatedNumber
                value={pressure}
                format={(value) => toFixed(value, 2)}
              />
              {' кПа'}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section
          title="Управление"
          buttons={
            <Button
              icon={on ? 'power-off' : 'times'}
              selected={on}
              onClick={() => act('power')}
            >
              {on ? 'Вкл' : 'Выкл'}
            </Button>
          }
        >
          <LabeledList>
            <LabeledList.Item label="Целевая температура">
              <NumberInput
                animated
                tickWhileDragging
                value={Math.round(target)}
                unit="K"
                width="62px"
                minValue={Math.round(min)}
                maxValue={Math.round(max)}
                step={5}
                stepPixelSize={3}
                onChange={(value) =>
                  act('target', {
                    target: value,
                  })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label="Presets">
              <Button
                icon="fast-backward"
                disabled={target === min}
                onClick={() =>
                  act('target', {
                    target: min,
                  })
                }
              >
                Минимальная температура
              </Button>
              <Button
                icon="sync"
                disabled={target === initial}
                onClick={() =>
                  act('target', {
                    target: initial,
                  })
                }
              >
                Комнатная температура
              </Button>
              <Button
                icon="fast-forward"
                disabled={target === max}
                onClick={() =>
                  act('target', {
                    target: max,
                  })
                }
              >
                Максимальная температура
              </Button>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
