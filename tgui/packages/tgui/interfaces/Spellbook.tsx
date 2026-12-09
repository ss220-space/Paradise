import { useState } from 'react';
import { Box, Button, Section, Stack, Tabs } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type Spell = {
  index: number;
  name: string;
  desc: string;
  cost: number;
  category: string;
  refundable: number;
  buy_word: string;
  can_buy: boolean;
  can_refund: boolean;
  cooldown: number | null;
  clothes_req: boolean | null;
};

type SpellbookData = {
  points: number;
  entries: Spell[];
};

export const Spellbook = (_props: unknown) => {
  const { act, data } = useBackend<SpellbookData>();
  const { points, entries = [] } = data;
  const [mainTab, setMainTab] = useState('Заклинания');
  const [subTab, setSubTab] = useState('Атакующие');
  const visibleSpells = entries.filter((s) => s.category === subTab);

  return (
    <Window title="Книга заклинаний" width={800} height={600} theme="wizard">
      <Window.Content scrollable>
        <Stack fill vertical>
          <Stack.Item>
            <Tabs>
              <Tabs.Tab
                selected={mainTab === 'Заклинания'}
                onClick={() => {
                  setMainTab('Заклинания');
                  setSubTab('Атакующие');
                }}
              >
                Заклинания
              </Tabs.Tab>
              <Tabs.Tab
                selected={mainTab === 'Магические предметы'}
                onClick={() => {
                  setMainTab('Магические предметы');
                  setSubTab('Артефакты');
                }}
              >
                Магические предметы
              </Tabs.Tab>
              <Tabs.Tab
                selected={mainTab === 'Комплекты'}
                onClick={() => {
                  setMainTab('Комплекты');
                  setSubTab('Стандартные');
                }}
              >
                Комплекты
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>

          <Stack.Item grow>
            <Stack fill>
              <Stack.Item width="30%">
                <Section fill title={`Очки: ${points}`}>
                  <Tabs vertical>
                    {mainTab === 'Заклинания' && (
                      <>
                        <Tabs.Tab
                          selected={subTab === 'Атакующие'}
                          onClick={() => setSubTab('Атакующие')}
                        >
                          Атакующие
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Защитные'}
                          onClick={() => setSubTab('Защитные')}
                        >
                          Защитные
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Перемещение'}
                          onClick={() => setSubTab('Перемещение')}
                        >
                          Перемещение
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Вспомогательные'}
                          onClick={() => setSubTab('Вспомогательные')}
                        >
                          Вспомогательные
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Ритуалы'}
                          onClick={() => setSubTab('Ритуалы')}
                        >
                          Ритуалы
                        </Tabs.Tab>
                      </>
                    )}
                    {mainTab === 'Магические предметы' && (
                      <>
                        <Tabs.Tab
                          selected={subTab === 'Артефакты'}
                          onClick={() => setSubTab('Артефакты')}
                        >
                          Артефакты
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Книги заклинаний'}
                          onClick={() => setSubTab('Книги заклинаний')}
                        >
                          Книги заклинаний
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Оружие и броня'}
                          onClick={() => setSubTab('Оружие и броня')}
                        >
                          Оружие и броня
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Посохи'}
                          onClick={() => setSubTab('Посохи')}
                        >
                          Посохи
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Призыв'}
                          onClick={() => setSubTab('Призыв')}
                        >
                          Призыв
                        </Tabs.Tab>
                      </>
                    )}
                    {mainTab === 'Комплекты' && (
                      <>
                        <Tabs.Tab
                          selected={subTab === 'Стандартные'}
                          onClick={() => setSubTab('Стандартные')}
                        >
                          Стандартные
                        </Tabs.Tab>
                        <Tabs.Tab
                          selected={subTab === 'Уникальные'}
                          onClick={() => setSubTab('Уникальные')}
                        >
                          Уникальные
                        </Tabs.Tab>
                      </>
                    )}
                  </Tabs>
                </Section>
              </Stack.Item>

              <Stack.Item grow>
                <Section fill scrollable>
                  <Stack vertical>
                    {visibleSpells.map((spell) => (
                      <Stack.Item key={spell.index} mb={1}>
                        <Section
                          title={spell.name}
                          buttons={
                            <>
                              {!!spell.can_refund && (
                                <Button
                                  color="bad"
                                  icon="undo"
                                  onClick={() =>
                                    act('refund', { index: spell.index })
                                  }
                                >
                                  Вернуть
                                </Button>
                              )}

                              <Button
                                disabled={!spell.can_buy}
                                icon="magic"
                                onClick={() =>
                                  act('buy', { index: spell.index })
                                }
                              >
                                {`${spell.buy_word} (${spell.cost < 0 ? `+${Math.abs(spell.cost)}` : spell.cost})`}
                              </Button>
                            </>
                          }
                        >
                          <Stack vertical mt={1}>
                            {spell.cooldown !== null && (
                              <Stack.Item>
                                <Box bold color="label">
                                  Перезарядка: {spell.cooldown} сек
                                </Box>
                              </Stack.Item>
                            )}
                            {spell.clothes_req !== null && (
                              <Stack.Item>
                                <Box
                                  bold
                                  color={spell.clothes_req ? 'bad' : 'good'}
                                >
                                  {spell.clothes_req
                                    ? 'Нужна мантия мага'
                                    : 'Можно колдовать без мантии'}
                                </Box>
                              </Stack.Item>
                            )}
                            <Stack.Item>
                              {spell.desc ? (
                                <Box italic>{spell.desc}</Box>
                              ) : (
                                <Box color="label" italic>
                                  Нет описания.
                                </Box>
                              )}
                            </Stack.Item>
                          </Stack>
                        </Section>
                      </Stack.Item>
                    ))}
                  </Stack>
                </Section>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
