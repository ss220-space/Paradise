import {
  Box,
  Button,
  Collapsible,
  LabeledList,
  NoticeBox,
  Section,
  Slider,
  Stack,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  type AirAxes,
  ALARM_TRIP_FRACTION,
  estimateOutcomes,
} from './AirTuningModel';

type SettingName =
  | 'air_breach_speed'
  | 'air_spread'
  | 'air_pull'
  | 'air_mixing_scale'
  | 'air_cycle_wait';

type PresetName = 'round_start' | 'default' | 'hardcore' | 'soft' | 'forgiving';

type PresetValues = Pick<
  Record<SettingName, number>,
  'air_breach_speed' | 'air_spread' | 'air_pull'
>;

type LiveAir = {
  breach: number;
  spread: number;
  mixing: number;
  pull: number;
  tick_seconds: number;
  cycles_per_second: number | null;
  fallbacks: number;
  milla_ms: number;
  cost_per_second: number;
  windy_tiles: number;
  alarm_trips: number;
};

type PushSettings = {
  force_scale: number;
  r_sound: number;
  r_stagger: number;
  r_slip: number;
  r_throw: number;
  throw_cap: number;
};

type AirTuningData = {
  limits: Record<SettingName, { min: number; max: number; default: number }>;
  presets: Record<PresetName, PresetValues>;
  settings: Record<SettingName, number>;
  live: LiveAir;
  push: PushSettings;
};

// A hair under 0.05: Slider floors value / step, and 0.3 / 0.05 is 5.999…,
// so an exact step would make a drag start one step too low.
const SLIDER_STEP = 0.05 - 1e-9;

const PRESETS: [PresetName, string, string][] = [
  [
    'default',
    'Обычный',
    'Значения по умолчанию из кода, без учёта конфига сервера',
  ],
  ['hardcore', 'Хардкор', 'Пробоина опустошает отсек почти мгновенно'],
  [
    'soft',
    'Мягкий',
    'Пробоина как в обычном, но между отсеками воздух идёт вдвое медленнее',
  ],
  ['forgiving', 'Щадящий', 'Самая медленная пробоина и слабый ветер'],
  ['round_start', 'Начало раунда', 'Значения, с которыми начался раунд'],
];

// Keeps the decimal point: Slider's text field stops reading at a comma.
const fixed = (value: number, digits = 2) => value.toFixed(digits);

const rounded = (value: number) => Number(value.toFixed(4));

const tiles = (reach: number) => (reach ? `до ${reach} тайл.` : 'нет');

type SettingProps = {
  name: SettingName;
  label: string;
  hint: string;
  unit?: string;
};

const Setting = (props: SettingProps) => {
  const { name, label, hint, unit } = props;
  const { act, data } = useBackend<AirTuningData>();
  const { min, max, default: standard } = data.limits[name];
  const current = data.settings[name];

  // Slider also reports a plain click, which must not round a stored value.
  const change = (value: number) => {
    if (rounded(value) !== rounded(current)) {
      act('set', { setting: name, value: rounded(value) });
    }
  };

  return (
    <LabeledList.Item label={label} tooltip={hint}>
      <Stack align="center">
        <Stack.Item grow>
          <Slider
            value={current}
            minValue={min}
            maxValue={max}
            step={SLIDER_STEP}
            unit={unit}
            format={(value) => fixed(value)}
            onChange={(_event, value) => change(value)}
          />
        </Stack.Item>
        <Stack.Item width="11em" color="label">
          по умолчанию {fixed(standard)}
        </Stack.Item>
      </Stack>
    </LabeledList.Item>
  );
};

const Presets = () => {
  const { act, data } = useBackend<AirTuningData>();
  const { presets, settings } = data;

  const isActive = (values: PresetValues) =>
    settings.air_breach_speed === values.air_breach_speed &&
    settings.air_spread === values.air_spread &&
    settings.air_pull === values.air_pull;

  return (
    <Section title="Пресеты">
      {PRESETS.map(([name, label, hint]) => (
        <Button
          key={name}
          selected={isActive(presets[name])}
          tooltip={hint}
          onClick={() => act('preset', { preset: name })}
        >
          {label}
        </Button>
      ))}
    </Section>
  );
};

const Estimate = (props: { axes: AirAxes }) => {
  const outcomes = estimateOutcomes(props.axes);

  return (
    <Section fill title="Оценка: пробоина в 1 тайл">
      <LabeledList>
        <LabeledList.Item
          label="Отсек 10×10"
          tooltip="Когда давление упадёт до 10%"
        >
          ≈ {fixed(outcomes.roomTime, 1)} с
        </LabeledList.Item>
        <LabeledList.Item
          label="Зал 30×30"
          tooltip="Когда давление упадёт до 10%"
        >
          ≈ {fixed(outcomes.hallTime, 1)} с
        </LabeledList.Item>
        <LabeledList.Item
          label="Соседний отсек"
          tooltip={`Сколько давления останется, когда закроется пожарный шлюз. Ниже ${ALARM_TRIP_FRACTION * 100}% срабатывает его воздушная тревога`}
          color={outcomes.neighbourTrips ? 'bad' : 'good'}
        >
          ≈ {fixed(outcomes.neighbourAtSeal * 100, 0)}%,{' '}
          {outcomes.neighbourTrips ? 'тревога' : 'без тревоги'}
        </LabeledList.Item>
        <LabeledList.Item label="Отбрасывает">
          {tiles(outcomes.throwReach)}
        </LabeledList.Item>
        <LabeledList.Item label="Сбивает с ног">
          {tiles(outcomes.slipReach)}
        </LabeledList.Item>
      </LabeledList>
      <Box mt={1} color="label">
        Расчёт по модели, а не замер: для цикла 0.1 с и стандартных порогов
        ветра.
      </Box>
    </Section>
  );
};

