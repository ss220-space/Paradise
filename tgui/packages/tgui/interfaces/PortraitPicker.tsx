import { useState } from 'react';
import { Button, Flex, Input, NoticeBox, Section } from 'tgui-core/components';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type PortraitPickerData = {
  paintings: Painting[];
  search_string: string;
  search_mode: string;
};

export const PortraitPicker = (_props) => {
  const { act, data } = useBackend<PortraitPickerData>();
  const [listIndex, setListIndex] = useState(0);
  const { paintings, search_string, search_mode } = data;
  const got_paintings = !!paintings.length;
  const current_portrait_title = got_paintings && paintings[listIndex].title;
  const current_portrait_author =
    got_paintings && `Автор: ${paintings[listIndex].creator}`;
  const current_portrait_asset_name =
    (got_paintings && `paintings_${paintings[listIndex].md5}`) || '';

  return (
    <Window theme="ntos" title="Выбор портрета" width={400} height={406}>
      <Window.Content>
        <Flex height="100%" direction="column">
          <Flex.Item mb={1}>
            <Section title="Поиск">
              <Input
                fluid
                placeholder="Поиск картин..."
                value={search_string}
                onBlur={(value) => {
                  act('search', {
                    to_search: value,
                  });
                  setListIndex(0);
                }}
              />
              <Button
                onClick={() => {
                  act('change_search_mode');
                  if (search_string) {
                    setListIndex(0);
                  }
                }}
              >
                {search_mode}
              </Button>
            </Section>
          </Flex.Item>
          <Flex.Item mb={1} grow={2}>
            <Section fill>
              <Flex
                height="100%"
                align="center"
                justify="center"
                direction="column"
              >
                {got_paintings ? (
                  <>
                    <Flex.Item>
                      <img
                        src={resolveAsset(current_portrait_asset_name)}
                        height="128px"
                        width="128px"
                        style={{
                          verticalAlign: 'middle',
                        }}
                      />
                    </Flex.Item>
                    <Flex.Item className="Section__titleText">
                      {current_portrait_title}
                    </Flex.Item>
                    <Flex.Item>{current_portrait_author}</Flex.Item>
                  </>
                ) : (
                  <Flex.Item className="Section__titleText">
                    Картины не найдены.
                  </Flex.Item>
                )}
              </Flex>
            </Section>
          </Flex.Item>
          <Flex.Item>
            <Flex>
              <Flex.Item grow={3}>
                <Section height="100%">
                  <Flex justify="space-between">
                    <Flex.Item grow={1}>
                      <Button
                        icon="angle-double-left"
                        disabled={listIndex === 0}
                        onClick={() => setListIndex(0)}
                      />
                    </Flex.Item>
                    <Flex.Item grow={3}>
                      <Button
                        disabled={listIndex === 0}
                        icon="chevron-left"
                        onClick={() => setListIndex(listIndex - 1)}
                      />
                    </Flex.Item>
                    <Flex.Item grow={3}>
                      <Button
                        icon="check"
                        disabled={!got_paintings}
                        onClick={() =>
                          act('select', {
                            selected: paintings[listIndex].ref,
                          })
                        }
                      >
                        Выбрать портрет
                      </Button>
                    </Flex.Item>
                    <Flex.Item grow={1}>
                      <Button
                        icon="chevron-right"
                        disabled={listIndex >= paintings.length - 1}
                        onClick={() => setListIndex(listIndex + 1)}
                      />
                    </Flex.Item>
                    <Flex.Item>
                      <Button
                        icon="angle-double-right"
                        disabled={listIndex >= paintings.length - 1}
                        onClick={() => setListIndex(paintings.length - 1)}
                      />
                    </Flex.Item>
                  </Flex>
                </Section>
              </Flex.Item>
            </Flex>
            <Flex.Item mt={1}>
              <NoticeBox info>
                Отображаются только картины на холстах 23x23 или 24x24.
                Перед выбором прочтите предупреждение ниже.
              </NoticeBox>
            </Flex.Item>
            <Flex.Item>
              <NoticeBox danger>
                ВНИМАНИЕ: ЦК ценит искусство, но выбор эротических картин
                повлечёт серьёзные последствия. ЦК оставляет за собой право
                потребовать смены портрета по любой причине.
              </NoticeBox>
            </Flex.Item>
          </Flex.Item>
        </Flex>
      </Window.Content>
    </Window>
  );
};
