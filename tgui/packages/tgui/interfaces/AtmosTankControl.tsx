import {
  Box,
  LabeledList,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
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
  supply?: Supply | null;
};

/** A part the tank does not have is undefined, a value that is not measured yet is null. */
type Supply = {
  gas_in?: number | null;
  gas_out?: number | null;
  moles?: number;
  state?: SupplyState | null;
  /** Seconds, only while the tank loses gas */
  lasts?: number;
  feed_pressure?: number;
};

type SupplyState = 'filling' | 'steady' | 'full' | 'losing';

type Sensor = {
  name: string;
  pressure: number;
  temperature: number;
};

const MEASURING = 'измеряется…';

const formatFlow = (flow: number | null) =>
  flow === null ? MEASURING : `${toFixed(flow, 1)} моль/с`;

const formatTime = (seconds: number) => {
  const minutes = Math.floor(seconds / 60);
  if (minutes < 1) {
    return 'меньше минуты';
  }
  const hours = Math.floor(minutes / 60);
  return hours ? `${hours} ч ${minutes % 60} мин` : `${minutes} мин`;
};

const SupplyStateView = (props: Pick<Supply, 'state' | 'lasts'>) => {
  const { state, lasts } = props;
  switch (state) {
    case 'losing':
      return (
        <Box color="average">Убывает, хватит на {formatTime(lasts ?? 0)}</Box>
      );
    case 'filling':
      return <Box color="good">Наполняется</Box>;
    case 'full':
      return <Box color="good">Хранилище полное</Box>;
    case 'steady':
      return <Box>Не меняется</Box>;
    default:
      return <Box color="label">{MEASURING}</Box>;
  }
};

const SupplySection = (props: Supply) => {
  const { gas_in, gas_out, moles, state, lasts, feed_pressure } = props;
  return (
    <Section title="Снабжение">
      <LabeledList>
        {gas_in !== undefined && (
          <LabeledList.Item label="Поступает в хранилище">
            {formatFlow(gas_in)}
          </LabeledList.Item>
        )}
        {gas_out !== undefined && (
          <LabeledList.Item label="Уходит из хранилища">
            {formatFlow(gas_out)}
          </LabeledList.Item>
        )}
        {moles !== undefined && (
          <>
            <LabeledList.Item label="Газа в хранилище">
              {moles.toLocaleString('ru-RU')} моль
            </LabeledList.Item>
            <LabeledList.Item label="Запас">
              <SupplyStateView state={state} lasts={lasts} />
            </LabeledList.Item>
          </>
        )}
        {feed_pressure !== undefined && (
          <LabeledList.Item label="Давление в трубе станции">
            {toFixed(feed_pressure, 1)} кПа
          </LabeledList.Item>
        )}
      </LabeledList>
    </Section>
  );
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
          {data.supply && (
            <Stack.Item>
              <SupplySection {...data.supply} />
            </Stack.Item>
          )}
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
