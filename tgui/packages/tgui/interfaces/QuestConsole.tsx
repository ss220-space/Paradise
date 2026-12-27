import { declension_ru } from 'common/l10n';
import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Image,
  LabeledList,
  Section,
  Stack,
  Table,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';
import { useBackend } from '../backend';
import { Window } from '../layouts';

const getRewardColor = (reward: number, isCorp: boolean) => {
  if (isCorp) {
    reward /= 10;
  }

  if (reward > 1100) {
    return 'purple';
  }
  if (reward > 500) {
    return 'orange';
  }
  if (reward > 250) {
    return 'yellow';
  }
  return 'green';
};

const mapTwoByTwo = <T1, T2>(a: T1[], c: (b: T1, c: T1, i: number) => T2) => {
  const result: T2[] = [];
  for (let i = 0; i < a.length; i += 2) {
    result.push(c(a[i], a[i + 1], i));
  }
  return result;
};

type QuestConsoleData = {
  points: number;
  timeleft: string;
  moving: boolean;
  at_station: boolean;
  techs: Tech[];
  cargo_money: number;
  purchased_techs: Tech[];
  quests: Quest[];
};

type Tech = {
  tech_name: string;
  tech_id: string;
  tech_level: number;
  cost: number;
};

type Quest = {
  customer: string;
  ref: string;
  reward: number;
  target_departament: string;
  fast_bonus: boolean;
  active: boolean;
  timer: string;
  quests_items: Task[];
};

