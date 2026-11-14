import { useState } from 'react';
import { Box, Button, Flex, Input, Section, Tabs } from 'tgui-core/components';
import { capitalize } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type AugmentMenuData = {
  usable_swarms: number;
  ability_tabs: CategoryTab[];
  known_abilities: KnownAbility[];
};

type CategoryTab = {
  category_name: string;
  category_stage: number;
  abilities: FlayerAbility[];
};

type FlayerAbility = {
  name: string;
  desc: string;
  max_level: number;
  cost: number;
  stage: number;
  ability_path: string;
};

type KnownAbility = {
  name: string;
  current_level: number;
  max_level: number;
  cost: number;
  upgrade_text: string;
  ability_path: string;
};

const CATEGORY_LABELS: Record<string, string> = {
  general: 'Общие',
  destroyer: 'Разрушитель',
  intruder: 'Лазутчик',
  swarmer: 'Рой',
};

export const AugmentMenu = (_props: unknown) => {
  return (
    <Window width={720} height={760}>
      <Window.Content scrollable>
        <Menu />
      </Window.Content>
    </Window>
  );
};

const Menu = () => {
  const { act, data } = useBackend<AugmentMenuData>();
  const { usable_swarms, ability_tabs, known_abilities } = data;
  const [selectedTabName, setSelectedTabName] = useState(
    ability_tabs[0]?.category_name || '',
  );
  const [searchText, setSearchText] = useState('');

  const currentTab = ability_tabs.find(
    (t) => t.category_name === selectedTabName,
  );
  const showStage = ['intruder', 'destroyer'].includes(selectedTabName);

  const getFilteredAbilities = () => {
    if (!currentTab) return [];
    const maxStage = Math.min(currentTab.category_stage, 4);
    return currentTab.abilities
      .filter(
        (a) =>
          a.stage <= maxStage &&
          (!searchText ||
            a.name.toLowerCase().includes(searchText.toLowerCase())),
      )
      .sort((a, b) => (showStage ? a.stage - b.stage : 0));
  };

  const abilities = getFilteredAbilities();

  const known = (path: string) =>
    known_abilities.find((k) => k.ability_path === path);

  const renderAbilityCard = (ability: FlayerAbility) => {
    const k = known(ability.ability_path);
    const currentCost = k ? k.cost : ability.cost;
    const levelInfo = k
      ? `${k.current_level} / ${k.max_level}`
      : `0 / ${ability.max_level}`;
    const canAfford = currentCost <= usable_swarms;
    const isMaxed = k && k.current_level >= k.max_level;
    const isPurchased = !!k;

    return (
      <Box
        key={ability.ability_path}
        className="AugmentMenu__card"
        p={0.5}
        mx={-1}
      >
        <Flex align="center">
          <Flex.Item ml={0.5} color="label">
            <Box bold>{ability.name}</Box>
            {k ? (
              <Box color="#8a8a8a" fontSize="11px" mt={0.25}>
                {levelInfo}
              </Box>
            ) : (
              <Box color="#8a8a8a" fontSize="11px" mt={0.25}>
                Не изучено
              </Box>
            )}
            {showStage && ability.stage > 0 && (
              <Box color="#8a8a8a" fontSize="11px" mt={0.25}>
                Этап: {ability.stage}
              </Box>
            )}
          </Flex.Item>
          <Flex.Item mr={1} textAlign="right" grow={1}>
            <Box as="span" color="label">
              {isPurchased ? 'Улучшить' : 'Приобрести'}:
            </Box>{' '}
            <Box as="span" bold color="#bb86fc">
              {currentCost}
            </Box>
          </Flex.Item>
          <Flex.Item textAlign="right">
            <Button
              mr={0.5}
              disabled={!canAfford || isMaxed}
              tooltip={
                isMaxed
                  ? 'Достигнут максимальный уровень'
                  : 'Приобрести/улучшить'
              }
              onClick={() =>
                act('purchase', { ability_path: ability.ability_path })
              }
            >
              {isPurchased ? 'Улучшить' : 'Приобрести'}
            </Button>
          </Flex.Item>
        </Flex>
        {!!k && (
          <Flex color="#666" my={0.5} ml={1.5} width="95%" fontSize="12px">
            {ability.desc}
          </Flex>
        )}
      </Box>
    );
  };

  const renderUpgradeCard = (knownAbility: KnownAbility) => {
    const canAfford = knownAbility.cost <= usable_swarms;

    return (
      <Box
        key={knownAbility.ability_path}
        className="AugmentMenu__card"
        p={0.5}
        mx={-1}
      >
        <Flex align="center">
          <Flex.Item ml={0.5} color="label">
            <Box bold>{knownAbility.name}</Box>
            <Box color="#8a8a8a" fontSize="11px" mt={0.25}>
              {knownAbility.current_level} / {knownAbility.max_level}
            </Box>
          </Flex.Item>
          <Flex.Item mr={1} textAlign="right" grow={1}>
            <Box as="span" color="label">
              Стоимость улучшения:
            </Box>{' '}
            <Box as="span" bold color="#bb86fc">
              {knownAbility.cost}
            </Box>
          </Flex.Item>
          <Flex.Item textAlign="right">
            <Button
              mr={0.5}
              disabled={!canAfford}
              onClick={() =>
                act('purchase', { ability_path: knownAbility.ability_path })
              }
            >
              Улучшить
            </Button>
          </Flex.Item>
        </Flex>
        <Flex color="#666" my={0.5} ml={1.5} width="95%" fontSize="12px">
          {knownAbility.upgrade_text}
        </Flex>
      </Box>
    );
  };

  const renderEmpty = () => (
    <Box className="AugmentMenu__empty" p={2}>
      Способности не найдены.
    </Box>
  );

  return (
    <Box>
      <Section title="Ресурсы" height={5.5}>
        <Flex align="center">
          <Flex.Item mt={0.5} color="label">
            Доступно роя:
          </Flex.Item>
          <Flex.Item mt={0.5} ml={2} bold color="#bb86fc">
            {usable_swarms}
          </Flex.Item>
        </Flex>
      </Section>

      <Section title="Способности" flexGrow>
        <Tabs fluid>
          {ability_tabs.map((tab) => (
            <Tabs.Tab
              key={tab.category_name}
              selected={selectedTabName === tab.category_name}
              onClick={() => {
                setSelectedTabName(tab.category_name);
                setSearchText('');
              }}
            >
              {CATEGORY_LABELS[tab.category_name] ||
                capitalize(tab.category_name)}
              {showStage && ` (${Math.min(tab.category_stage, 4)})`}
            </Tabs.Tab>
          ))}
          <Tabs.Tab
            key="upgrades"
            selected={selectedTabName === 'upgrades'}
            onClick={() => {
              setSelectedTabName('upgrades');
              setSearchText('');
            }}
          >
            Улучшения
          </Tabs.Tab>
        </Tabs>

        <Box mt={1}>
          <Input
            width="260px"
            placeholder="Поиск способностей"
            value={searchText}
            onChange={(value) => setSearchText(value)}
            expensive
          />
        </Box>

        <Box mt={1}>
          {selectedTabName === 'upgrades' ? (
            <Box>
              {known_abilities
                .filter((k) => k.current_level < k.max_level)
                .map(renderUpgradeCard)}
              {known_abilities.every((k) => k.current_level >= k.max_level) &&
                renderEmpty()}
            </Box>
          ) : (
            <Box>
              {abilities.length > 0
                ? abilities.map(renderAbilityCard)
                : renderEmpty()}
            </Box>
          )}
        </Box>
      </Section>
    </Box>
  );
};
