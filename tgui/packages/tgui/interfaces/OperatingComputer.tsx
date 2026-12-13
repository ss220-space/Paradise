import {
  Box,
  Button,
  Chart,
  Icon,
  Knob,
  LabeledList,
  ProgressBar,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { round } from 'tgui-core/math';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import { TraumaButtons, TraumaDoll, type TraumaSnapshot } from './common/TraumaDoll';

const stats = [
  ['good', 'В сознании'],
  ['average', 'Без сознания'],
  ['bad', 'Зафиксирована смерть'],
];

const damages = [
  ['Удушье', 'oxyLoss'],
  ['Отравление', 'toxLoss'],
  ['Механические повреждения', 'bruteLoss'],
  ['Термические повреждения', 'fireLoss'],
];

const damageRange: Record<string, [number, number]> = {
  average: [0.25, 0.5],
  bad: [0.5, Infinity],
};

const tempColors = [
  'bad',
  'average',
  'average',
  'good',
  'average',
  'average',
  'bad',
];

type OperatingComputerData = {
  hasOccupant: boolean;
  choice: boolean;
  occupant: Occupant;
};

type VitalSample = {
  time: number;
  pulse: number;
  flowPressure: number;
  oxygenDelivery: number;
  deliveryLabel: string;
  respiratoryRate?: number;
  ventilation?: number;
  saturation?: number | null;
  saturationLabel?: string;
};

type Occupant = {
  current?: VitalSample;
  history?: VitalSample[];
  condition?: string;
  patientId: string;
  traumaDoll?: TraumaSnapshot;
  cardiacAdvice?: string;
  ventilating: boolean;
  gasSupply: string;
  ventilatorBlocker?: string;
  drain?: string;
  stat: number;
  name: string;
  health: number;
  maxHealth: number;
  maxTemp: number;
  bodyTemperature: number;
  btCelsius: number;
  btFaren: number;
  temperatureSuitability: number;
  bloodMax: number;
  bloodLevel: number;
  hasBlood: boolean;
  bloodPercent: number;
  pulse: number;
  inSurgery: boolean;
  surgeries: Surgery[];
};

type Surgery = {
  bodypartName: string;
  surgeryName: string;
  stepName: string;
};

export const OperatingComputer = (_props: unknown) => {
  const { act, data } = useBackend<OperatingComputerData>();
  const { hasOccupant, choice } = data;
  return (
    <Window width={650} height={610}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Tabs>
              <Tabs.Tab
                selected={!choice}
                icon="user"
                onClick={() => act('choiceOff')}
              >
                Пациент
              </Tabs.Tab>
              <Tabs.Tab
                selected={!!choice}
                icon="cog"
                onClick={() => act('choiceOn')}
              >
                Настройки
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {choice ? (
                <OperatingComputerOptions />
              ) : hasOccupant ? (
                <OperatingComputerPatient />
              ) : (
                <OperatingComputerUnoccupied />
              )}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const OperatingComputerPatient = (_props: unknown) => {
  const { data } = useBackend<OperatingComputerData>();
  const { occupant } = data;
  return (
    <Stack vertical>
      <Stack.Item>
        <Section title="Пациент">
          <LabeledList>
            <LabeledList.Item label="Имя">{occupant.name}</LabeledList.Item>
            <LabeledList.Item label="Состояние" color={stats[occupant.stat][0]}>
              {stats[occupant.stat][1]}
            </LabeledList.Item>
            {occupant.current && occupant.history?.length ? (
              <TheatreVitals
                occupant={occupant}
                current={occupant.current}
                history={occupant.history}
              />
            ) : (
              <>
                <LabeledList.Item label="Оценка здоровья">
                  <ProgressBar
                    value={occupant.health / Math.max(1, occupant.maxHealth)}
                    ranges={{
                      good: [0.5, Infinity],
                      average: [0, 0.5],
                      bad: [-Infinity, 0],
                    }}
                  />
                </LabeledList.Item>
                {damages.map((d, i) => (
                  <LabeledList.Item key={i} label={d[0]}>
                    <ProgressBar
                      key={i}
                      value={occupant[d[1]] / 100}
                      ranges={damageRange}
                    >
                      {round(occupant[d[1]], 0)}
                    </ProgressBar>
                  </LabeledList.Item>
                ))}
              </>
            )}
            {!!occupant.hasBlood && (
              <>
                <LabeledList.Item label="Уровень крови">
                  <ProgressBar
                    value={occupant.bloodLevel / Math.max(1, occupant.bloodMax)}
                    ranges={{
                      bad: [-Infinity, 0.6],
                      average: [0.6, 0.9],
                      good: [0.9, Infinity],
                    }}
                  >
                    {occupant.bloodPercent}%, {occupant.bloodLevel}cl
                  </ProgressBar>
                </LabeledList.Item>
                {!occupant.current && (
                  <LabeledList.Item label="Пульс">
                    {occupant.pulse} уд/мин
                  </LabeledList.Item>
                )}
              </>
            )}
            <LabeledList.Item label="Температура тела">
              <ProgressBar
                value={occupant.bodyTemperature / Math.max(1, occupant.maxTemp)}
                color={tempColors[occupant.temperatureSuitability + 3]}
              >
                {round(occupant.btCelsius, 0)}&deg;C,{' '}
                {round(occupant.btFaren, 0)}
                &deg;F
              </ProgressBar>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Stack.Item>
      {occupant.traumaDoll && (
        <Stack.Item>
          <Section
            title="Анализ повреждений"
            buttons={<TraumaButtons patient={occupant.patientId} />}
          >
            <TraumaDoll
              snapshot={occupant.traumaDoll}
              patient={occupant.patientId}
            />
          </Section>
        </Stack.Item>
      )}
      <Stack.Item>
        <Section title="Текущие операции">
          {occupant.inSurgery ? (
            occupant.surgeries.map(
              ({ bodypartName, surgeryName, stepName }) => (
                <Section title={bodypartName} key={bodypartName}>
                  <LabeledList>
                    <LabeledList.Item label="Операция">
                      {surgeryName}
                    </LabeledList.Item>
                    <LabeledList.Item label="Следующий этап">
                      {stepName}
                    </LabeledList.Item>
                  </LabeledList>
                </Section>
              ),
            )
          ) : (
            <Box color="label">Операции в данный момент не проводятся.</Box>
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const TheatreVitals = ({
  occupant,
  current,
  history,
}: {
  occupant: Occupant;
  current: VitalSample;
  history: VitalSample[];
}) => {
  const { act } = useBackend<OperatingComputerData>();
  const baseline = history[0];
  const elapsed = Math.round((current.time - baseline.time) / 10);
  const row = (
    label: string,
    key:
      | 'pulse'
      | 'flowPressure'
      | 'oxygenDelivery'
      | 'respiratoryRate'
      | 'ventilation'
      | 'saturation',
    unit: string,
  ) => {
    const value = current[key];
    const before = baseline[key];
    // Only draw a continuous run of valid readings. A missing signal is not a zero.
    const points: number[][] = [];
    for (const sample of history) {
      const reading = sample[key];
      if (reading == null) {
        points.length = 0;
      } else {
        points.push([sample.time, reading]);
      }
    }
    const change = value != null && before != null ? value - before : null;
    return (
      <LabeledList.Item label={label}>
        {value == null ? 'Нет сигнала' : `${value} ${unit}`}
        {points.length > 1 && (
          <Box inline position="relative" width="6rem" height="1rem" ml={1}>
            <Chart.Line
              fillPositionedParent
              data={points}
              rangeX={[baseline.time, current.time]}
              rangeY={[
                0,
                Math.max(
                  key === 'pulse' ? 150 : key === 'respiratoryRate' ? 40 : 100,
                  ...points.map((point) => point[1]),
                ),
              ]}
              strokeColor="#61c9bc"
            />
          </Box>
        )}
        {!!elapsed && change !== null && (
          <Box inline ml={1} color="label">
            {change === 0
              ? 'без изменений'
              : `${change > 0 ? '+' : ''}${change} ${unit}`}
          </Box>
        )}
      </LabeledList.Item>
    );
  };
  return (
    <>
      <LabeledList.Item label="Состояние органов">
        {occupant.condition}
      </LabeledList.Item>
      {occupant.cardiacAdvice && (
        <LabeledList.Item label="Ритм">
          <Box color="average">{occupant.cardiacAdvice}</Box>
        </LabeledList.Item>
      )}
      <LabeledList.Item label="Динамика">
        {elapsed ? `За последние ${elapsed} с` : 'Первое измерение'}
      </LabeledList.Item>
      {row('Пульс', 'pulse', 'уд/мин')}
      {row('Перфузия', 'flowPressure', '%')}
      {row(current.deliveryLabel, 'oxygenDelivery', '%')}
      {current.respiratoryRate != null && (
        <>
          {row('Самостоятельное дыхание', 'respiratoryRate', '/мин')}
          {row('Вентиляция', 'ventilation', '%')}
          {row(current.saturationLabel || 'Насыщение', 'saturation', '%')}
          <LabeledList.Item label="Аппаратная вентиляция">
            <Button
              selected={!!occupant.ventilating}
              disabled={!occupant.ventilating && !!occupant.ventilatorBlocker}
              onClick={() =>
                act('ventilator', {
                  patient: occupant.patientId,
                })
              }
            >
              {occupant.ventilating ? 'Остановить ИВЛ' : 'Начать ИВЛ'}
            </Button>
            {occupant.ventilatorBlocker || occupant.gasSupply}
          </LabeledList.Item>
        </>
      )}
      {occupant.drain && (
        <LabeledList.Item label="Грудной дренаж">
          {occupant.drain}
        </LabeledList.Item>
      )}
    </>
  );
};

const OperatingComputerUnoccupied = () => {
  return (
    <Stack fill>
      <Stack.Item grow align="center" textAlign="center" color="label">
        <Icon name="user-slash" mb="0.5rem" size={5} />
        <br />
        Пациент не обнаружен.
      </Stack.Item>
    </Stack>
  );
};

type OptionsData = {
  verbose: boolean;
  health: boolean;
  healthAlarm: number;
  oxy: boolean;
  oxyAlarm: number;
  crit: boolean;
};

const OperatingComputerOptions = (_props: unknown) => {
  const { act, data } = useBackend<OptionsData & OperatingComputerData>();
  const field = !!data.occupant.current;
  const { verbose, health, healthAlarm, oxy, oxyAlarm, crit } = data;
  return (
    <LabeledList>
      <LabeledList.Item label="Динамик">
        <Button
          selected={verbose}
          icon={verbose ? 'toggle-on' : 'toggle-off'}
          onClick={() => act(verbose ? 'verboseOff' : 'verboseOn')}
        >
          {verbose ? 'Включён' : 'Выключен'}
        </Button>
      </LabeledList.Item>
      <LabeledList.Item label="Оповещать о состоянии пациента">
        <Button
          selected={health}
          icon={health ? 'toggle-on' : 'toggle-off'}
          onClick={() => act(health ? 'healthOff' : 'healthOn')}
        >
          {health ? 'Включено' : 'Выключено'}
        </Button>
      </LabeledList.Item>
      <LabeledList.Item
        label={field ? 'Порог перфузии, %' : 'Порог оповещения о состоянии'}
      >
        <Knob
          bipolar={!field}
          minValue={field ? 0 : -100}
          maxValue={100}
          value={healthAlarm}
          stepPixelSize={5}
          ml="0"
          onChange={(e, val) =>
            act('health_adj', {
              new: val,
            })
          }
        />
      </LabeledList.Item>
      <LabeledList.Item label="Оповещать о дыхании пациента">
        <Button
          selected={oxy}
          icon={oxy ? 'toggle-on' : 'toggle-off'}
          onClick={() => act(oxy ? 'oxyOff' : 'oxyOn')}
        >
          {oxy ? 'Включено' : 'Выключено'}
        </Button>
      </LabeledList.Item>
      <LabeledList.Item
        label={field ? 'Порог вентиляции, %' : 'Порог оповещения о дыхании'}
      >
        <Knob
          bipolar={!field}
          minValue={field ? 0 : -100}
          maxValue={100}
          value={oxyAlarm}
          stepPixelSize={5}
          ml="0"
          onChange={(e, val) =>
            act('oxy_adj', {
              new: val,
            })
          }
        />
      </LabeledList.Item>
      <LabeledList.Item label="Оповещать о критическом состоянии пациента">
        <Button
          selected={crit}
          icon={crit ? 'toggle-on' : 'toggle-off'}
          onClick={() => act(crit ? 'critOff' : 'critOn')}
        >
          {crit ? 'Включено' : 'Выключено'}
        </Button>
      </LabeledList.Item>
    </LabeledList>
  );
};
