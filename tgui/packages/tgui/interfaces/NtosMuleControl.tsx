import { Box, Button, LabeledList, Section } from 'tgui-core/components';
import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';

type MuleData = {
  bots?: { uid: string; name: string }[];
  selected?: string;
  status?: {
    mode: number;
    location?: string;
    power: number;
    home?: string;
    dest?: string;
    load?: string;
    pick: number;
    retn: number;
  };
};

const modes: Record<number, string> = {
  0: 'Готов к работе',
  1: 'Погрузка или разгрузка',
  2: 'В пути к месту доставки',
  3: 'Возвращается на базу',
  4: 'Ожидает освобождения пути',
  5: 'Прокладывает маршрут',
  6: 'Прокладывает маршрут',
  7: 'Пункт назначения не найден',
  12: 'В пути к месту доставки',
};

export const NtosMuleControl = () => {
  const { act, data } = useBackend<MuleData>();
  const { bots = [], selected: uid, status } = data;
  const active = bots.find((bot) => bot.uid === uid);

  return (
    <NtosWindow
      onBack={active ? () => act('back', { uid }) : undefined}
      width={520}
      height={640}
    >
      <NtosWindow.Content scrollable>
        {!active ? (
          <Section title="Боты снабжения">
            {!bots.length && <Box mb={1}>Боты не найдены</Box>}
            {bots.map((bot) => (
              <Button
                key={bot.uid}
                fluid
                icon="truck"
                onClick={() => act('select', { uid: bot.uid })}
              >
                {bot.name}
              </Button>
            ))}
            <Button fluid icon="rss" onClick={() => act('scan')}>
              Повторить поиск
            </Button>
          </Section>
        ) : (
          <Section title={active.name}>
            {!status && <Box color="average">Ожидание ответа…</Box>}
            <LabeledList>
              <LabeledList.Item label="Местоположение">
                {status?.location || '—'}
              </LabeledList.Item>
              <LabeledList.Item label="Состояние">
                {status ? (modes[status.mode] ?? status.mode) : '—'}
              </LabeledList.Item>
              <LabeledList.Item label="Заряд">
                {status ? `${status.power}%` : '—'}
              </LabeledList.Item>
              <LabeledList.Item label="База">
                {status?.home || '—'}
              </LabeledList.Item>
              <LabeledList.Item label="Пункт назначения">
                <Button
                  icon="map-marker-alt"
                  onClick={() => act('target', { uid })}
                >
                  {status?.dest || 'Выбрать'}
                </Button>
              </LabeledList.Item>
              <LabeledList.Item label="Груз">
                <Button
                  disabled={!status?.load}
                  onClick={() => act('unload', { uid })}
                >
                  {status?.load ? `Выгрузить — ${status.load}` : 'Нет груза'}
                </Button>
              </LabeledList.Item>
              <LabeledList.Item label="Автопогрузка">
                <Button
                  disabled={!status}
                  selected={!!status?.pick}
                  onClick={() =>
                    act('autopick', { uid, value: status?.pick ? '0' : '1' })
                  }
                >
                  {status?.pick ? 'Да' : 'Нет'}
                </Button>
              </LabeledList.Item>
              <LabeledList.Item label="Автовозврат">
                <Button
                  disabled={!status}
                  selected={!!status?.retn}
                  onClick={() =>
                    act('autoret', { uid, value: status?.retn ? '0' : '1' })
                  }
                >
                  {status?.retn ? 'Да' : 'Нет'}
                </Button>
              </LabeledList.Item>
              <LabeledList.Item label="Управление">
                <Button icon="stop" onClick={() => act('stop', { uid })}>
                  Стоп
                </Button>
                <Button icon="play" onClick={() => act('start', { uid })}>
                  В путь
                </Button>
                <Button icon="home" onClick={() => act('home', { uid })}>
                  На базу
                </Button>
              </LabeledList.Item>
            </LabeledList>
          </Section>
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
