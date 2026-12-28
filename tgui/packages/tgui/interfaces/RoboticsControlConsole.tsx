import {
  Box,
  Button,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type RoboticsControlConsoleData = {
  can_hack: boolean;
  safety: boolean;
  auth: boolean;
  show_detonate_all: boolean;
  cyborgs?: Cyborg[];
};

type Cyborg = {
  uid: string;
  name: string;
  hackable: boolean;
  emagged: boolean;
  locked_down: boolean;
  status: boolean;
  locstring: string;
  health: number;
  charge: number;
  cell_capacity: number;
  is_hacked: boolean;
  synchronization: boolean;
  module: string;
  is_shell: boolean;
  occupier: string;
};

const MODULE_LABELS = new Map<string, string>([
  ['Generalist', 'Универсальный'],
  ['Medical', 'Медицинский'],
  ['Combat Medical', 'Боевой медицинский'],
  ['Engineering', 'Инженерный'],
  ['Combat Engineering', 'Боевой инженерный'],
  ['Security', 'Служба безопасности'],
  ['Combat Security', 'Боевой модуль СБ'],
  ['Janitor', 'Уборочный'],
  ['Сombat Janitor', 'Боевой уборочный'],
  ['Service', 'Сервисный'],
  ['Miner', 'Шахтёрский'],
  ['Deathsquad', 'Эскадрон смерти'],
  ['Syndicate Bloodhound', 'Ищейка Синдиката'],
  ['Syndicate Medical', 'Медицинский модуль Синдиката'],
  ['Syndicate Saboteur', 'Диверсант Синдиката'],
  ['Destroyer', 'Разрушитель'],
  ['Combat', 'Боевой'],
  ['Hunter', 'Охотник'],
  ['Drone', 'Дрон'],
  ['Cogscarab', 'Механический скарабей'],
  ['Clockwork', 'Часовой механизм'],
  ['Ninja', 'Ниндзя'],
  ['No Module Detected', 'Модуль не обнаружен'],
]);

export const RoboticsControlConsole = (_props: unknown) => {
  const { act, data } = useBackend<RoboticsControlConsoleData>();
  const { safety, show_detonate_all, cyborgs = [] } = data;
  return (
    <Window width={500} height={460}>
      <Window.Content scrollable>
        {!!show_detonate_all && (
          <Section title="Аварийное самоуничтожение">
            <Button
              icon={safety ? 'lock' : 'unlock'}
              selected={safety}
              onClick={() => act('arm', {})}
            >
              {safety ? 'Отключить защиту' : 'Включить защиту'}
            </Button>
            <Button
              icon="bolt"
              disabled={safety}
              color="bad"
              onClick={() => act('nuke', {})}
            >
              Уничтожить ВСЕХ роботов
            </Button>
          </Section>
        )}
        <Cyborgs cyborgs={cyborgs} />
      </Window.Content>
    </Window>
  );
};

type CyborgsProps = {
  cyborgs: Cyborg[];
};

const Cyborgs = (props: CyborgsProps) => {
  const { cyborgs } = props;
  const { act, data } = useBackend<RoboticsControlConsoleData>();
  if (!cyborgs.length) {
    return <NoticeBox>Доступные роботы не обнаружены.</NoticeBox>;
  }
  return cyborgs.map((cyborg) => {
    return (
      <Section
        key={cyborg.uid}
        title={cyborg.name}
        buttons={
          <>
            {!!cyborg.hackable && !cyborg.emagged && (
              <Button
                icon="terminal"
                color="bad"
                onClick={() =>
                  act('hackbot', {
                    uid: cyborg.uid,
                  })
                }
              >
                Взломать
              </Button>
            )}
            <Button.Confirm
              icon={cyborg.locked_down ? 'unlock' : 'lock'}
              color={cyborg.locked_down ? 'good' : 'default'}
              disabled={!data.auth}
              onClick={() =>
                act('stopbot', {
                  uid: cyborg.uid,
                })
              }
            >
              {cyborg.locked_down ? 'Разблокировать' : 'Заблокировать'}
            </Button.Confirm>
            <Button.Confirm
              icon="bolt"
              disabled={!data.auth}
              color="bad"
              onClick={() =>
                act('killbot', {
                  uid: cyborg.uid,
                })
              }
            >
              Самоуничтожение
            </Button.Confirm>
          </>
        }
      >
        <LabeledList>
          <LabeledList.Item label="Состояние">
            <Box
              color={
                cyborg.status ? 'bad' : cyborg.locked_down ? 'average' : 'good'
              }
            >
              {cyborg.status
                ? 'Не отвечает'
                : cyborg.locked_down
                  ? 'Заблокирован'
                  : 'В норме'}
            </Box>
          </LabeledList.Item>
          <LabeledList.Item label="Местоположение">
            <Box>{cyborg.locstring}</Box>
          </LabeledList.Item>
          <LabeledList.Item label="Целостность">
            <ProgressBar
              color={cyborg.health > 50 ? 'good' : 'bad'}
              value={cyborg.health / 100}
            />
          </LabeledList.Item>
          {(typeof cyborg.charge === 'number' && (
            <>
              <LabeledList.Item label="Заряд батареи">
                <ProgressBar
                  color={cyborg.charge > 30 ? 'good' : 'bad'}
                  value={cyborg.charge / 100}
                />
              </LabeledList.Item>
              <LabeledList.Item label="Ёмкость батареи">
                <Box color={cyborg.cell_capacity < 30000 ? 'average' : 'good'}>
                  {cyborg.cell_capacity}
                </Box>
              </LabeledList.Item>
            </>
          )) || (
            <LabeledList.Item label="Батарея">
              <Box color="bad">Нет батареи</Box>
            </LabeledList.Item>
          )}
          {!!cyborg.is_hacked && (
            <LabeledList.Item label="Защита">
              <Box color="bad">ОТКЛЮЧЕНА</Box>
            </LabeledList.Item>
          )}
          <LabeledList.Item label="Модуль">
            {MODULE_LABELS.get(cyborg.module) ?? cyborg.module}
          </LabeledList.Item>
          <LabeledList.Item label="Управляющий ИИ">
            <Box color={cyborg.synchronization ? 'default' : 'average'}>
              {cyborg.synchronization || 'Нет'}
            </Box>
          </LabeledList.Item>
          {!!cyborg.is_shell && (
            <LabeledList.Item label="Оператор">
              {cyborg.occupier}
            </LabeledList.Item>
          )}
        </LabeledList>
      </Section>
    );
  });
};
