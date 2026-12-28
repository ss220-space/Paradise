import {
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
import type { AiData } from './AICard';

type AIFixerData = { occupant: string; stat: number; active: boolean } & AiData;

export const AIFixer = (props: unknown) => {
  const { act, data } = useBackend<AIFixerData>();
  if (data.occupant === null) {
    return (
      <Window width={550} height={500}>
        <Window.Content>
          <Section fill title="Хранящийся ИИ">
            <Stack fill>
              <Stack.Item
                bold
                grow
                textAlign="center"
                align="center"
                color="average"
              >
                <Icon.Stack>
                  <Icon name="robot" size={5} color="silver" />
                  <Icon name="slash" size={5} color="red" />
                </Icon.Stack>
                <br />
                <h3>ИИ не обнаружен.</h3>
              </Stack.Item>
            </Stack>
          </Section>
        </Window.Content>
      </Window>
    );
  } else {
    let workingAI = true; // If the AI is dead (stat = 2) or isn't existent
    if (data.stat === 2 || data.stat === null) {
      workingAI = false;
    }

    let integrityColor: string | null = null; // Handles changing color of the integrity bar
    if (data.integrity >= 75) {
      integrityColor = 'green';
    } else if (data.integrity >= 25) {
      integrityColor = 'yellow';
    } else {
      integrityColor = 'red';
    }

    let repairable = true; // Is the AI repairable? (Stat 2 = dead)
    if (data.integrity >= 100 && data.stat !== 2) {
      repairable = false;
    }

    return (
      <Window>
        <Window.Content scrollable>
          <Stack fill vertical>
            <Stack.Item>
              <Section title={data.occupant}>
                <LabeledList>
                  <LabeledList.Item label="Целостность">
                    <ProgressBar
                      color={integrityColor}
                      value={data.integrity / 100}
                    />
                  </LabeledList.Item>
                  <LabeledList.Item
                    label="Состояние"
                    color={workingAI ? 'green' : 'red'}
                  >
                    {workingAI ? 'Работает' : 'Не работает'}
                  </LabeledList.Item>
                </LabeledList>
              </Section>
            </Stack.Item>
            <Stack.Item grow>
              <Section fill scrollable title="Законы">
                {(!!data.has_laws && (
                  <Box>
                    {data.laws.map((value, key) => (
                      <Box key={key} inline>
                        {value}
                      </Box>
                    ))}
                  </Box>
                )) || ( // Else, no laws.
                  <Box color="red">
                    <h3>Законы не обнаружены.</h3>
                  </Box>
                )}
              </Section>
            </Stack.Item>
            <Stack.Item>
              <Section title="Действия">
                <LabeledList>
                  <LabeledList.Item label="Беспроводная связь">
                    <Button
                      icon={data.wireless ? 'times' : 'check'}
                      color={data.wireless ? 'red' : 'green'}
                      onClick={() => act('wireless')}
                    >
                      {data.wireless ? 'Отключено' : 'Включено'}
                    </Button>
                  </LabeledList.Item>
                  <LabeledList.Item label="Подпространственный приёмопередатчик">
                    <Button
                      icon={data.radio ? 'times' : 'check'}
                      color={data.radio ? 'red' : 'green'}
                      onClick={() => act('radio')}
                    >
                      {data.radio ? 'Отключено' : 'Включено'}
                    </Button>
                  </LabeledList.Item>
                  <LabeledList.Item label="Восстановление">
                    <Button
                      icon="wrench"
                      disabled={!repairable || data.active}
                      onClick={() => act('fix')}
                    >
                      {!repairable || data.active
                        ? 'Восстановлен'
                        : 'Восстановить'}
                    </Button>
                  </LabeledList.Item>
                </LabeledList>
                <Box color="green" lineHeight={2}>
                  {data.active ? 'Выполняется восстановление.' : ''}
                </Box>
              </Section>
            </Stack.Item>
          </Stack>
        </Window.Content>
      </Window>
    );
  }
};
