import {
  Box,
  Button,
  Icon,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

const programGroups = [
  {
    title: 'Площадки и досуг',
    programs: [
      { id: 'emptycourt', name: 'Пустая площадка', icon: 'square' },
      { id: 'picnicarea', name: 'Зона пикника', icon: 'utensils' },
      { id: 'theatre', name: 'Театр', icon: 'theater-masks' },
      { id: 'meetinghall', name: 'Зал совещаний', icon: 'users' },
    ],
  },
  {
    title: 'Спорт и тренировки',
    programs: [
      { id: 'boxingcourt', name: 'Боксёрский ринг', icon: 'fist-raised' },
      { id: 'basketball', name: 'Баскетбол', icon: 'basketball-ball' },
      { id: 'thunderdomecourt', name: 'Боевая арена', icon: 'shield-alt' },
      { id: 'knightarena', name: 'Рыцарская арена', icon: 'chess-knight' },
    ],
  },
  {
    title: 'Окружение',
    programs: [
      { id: 'beach', name: 'Пляж', icon: 'umbrella-beach' },
      { id: 'desert', name: 'Пустыня', icon: 'sun' },
      { id: 'space', name: 'Космос', icon: 'meteor' },
      { id: 'snowfield', name: 'Снежное поле', icon: 'snowflake' },
    ],
  },
];

const programNames = Object.fromEntries(
  programGroups.flatMap(({ programs }) =>
    programs.map(({ id, name }) => [id, name]),
  ),
);
programNames.wildlifecarp = 'Дикая природа';
programNames.turnoff = 'Без декораций';

type HolodeckData = {
  available_programs: string[];
  current_program: string | null;
  linked: boolean;
  active: boolean;
  damaged: boolean;
  recalibrating: boolean;
  emagged: boolean;
  can_override: boolean;
};

export const HolodeckControl = () => {
  const { act, data } = useBackend<HolodeckData>();
  const {
    active,
    available_programs = [],
    can_override,
    current_program,
    damaged,
    emagged,
    linked,
    recalibrating,
  } = data;

  return (
    <Window width={520} height={emagged ? 590 : 490}>
      <Window.Content scrollable>
        <Stack vertical fill>
          <Stack.Item>
            <Section
              title="Состояние симулятора"
              buttons={
                <Box color={emagged ? 'bad' : 'good'} bold>
                  <Icon name={emagged ? 'lock-open' : 'shield-alt'} mr={1} />
                  {emagged ? 'Защита отключена' : 'Защита активна'}
                </Box>
              }
            >
              <Stack align="center">
                <Stack.Item grow>
                  <Box color="label" fontSize="0.9em">
                    Текущая программа
                  </Box>
                  <Box bold fontSize="1.25em">
                    {active
                      ? programNames[current_program || ''] || 'Симуляция'
                      : 'Не запущена'}
                  </Box>
                </Stack.Item>
                <Stack.Item textAlign="right">
                  <Box color="label" fontSize="0.9em">
                    Проекторы
                  </Box>
                  <Box
                    color={!linked ? 'bad' : recalibrating ? 'average' : 'good'}
                    bold
                  >
                    <Icon
                      name={
                        !linked
                          ? 'unlink'
                          : recalibrating
                            ? 'sync-alt'
                            : 'check-circle'
                      }
                      mr={1}
                    />
                    {!linked
                      ? 'Нет связи'
                      : recalibrating
                        ? 'Калибровка'
                        : 'Готовы'}
                  </Box>
                </Stack.Item>
              </Stack>
              {!!damaged && (
                <Box color="bad" mt={1}>
                  <Icon name="exclamation-triangle" mr={1} />
                  Зафиксирована перегрузка голопалубы.
                </Box>
              )}
              {!!can_override && (
                <Button
                  fluid
                  mt={1}
                  color={emagged ? 'good' : 'bad'}
                  icon={emagged ? 'shield-alt' : 'lock-open'}
                  onClick={() => act('AIoverride')}
                >
                  {emagged
                    ? 'Восстановить протоколы безопасности'
                    : 'Отключить протоколы безопасности'}
                </Button>
              )}
            </Section>
          </Stack.Item>
          {!!emagged && (
            <Stack.Item>
              <Section title="Внештатная симуляция">
                <Button
                  fluid
                  icon={
                    current_program === 'wildlifecarp'
                      ? 'check'
                      : 'exclamation-triangle'
                  }
                  color="bad"
                  disabled={
                    !linked || !available_programs.includes('wildlifecarp')
                  }
                  onClick={() => act('wildlifecarp')}
                >
                  Запустить симуляцию дикой природы
                </Button>
                <Box color="bad" mt={0.5}>
                  Перед запуском убедитесь, что на голопалубе никого нет.
                </Box>
              </Section>
            </Stack.Item>
          )}
          <Stack.Item grow>
            <Section fill title="Выбор программы">
              <Stack vertical>
                {programGroups.map(({ title, programs }) => (
                  <Stack.Item key={title}>
                    <Box color="label" bold mb={0.5}>
                      {title}
                    </Box>
                    <Box
                      style={{
                        display: 'grid',
                        gridTemplateColumns: 'repeat(2, minmax(0, 1fr))',
                        gap: '0.35em',
                      }}
                    >
                      {programs.map(({ id, name, icon }) => (
                        <Button
                          key={id}
                          fluid
                          m={0}
                          py={0.5}
                          textAlign="left"
                          icon={current_program === id ? 'check' : icon}
                          selected={current_program === id}
                          disabled={!linked || !available_programs.includes(id)}
                          tooltip={
                            !available_programs.includes(id)
                              ? 'Программа недоступна на этой карте'
                              : undefined
                          }
                          onClick={() => act(id)}
                        >
                          {name}
                        </Button>
                      ))}
                    </Box>
                  </Stack.Item>
                ))}
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <NoticeBox info m={0}>
              Во время боевой симуляции используйте только голографическое
              оружие.
            </NoticeBox>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
