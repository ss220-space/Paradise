import { Box, Button, LabeledList, Section } from 'tgui-core/components';
import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';

type Bot = {
  uid: string;
  name: string;
};

type SecbotData = {
  bots: Bot[];
  active?: Bot;
  location?: string;
  mode?: number;
};

const modes: Record<number, string> = {
  0: 'Готов к работе',
  1: 'Преследует цель',
  2: 'Задерживает цель',
  3: 'Задерживает цель',
  4: 'Начинает патрулирование',
  5: 'Патрулирует',
  6: 'Следует на вызов',
};

export const NtosSecbotControl = () => {
  const { act, data } = useBackend<SecbotData>();
  const { active, bots, location, mode } = data;

  return (
    <NtosWindow
      onBack={active ? () => act('Back', { uid: active.uid }) : undefined}
      width={580}
      height={850}
    >
      <NtosWindow.Content scrollable>
        {active ? (
          <Section
            title={active.name}
            buttons={
              <Button
                icon="reply"
                onClick={() => act('Back', { uid: active.uid })}
              >
                К списку
              </Button>
            }
          >
            <LabeledList>
              <LabeledList.Item label="Местоположение">
                {location || 'Неизвестно'}
              </LabeledList.Item>
              <LabeledList.Item label="Состояние">
                {mode == null
                  ? 'Ожидание ответа…'
                  : (modes[mode] ?? 'Неизвестно')}
              </LabeledList.Item>
            </LabeledList>
            <Box mt={2}>
              <Button
                icon="play"
                onClick={() => act('Go', { uid: active.uid })}
              >
                Патрулировать
              </Button>
              <Button
                icon="stop"
                onClick={() => act('Stop', { uid: active.uid })}
              >
                Остановить
              </Button>
              <Button
                icon="arrow-down"
                onClick={() => act('Summon', { uid: active.uid })}
              >
                Вызвать
              </Button>
            </Box>
          </Section>
        ) : (
          <Section
            title="Боты СБ"
            buttons={
              <Button icon="rss" onClick={() => act('Rescan')}>
                Повторить поиск
              </Button>
            }
          >
            {!bots.length && <Box color="label">Боты не найдены</Box>}
            {bots.map(({ uid, name }) => (
              <Button
                fluid
                key={uid}
                icon="robot"
                onClick={() => act('AccessBot', { uid })}
              >
                {name}
              </Button>
            ))}
          </Section>
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