export const QuestConsole = (_properties) => {
  const [tabName, setTab] = useState('centcomm');
  return (
    <Window width={1000} height={820} theme="cargo">
      <Window.Content scrollable>
        <Stack fill vertical>
          <Tabs fluid>
            <Tabs.Tab
              key="NT Requests"
              icon="mail-bulk"
              selected={tabName === 'centcomm'}
              onClick={() => setTab('centcomm')}
            >
              Структуры НТ
            </Tabs.Tab>
            <Tabs.Tab
              key="Commercial"
              icon="dollar-sign"
              selected={tabName === 'corporation'}
              onClick={() => setTab('corporation')}
            >
              Частные заказчики
            </Tabs.Tab>
            <Tabs.Tab
              key="Plasma Supply"
              icon="fire"
              selected={tabName === 'plasma'}
              onClick={() => setTab('plasma')}
            >
              Поставка плазмы
            </Tabs.Tab>
            <Tabs.Tab
              key="Management"
              icon="info"
              selected={tabName === 'management'}
              onClick={() => setTab('management')}
            >
              Управление
            </Tabs.Tab>
          </Tabs>
          {tabName === 'management' ? (
            <StatusPane />
          ) : (
            <QuestPane source_customer={tabName} />
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};

const StatusPane = (_properties) => {
  const { act, data } = useBackend<QuestConsoleData>();
  const {
    points,
    timeleft,
    moving,
    at_station,
    techs,
    cargo_money,
    purchased_techs,
  } = data;

  // Shuttle status text
  let statusText: string;
  if (moving) {
    statusText = `В пути (до прибытия: ${timeleft})`;
  } else if (at_station) {
    statusText = 'На станции';
  } else {
    statusText = 'В доке ЦК';
  }

  return (
    <Box>
      <Section title="Статус">
        <LabeledList>
          <LabeledList.Item label="Очки снабжения">{points}</LabeledList.Item>
          <LabeledList.Item label="Статус шаттла">
            {statusText}
          </LabeledList.Item>
          <LabeledList.Item label="Бюджет снабжения">
            {cargo_money} кредит{declension_ru(cargo_money, '', 'а', 'ов')}
          </LabeledList.Item>
        </LabeledList>
      </Section>
      <Section title="Отправленные технологии">
        {techs.map((tech, index) => (
          <Box key={index}>
            {' '}
            {tech.tech_name}: {tech.tech_level || '0'}
          </Box>
        ))}
        {!techs.length ? <Box>Технологии ещё не были отправлены</Box> : <Box />}
      </Section>
      <Section title="Купить технологии высокого уровня">
        {purchased_techs ? (
          <LabeledList>
            {purchased_techs.map((tech, index) => (
              <Stack mb={0.5} key={tech.tech_id}>
                <Stack.Item width={'25%'}>{tech.tech_name}:</Stack.Item>
                <Stack.Item width={'10%'} ml={3}>
                  {tech.cost}
                </Stack.Item>
                <Stack.Item ml={3}>
                  <Button
                    onClick={() =>
                      act('buy_tech', {
                        cost: tech.cost,
                        tech_name: tech.tech_name,
                      })
                    }
                  >
                    Купить
                  </Button>
                </Stack.Item>
              </Stack>
            ))}
          </LabeledList>
        ) : (
          <Box>
            Сначала отправьте девять технологий седьмого уровня или выше.
          </Box>
        )}
      </Section>
    </Box>
  );
};

type QuestPaneProps = {
  source_customer: string;
};

const QuestPane = (properties: QuestPaneProps) => {
  const { data } = useBackend<QuestConsoleData>();
  const { source_customer } = properties;
  const { quests } = data;
  return (
    <Table>
      {mapTwoByTwo(
        quests.filter((quest) => quest.customer === source_customer),
        (quest1, quest2, index) => (
          <Table.Row key={index}>
            <Table.Cell px={2} py={1.25} width="50%" height="1px">
              <QuestItem quest={quest1} />
            </Table.Cell>
            <Table.Cell px={2} py={1.25} width="50%" height="1px">
              {quest2 ? <QuestItem quest={quest2} /> : <Box />}
            </Table.Cell>
          </Table.Row>
        ),
      )}
    </Table>
  );
};

type QuestFastTimeBonusProps = {
  color: string;
};

const QuestFastTimeBonus = (properties: QuestFastTimeBonusProps) => (
  <Box position="absolute" right={0.7} top={0.6}>
    <Tooltip content="Действует бонус за быструю доставку" position="left">
      <Icon name="fire" size={1.3} color={properties.color || 'average'} />
    </Tooltip>
  </Box>
);

type QuestItemProps = {
  quest: Quest;
};

const QuestItem = (properties: QuestItemProps) => {
  const [cardWithShownMenu, setCardWithShownMenu] = useState('');
  const { act } = useBackend();
  const { quest } = properties;
  const isCorp = quest.customer === 'corporation';
  const rewardColor = getRewardColor(quest.reward, isCorp);
  return (
    <Section
      title={`Запрос от "${quest.target_departament}"`}
      className={`QuestConsoleSection QuestConsoleSection--${rewardColor} ${cardWithShownMenu === quest.ref && 'QuestConsoleSection--dimmed'} ${quest.active && 'QuestConsoleSection--active'}`}
      height="100%"
      stretchContents
      position="relative"
      overflow="clip"
      onClick={() =>
        setCardWithShownMenu(cardWithShownMenu !== quest.ref ? quest.ref : '')
      }
    >
      {!quest.fast_bonus || <QuestFastTimeBonus color={rewardColor} />}
      <Stack
        className="QuestConsoleSection__content"
        direction="column"
        height="calc(100% - 33px)"
      >
        <Stack.Item>
          <Table>
            {mapTwoByTwo(quest.quests_items, (task1, task2, index) => (
              <Table.Row key={index}>
                <Table.Cell width="50%">
                  <QuestItemTask task={task1} />
                </Table.Cell>
                <Table.Cell width="50%">
                  {task2 ? <QuestItemTask task={task2} /> : <Box />}
                </Table.Cell>
              </Table.Row>
            ))}
          </Table>
        </Stack.Item>
        <Stack.Item grow={1} basis={1} />
        <Stack.Item>
          <Table>
            <Table.Row>
              <Table.Cell>
                <Box fontSize={1.15}>
                  <b>Награда:</b> +{quest.reward}{' '}
                  {isCorp
                    ? `кредит${declension_ru(quest.reward, '', 'а', 'ов')}`
                    : `очк${declension_ru(quest.reward, 'о', 'а', 'ов')} снабжения`}
                </Box>
              </Table.Cell>
              <Table.Cell>
                <Box>
                  <b>Осталось времени:</b> {quest.timer}
                </Box>
              </Table.Cell>
            </Table.Row>
          </Table>
        </Stack.Item>
      </Stack>
      {cardWithShownMenu !== quest.ref || (
        <>
          <Box
            fillPositionedParent
            backgroundColor="black"
            opacity="0.5"
            style={{ zIndex: '1' }}
          />
          {!quest.active ? (
            <Box
              position="absolute"
              top="50%"
              left="50%"
              textAlign="center"
              style={{ zIndex: '2', transform: 'translate(-50%, -50%)' }}
            >
              <Box bold fontSize={1.3} mb={2}>
                Выберите опцию:
              </Box>
              <Button
                icon="check"
                color="green"
                fontSize={1.2}
                py={1}
                px={2}
                onClick={() => act('activate', { uid: quest.ref })}
              >
                Принять
              </Button>
              <Button
                ml={2}
                icon="undo"
                color="blue"
                fontSize={1.2}
                py={1}
                px={2}
                onClick={() => act('denied', { uid: quest.ref })}
              >
                Заменить
              </Button>
            </Box>
          ) : (
            <Box
              position="absolute"
              top="50%"
              left="50%"
              textAlign="center"
              style={{ zIndex: '2', transform: 'translate(-50%, -50%)' }}
            >
              <Box bold fontSize={1.2}>
                Запрос уже в работе
              </Box>
              <Button
                icon="print"
                color="blue"
                fontSize={1.2}
                py={1}
                px={2}
                onClick={() => act('print_order', { uid: quest.ref })}
              >
                Печать
              </Button>
              <Button
                ml={2}
                icon="hourglass-half"
                color="orange"
                fontSize={1.2}
                py={1}
                px={2}
                onClick={() => act('add_time', { uid: quest.ref })}
              >
                Отложить
              </Button>
            </Box>
          )}
        </>
      )}
    </Section>
  );
};

type QuestItemTaskProps = {
  task: Task;
};

type Task = {
  image: string;
  quest_type_name: string;
  desc: string;
};

const QuestItemTask = (properties: QuestItemTaskProps) => {
  const { task } = properties;
  return (
    <Stack align="center" position="relative">
      <Stack.Item width={'42px'} mr={1}>
        <Box position="relative">
          <Tooltip
            position="right"
            content={`Тип груза: ${task.quest_type_name}`}
          >
            <Image
              className={classes(['cargo_quest42x42', task?.image])}
              style={{
                verticalAlign: 'middle',
                width: '42px',
                margin: '0px',
              }}
            />
          </Tooltip>
        </Box>
      </Stack.Item>
      <Stack.Item style={{ maxWidth: '180px', whiteSpace: 'pre' }}>
        {decodeHtmlEntities(task.desc)}
      </Stack.Item>
    </Stack>
  );
};
