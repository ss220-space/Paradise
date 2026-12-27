import { declension_ru } from 'common/l10n';
import { useState } from 'react';
import {
  Box,
  Button,
  Divider,
  Dropdown,
  Icon,
  Input,
  Section,
  Stack,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';
import { createSearch } from 'tgui-core/string';
import { useBackend } from '../backend';
import { Countdown } from '../components';
import { Window } from '../layouts';
import { LogisticsButton } from './common/LogisticsButton';

// __DEFINES/construction.dm, L73
const MINERAL_MATERIAL_AMOUNT = 2000;

type ExosuitFabricatorData = {
  building: boolean;
  materials: Record<string, number>;
  capacity: number;
  queueDeficit: Record<string, number>;
  queue: QueueItem[];
  processingQueue: boolean;
  buildStart: number;
  buildEnd: number;
  worldTime: number;
  curCategory: string;
  categories: string[];
  designs: DesignData[];
  syncing: boolean;
  logistics_enabled: boolean;
};

type DesignData = {
  name: string;
  search_name?: string;
  desc: string;
  id: string;
};

type QueueItem = {
  name: string;
  time: number;
  notEnough: boolean;
};

export const ExosuitFabricator = (_properties) => {
  const { data } = useBackend<ExosuitFabricatorData>();
  const { building } = data;
  return (
    <Window width={950} height={625}>
      <Window.Content className="Exofab">
        <Stack fill>
          <Stack.Item grow>
            <Stack fill vertical>
              <Stack.Item grow>
                <Designs />
              </Stack.Item>
              {building && (
                <Stack.Item>
                  <Building />
                </Stack.Item>
              )}
            </Stack>
          </Stack.Item>
          <Stack.Item width="30%">
            <Stack fill vertical>
              <Stack.Item grow>
                <Materials />
              </Stack.Item>
              <Stack.Item grow>
                <Queue />
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const Materials = (properties) => {
  const { act, data } = useBackend<ExosuitFabricatorData>();
  const { materials, capacity } = data;
  const totalMats = Object.values(materials).reduce<number>((a, b) => a + b, 0);
  return (
    <Section
      fill
      scrollable
      title="Материалы"
      className="Exofab__materials"
      buttons={
        <Box color="label" mt="0.25rem">
          {((totalMats / capacity) * 100).toPrecision(3)}/100%
        </Box>
      }
    >
      {[
        'metal',
        'glass',
        'silver',
        'gold',
        'uranium',
        'titanium',
        'plasma',
        'diamond',
        'bluespace',
        'bananium',
        'tranquillite',
        'plastic',
      ].map((name) => (
        <MaterialCount
          mt={-2}
          key={name}
          id={name}
          bold={name === 'metal' || name === 'glass'}
          onClick={() =>
            act('withdraw', {
              id: name,
            })
          }
        />
      ))}
    </Section>
  );
};

const Designs = (properties) => {
  const { act, data } = useBackend<ExosuitFabricatorData>();
  const { curCategory, categories, designs, syncing, logistics_enabled } = data;
  const [searchText, setSearchText] = useState('');
  const searcher = createSearch<DesignData>(searchText, (design) =>
    [design.name, design.search_name ?? '', design.id].join('|'),
  );
  const filteredDesigns = designs.filter(searcher);
  return (
    <Section
      fill
      scrollable
      className="Exofab__designs"
      title={
        <Stack fill fontSize={1} align="center">
          <Stack.Item>
            <Dropdown
              width={19}
              selected={curCategory}
              options={categories}
              onSelected={(cat) =>
                act('category', {
                  cat: cat,
                })
              }
            />
          </Stack.Item>
          <Stack.Item grow />
          <Stack.Item>
            <LogisticsButton enabled={!!logistics_enabled} />
          </Stack.Item>
          <Stack.Item>
            <Button
              icon="plus"
              tooltip={
                'Добавление всех шаблонов из категории в очередь печати.'
              }
              onClick={() => act('queueall')}
            >
              Добавить всё
            </Button>
          </Stack.Item>
          <Stack.Item>
            <Button
              disabled={syncing}
              iconSpin={syncing}
              icon="sync-alt"
              onClick={() => act('sync')}
            >
              {syncing ? 'Синхронизация...' : 'Синхронизация с сетью НИО'}
            </Button>
          </Stack.Item>
        </Stack>
      }
    >
      <Input
        placeholder="Поиск..."
        mb="0.5rem"
        width="100%"
        expensive
        onChange={setSearchText}
      />
      {filteredDesigns.map((design) => (
        <Design key={design.id} design={design} />
      ))}
      {filteredDesigns.length === 0 && (
        <Box color="label">Шаблоны печати не загружены.</Box>
      )}
    </Section>
  );
};

const Building = (properties) => {
  const { data } = useBackend<ExosuitFabricatorData>();
  const { building, buildStart, buildEnd, worldTime } = data;
  return (
    <Section className="Exofab__building" stretchContents>
      <Countdown
        progressBar
        timeStart={buildStart}
        timeEnd={buildEnd}
        format={(v, f) => f.substr(3)}
      >
        <Stack fill>
          <Stack.Item grow>
            <Icon spin name="cog" /> Building
          </Stack.Item>
          <Stack.Item>{building}</Stack.Item>
        </Stack>
      </Countdown>
    </Section>
  );
};

const Queue = (properties) => {
  const { act, data } = useBackend<ExosuitFabricatorData>();
  const { queue, processingQueue } = data;
  const queueDeficit = Object.entries(data.queueDeficit).filter(
    (a) => a[1] < 0,
  );
  const queueTime = queue.reduce((a, b) => a + b.time, 0);
  return (
    <Section
      fill
      scrollable
      className="Exofab__queue"
      title="Очередь"
      buttons={
        <Box>
          <Button
            selected={processingQueue}
            icon={processingQueue ? 'toggle-on' : 'toggle-off'}
            onClick={() => act('process')}
          >
            Печать
          </Button>
          <Button
            disabled={queue.length === 0}
            icon="eraser"
            onClick={() => act('unqueueall')}
          >
            Очистить
          </Button>
        </Box>
      }
    >
      <Stack fill vertical>
        {queue.length === 0 ? (
          <Box color="label">Очередь печати пуста.</Box>
        ) : (
          <>
            <Stack.Item className="Exofab__queue--queue" grow overflow="auto">
              {queue.map((line, index) => (
                <Box key={index} color={line.notEnough && 'bad'}>
                  {index + 1}. {line.name}
                  {index > 0 && (
                    <Button
                      icon="arrow-up"
                      onClick={() =>
                        act('queueswap', {
                          from: index + 1,
                          to: index,
                        })
                      }
                    />
                  )}
                  {index < queue.length - 1 && (
                    <Button
                      icon="arrow-down"
                      onClick={() =>
                        act('queueswap', {
                          from: index + 1,
                          to: index + 2,
                        })
                      }
                    />
                  )}
                  <Button
                    icon="times"
                    color="red"
                    onClick={() =>
                      act('unqueue', {
                        index: index + 1,
                      })
                    }
                  />
                </Box>
              ))}
            </Stack.Item>
            {queueTime > 0 && (
              <Stack.Item className="Exofab__queue--time">
                <Divider />
                Время печати:
                <Icon name="clock" mx="0.5rem" />
                <Box inline bold>
                  {new Date((queueTime / 10) * 1000)
                    .toISOString()
                    .substr(14, 5)}
                </Box>
              </Stack.Item>
            )}
            {Object.keys(queueDeficit).length > 0 && (
              <Stack.Item className="Exofab__queue--deficit" shrink={0}>
                <Divider />
                Недостаточно сырья для печати:
                {queueDeficit.map((kv) => (
                  <Box key={kv[0]}>
                    <MaterialCount id={kv[0]} amount={-kv[1]} lineDisplay />
                  </Box>
                ))}
              </Stack.Item>
            )}
          </>
        )}
      </Stack>
    </Section>
  );
};

const MaterialCount = (properties) => {
  const { data } = useBackend<ExosuitFabricatorData>();
  const { id, amount, lineDisplay, onClick, ...rest } = properties;
  const storedAmount = data.materials[id] || 0;
  const curAmount = amount || storedAmount;
  if (curAmount <= 0 && !(id === 'metal' || id === 'glass')) {
    return;
  }
  const insufficient = amount && amount > storedAmount;
  return (
    <Stack
      align="center"
      className={classes([
        'Exofab__material',
        lineDisplay && 'Exofab__material--line',
      ])}
      {...rest}
    >
      {!lineDisplay ? (
        <>
          <Stack.Item basis="content">
            <Button width="85%" color="transparent" onClick={onClick}>
              <Box mt={1} className={classes(['materials32x32', id])} />
            </Button>
          </Stack.Item>
          <Stack.Item grow={1}>
            <Box className="Exofab__material--name">{id}</Box>
            <Box className="Exofab__material--amount">
              {curAmount.toLocaleString('en-US')} см³ (
              {Math.round((curAmount / MINERAL_MATERIAL_AMOUNT) * 10) / 10} лист
              {declension_ru(
                Math.round((curAmount / MINERAL_MATERIAL_AMOUNT) * 10) / 10,
                '',
                'а',
                'ов',
              )}
              )
            </Box>
          </Stack.Item>
        </>
      ) : (
        <>
          <Stack.Item className={classes(['materials32x32', id])} />
          <Stack.Item
            className="Exofab__material--amount"
            color={insufficient && 'bad'}
            ml={0}
            mr={1}
          >
            {curAmount.toLocaleString('en-US')}
          </Stack.Item>
        </>
      )}
    </Stack>
  );
};

const Design = (properties) => {
  const { act, data } = useBackend<ExosuitFabricatorData>();
  const design = properties.design;
  return (
    <Box className="Exofab__design">
      <Button
        disabled={design.notEnough || data.building}
        tooltip={design.desc}
        icon="cog"
        onClick={() =>
          act('build', {
            id: design.id,
          })
        }
      >
        {design.name}
      </Button>
      <Button
        icon="plus-circle"
        onClick={() =>
          act('queue', {
            id: design.id,
          })
        }
      />
      <Box className="Exofab__design--cost">
        {Object.entries(design.cost).map((kv) => (
          <Box key={kv[0]}>
            <MaterialCount id={kv[0]} amount={kv[1]} lineDisplay />
          </Box>
        ))}
      </Box>
      <Stack className="Exofab__design--time">
        <Stack.Item>
          <Icon name="clock" />
          {design.time > 0 ? (
            <>
              {design.time / 10} секунд
              {declension_ru(design.time / 10, 'у', 'ы', '')}
            </>
          ) : (
            'Мгновенно'
          )}
        </Stack.Item>
      </Stack>
    </Box>
  );
};
