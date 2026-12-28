import {
  Button,
  LabeledList,
  NoticeBox,
  NumberInput,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type HeatPumpData = {
  on: boolean;
  cooling: boolean;
  connected: boolean;
  target: number;
  minTarget: number;
  maxTarget: number;
  roomTemperature: number | null;
  pipeTemperature: number;
  pipePressure: number;
  heatRate: number;
  ratedHeat: number;
  powerUsage: number;
};

const toKilowatts = (watts: number) => `${(watts / 1000).toFixed(1)} кВт`;

export const HeatPump = (props: unknown) => {
  const { act, data } = useBackend<HeatPumpData>();
  const {
    on,
    cooling,
    connected,
    target,
    minTarget,
    maxTarget,
    roomTemperature,
    pipeTemperature,
    pipePressure,
    heatRate,
    ratedHeat,
    powerUsage,
  } = data;
  return (
    <Window width={420} height={connected ? 300 : 335}>
      <Window.Content>
        {!connected && <NoticeBox>Труба не подключена</NoticeBox>}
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
            <LabeledList.Item label="Режим">
              <Button
                icon={cooling ? 'snowflake' : 'fire'}
                tooltip="Сменить режим"
                onClick={() => act('mode')}
              >
                {cooling ? 'Охлаждение помещения' : 'Обогрев помещения'}
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Целевая температура">
              <NumberInput
                value={target}
                unit="°C"
                minValue={minTarget}
                maxValue={maxTarget}
                step={1}
                stepPixelSize={4}
                onChange={(value) => act('target', { target: value })}
              />
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Состояние">
          <LabeledList>
            <LabeledList.Item label="Помещение">
              {roomTemperature === null ? '—' : `${roomTemperature} °C`}
            </LabeledList.Item>
            <LabeledList.Item label="Труба">
              {pipeTemperature} °C, {pipePressure} кПа
            </LabeledList.Item>
            <LabeledList.Item label="Перенос тепла">
              <ProgressBar value={heatRate} minValue={0} maxValue={ratedHeat}>
                {toKilowatts(heatRate)} / {toKilowatts(ratedHeat)}
              </ProgressBar>
            </LabeledList.Item>
            <LabeledList.Item label="Потребление">
              {toKilowatts(powerUsage)}
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