const Live = () => {
  const { data } = useBackend<AirTuningData>();
  const { live } = data;

  return (
    <Section fill title="Сейчас в раунде">
      <LabeledList>
        <LabeledList.Item label="Скорость пробоины">
          {fixed(live.breach)}
        </LabeledList.Item>
        <LabeledList.Item label="Перетекание">
          {fixed(live.spread)}
        </LabeledList.Item>
        <LabeledList.Item label="Сила ветра">
          {fixed(live.pull)}
        </LabeledList.Item>
        <LabeledList.Item label="Перемешивание">
          {fixed(live.mixing)}
        </LabeledList.Item>
        <LabeledList.Item label="Последний цикл">
          {fixed(live.tick_seconds)} с
        </LabeledList.Item>
        <LabeledList.Item label="Циклов в секунду">
          {live.cycles_per_second === null
            ? 'идёт замер'
            : fixed(live.cycles_per_second, 1)}
        </LabeledList.Item>
        <LabeledList.Item label="Расчёт MILLA">
          {fixed(live.milla_ms, 1)} мс
        </LabeledList.Item>
        <LabeledList.Item label="Нагрузка SSair">
          {fixed(live.cost_per_second, 0)} мс/с
        </LabeledList.Item>
        <LabeledList.Item
          label="Сбои расчёта"
          tooltip="Сколько раз с запуска сервера MILLA переходила на старый метод"
          color={live.fallbacks ? 'bad' : undefined}
        >
          {live.fallbacks}
        </LabeledList.Item>
        <LabeledList.Item label="Тайлы с ветром">
          {live.windy_tiles}
        </LabeledList.Item>
        <LabeledList.Item
          label="Тревоги"
          tooltip="Сколько раз за раунд воздушные тревоги сработали от падения давления"
        >
          {live.alarm_trips}
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};

const Advanced = () => {
  const { data } = useBackend<AirTuningData>();
  const { push } = data;

  return (
    <Collapsible title="Дополнительно">
      <Section>
        <LabeledList>
          <Setting
            name="air_mixing_scale"
            label="Перемешивание"
            hint="Как быстро газы и тепло расходятся в неподвижном воздухе"
          />
          <Setting
            name="air_cycle_wait"
            label="Цикл воздуха"
            hint="Игровое время между расчётами воздуха. Чем короче, тем выше нагрузка на сервер"
            unit="с"
          />
        </LabeledList>
      </Section>
      <Section title="Пороги ветра (меняются только в конфиге или через VV)">
        <LabeledList>
          <LabeledList.Item label="Множитель силы">
            {fixed(push.force_scale)}
          </LabeledList.Item>
          <LabeledList.Item label="Слышно ветер">
            {fixed(push.r_sound)}
          </LabeledList.Item>
          <LabeledList.Item label="Сдвигает на шаг">
            {fixed(push.r_stagger)}
          </LabeledList.Item>
          <LabeledList.Item label="Сбивает с ног">
            {fixed(push.r_slip)}
          </LabeledList.Item>
          <LabeledList.Item label="Отбрасывает">
            {fixed(push.r_throw)}
          </LabeledList.Item>
          <LabeledList.Item label="Бросков в секунду">
            не больше {push.throw_cap}
          </LabeledList.Item>
        </LabeledList>
      </Section>
    </Collapsible>
  );
};

export const AirTuning = () => {
  const { data } = useBackend<AirTuningData>();
  const { settings } = data;

  return (
    <Window width={620} height={640} title="Настройка воздуха" theme="admin">
      <Window.Content scrollable>
        <NoticeBox info>
          Изменения действуют со следующего цикла воздуха до конца раунда или до
          перезагрузки конфигурации. Администрация видит каждое изменение.
        </NoticeBox>
        <Presets />
        <Section title="Настройки">
          <LabeledList>
            <Setting
              name="air_breach_speed"
              label="Скорость пробоины"
              hint="Как быстро воздух уходит через дыру в космос"
            />
            <Setting
              name="air_spread"
              label="Перетекание"
              hint="Как быстро воздух идёт между тайлами и отсеками. Чем выше, тем больше нагрузка на сервер"
            />
            <Setting
              name="air_pull"
              label="Сила ветра"
              hint="Как сильно поток воздуха тащит людей и предметы"
            />
          </LabeledList>
        </Section>
        <Stack mb={1}>
          <Stack.Item grow basis={0}>
            <Estimate
              axes={{
                breach: settings.air_breach_speed,
                spread: settings.air_spread,
                pull: settings.air_pull,
              }}
            />
          </Stack.Item>
          <Stack.Item grow basis={0}>
            <Live />
          </Stack.Item>
        </Stack>
        <Advanced />
      </Window.Content>
    </Window>
  );
};
