import { Button, Section, Stack } from 'tgui-core/components';
import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';
import { pages } from './RequestConsole';

type RequestData = {
  screen: keyof typeof pages;
  has_profile?: boolean;
  selected_console?: string;
  consoles_data?: {
    id: string;
    name: string;
    priority: number;
    muted: boolean;
  }[];
};

export const NtosRequestConsole = () => {
  const { act, data } = useBackend<RequestData>();
  const { screen, selected_console, consoles_data = [] } = data;

  const goBack = () =>
    screen === 0 ? act('back') : act('setScreen', { setScreen: 0 });

  return (
    <NtosWindow
      onBack={selected_console ? goBack : undefined}
      width={580}
      height={850}
    >
      <NtosWindow.Content scrollable>
        {selected_console ? (
          <Section
            title={selected_console}
            buttons={
              <Button icon="arrow-left" onClick={goBack}>
                {screen === 0 ? 'К списку консолей' : 'Назад'}
              </Button>
            }
          >
            {(pages[screen] || pages.default)()}
          </Section>
        ) : (
          <Section title="Консоли отделов">
            {!consoles_data.length &&
              (data.has_profile
                ? 'Нет доступных консолей.'
                : 'Вставьте ID-карту сотрудника с профильной консолью запросов.')}
            {consoles_data.map(({ id, name, priority, muted }) => (
              <Stack key={id} mb={0.5}>
                <Stack.Item grow>
                  <Button
                    fluid
                    color={
                      priority === 2
                        ? 'red'
                        : priority === 1
                          ? 'green'
                          : 'default'
                    }
                    onClick={() => act('select', { id })}
                  >
                    {name}
                  </Button>
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon={muted ? 'volume-mute' : 'volume-up'}
                    tooltip={
                      muted ? 'Включить уведомления' : 'Отключить уведомления'
                    }
                    onClick={() => act('mute', { id })}
                  />
                </Stack.Item>
              </Stack>
            ))}
          </Section>
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
