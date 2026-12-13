import { declensionRu } from 'common/l10n';
import {
  AnimatedNumber,
  Box,
  Button,
  Icon,
  LabeledList,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import { type TreatmentReadout, TreatmentVitals } from './TreatmentVitals';

const damageTypes = [
  {
    label: 'Удушье',
    type: 'oxyLoss',
  },
  {
    label: 'Отравление',
    type: 'toxLoss',
  },
  {
    label: 'Механические повреждения',
    type: 'bruteLoss',
  },
  {
    label: 'Термические повреждения',
    type: 'fireLoss',
  },
];

const statNames = [
  ['good', 'В сознании'],
  ['average', 'Без сознания'],
  ['bad', 'Смерть'],
];

export const Cryo = (props: unknown) => {
  return (
    <Window width={520} height={490}>
      <Window.Content scrollable>
        <CryoContent />
      </Window.Content>
    </Window>
  );
};

type CryoData = {
  isOperating: boolean;
  hasOccupant: boolean;
  occupant: Occupant & { treatment?: TreatmentReadout };
  cellTemperature: number;
  cellTemperatureStatus: string;
  isBeakerLoaded: boolean;
  auto_eject_healthy: boolean;
  auto_eject_dead: boolean;
};

const CryoContent = (props: unknown) => {
  const { act, data } = useBackend<CryoData>();
  const {
    isOperating,
    hasOccupant,
    occupant,
    cellTemperature,
    cellTemperatureStatus,
    isBeakerLoaded,
    auto_eject_healthy,
    auto_eject_dead,
  } = data;
  return (
    <Stack fill vertical>
      <Stack.Item grow={2}>
        <Section
          title="Пациент"
          fill
          buttons={
            <Button
              icon="user-slash"
              onClick={() => act('ejectOccupant')}
              disabled={!hasOccupant}
            >
              Извлечь
            </Button>
          }
        >
          {hasOccupant ? (
            <LabeledList>
              <LabeledList.Item label="Пациент">
                {occupant.name || 'Имя неизвестно'}
              </LabeledList.Item>
              {occupant.treatment ? (
                <LabeledList.Item label="Состояние организма">
                  {occupant.treatment.condition}
                </LabeledList.Item>
              ) : (
                <LabeledList.Item label="Оценка здоровья">
                  <ProgressBar
                    minValue={occupant.health}
                    maxValue={occupant.maxHealth}
                    value={occupant.health / occupant.maxHealth}
                    color={occupant.health > 0 ? 'good' : 'average'}
                  >
                    <AnimatedNumber value={Math.round(occupant.health)} />
                  </ProgressBar>
                </LabeledList.Item>
              )}
              <LabeledList.Item
                label="Состояние"
                color={statNames[occupant.stat][0]}
              >
                {statNames[occupant.stat][1]}
              </LabeledList.Item>
              <LabeledList.Item label="Температура тела">
                <AnimatedNumber value={Math.round(occupant.bodyTemperature)} />{' '}
                K
              </LabeledList.Item>
              <LabeledList.Divider />
              {occupant.treatment ? (
                <TreatmentVitals data={occupant.treatment} />
              ) : (
                damageTypes.map((damageType) => (
                  <LabeledList.Item
                    key={damageType.type}
                    label={damageType.label}
                  >
                    <ProgressBar
                      value={occupant[damageType.type] / 100}
                      ranges={{ bad: [0.01, Infinity] }}
                    >
                      <AnimatedNumber
                        value={Math.round(occupant[damageType.type])}
                      />
                    </ProgressBar>
                  </LabeledList.Item>
                ))
              )}
            </LabeledList>
          ) : (
            <Stack fill textAlign="center">
              <Stack.Item grow={1} align="center" color="label">
                <Icon name="user-slash" mb="0.5rem" size={5} />
                <br />
                Пациент не обнаружен.
              </Stack.Item>
            </Stack>
          )}
        </Section>
      </Stack.Item>
      <Stack.Item grow>
        <Section
          title="Криокапсула"
          fill
          buttons={
            <Button
              icon="eject"
              onClick={() => act('ejectBeaker')}
              disabled={!isBeakerLoaded}
            >
              Извлечь ёмкость.
            </Button>
          }
        >
          <LabeledList>
            <LabeledList.Item label="Питание">
              <Button
                icon="power-off"
                onClick={() => act(isOperating ? 'switchOff' : 'switchOn')}
                selected={isOperating}
              >
                {isOperating ? 'Вкл' : 'Выкл'}
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Температура" color={cellTemperatureStatus}>
              <AnimatedNumber value={cellTemperature} /> K
            </LabeledList.Item>
            <LabeledList.Item label="Ёмкость">
              <CryoBeaker />
            </LabeledList.Item>
            <LabeledList.Divider />
            <LabeledList.Item label="Автоизвлечение здоровых пациентов">
              <Button
                icon={auto_eject_healthy ? 'toggle-on' : 'toggle-off'}
                selected={auto_eject_healthy}
                onClick={() =>
                  act(
                    auto_eject_healthy
                      ? 'auto_eject_healthy_off'
                      : 'auto_eject_healthy_on',
                  )
                }
              >
                {auto_eject_healthy ? 'Вкл' : 'Выкл'}
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Автоизвлечение мёртвых пациентов">
              <Button
                icon={auto_eject_dead ? 'toggle-on' : 'toggle-off'}
                selected={auto_eject_dead}
                onClick={() =>
                  act(
                    auto_eject_dead
                      ? 'auto_eject_dead_off'
                      : 'auto_eject_dead_on',
                  )
                }
              >
                {auto_eject_dead ? 'Вкл' : 'Выкл'}
              </Button>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Stack.Item>
    </Stack>
  );
};

type CryoBeakerData = {
  isBeakerLoaded: boolean;
  beakerLabel: string;
  beakerVolume: number;
};

const CryoBeaker = (props: unknown) => {
  const { data } = useBackend<CryoBeakerData>();
  const { isBeakerLoaded, beakerLabel, beakerVolume } = data;
  if (isBeakerLoaded) {
    return (
      <>
        {beakerLabel ? (
          `«${beakerLabel}»`
        ) : (
          <Box color="average">Ёмкость не подписана</Box>
        )}
        <Box color={!beakerVolume && 'bad'}>
          {beakerVolume ? (
            <AnimatedNumber
              value={beakerVolume}
              format={(v) => {
                const num = Math.round(v);
                const leftText = declensionRu(
                  num,
                  'Осталась',
                  'Остались',
                  'Осталось',
                );
                const unitText = declensionRu(
                  num,
                  'единица',
                  'единицы',
                  'единиц',
                );
                return `${leftText} ${num} ${unitText}`;
              }}
            />
          ) : (
            'Ёмкость пуста'
          )}
        </Box>
      </>
    );
  } else {
    return <Box color="average">Ёмкость не установлена</Box>;
  }
};
