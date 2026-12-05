import { useEffect, useMemo, useState } from 'react';
import {
  AnimatedNumber,
  Box,
  Button,
  Divider,
  Flex,
  Icon,
  Input,
  Section,
  Tabs,
} from 'tgui-core/components';
import { capitalize } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type CategoryStage = {
  category_name: string;
  category_stage: number;
};

type FlayerAbility = {
  name: string;
  desc: string;
  upgrade_info: string;
  max_level: number;
  cost: number;
  upgrade_increase: number;
  stage: number;
  category: string;
  kind: string;
  ability_path: string;
};

type CategoryTab = {
  category_name: string;
  abilities: FlayerAbility[];
};

type KnownAbility = {
  name: string;
  desc: string;
  upgrade_info: string;
  current_level: number;
  max_level: number;
  cost: number;
  upgrade_increase: number;
  stage: number;
  category: string;
  kind: string;
  is_maxed: boolean;
  ability_path: string;
};

type AugmentMenuData = {
  usable_swarms: number;
  can_pick_capstone: boolean;
  category_stages: CategoryStage[];
  ability_tabs: CategoryTab[];
  known_abilities: KnownAbility[];
};

/** Optimistic purchase preview, cleared as soon as the server answers. */
type PendingPurchase = {
  path: string;
  next_level: number;
  next_cost: number;
  swarms_after: number;
};

const UPGRADES_TAB = 'upgrades';
const CAPSTONE_STAGE = 4;

const CATEGORY_LABELS: Record<string, string> = {
  general: 'Общие',
  destroyer: 'Разрушитель',
  intruder: 'Лазутчик',
  swarmer: 'Рой',
};

const CATEGORY_ICONS: Record<string, string> = {
  general: 'brain',
  destroyer: 'crosshairs',
  intruder: 'user-secret',
  swarmer: 'layer-group',
};

const CATEGORY_ORDER: Record<string, number> = {
  general: 0,
  destroyer: 1,
  intruder: 2,
  swarmer: 3,
};

const categoryIcon = (category: string) =>
  CATEGORY_ICONS[category] || 'circle-nodes';

const categoryLabel = (category: string) =>
  CATEGORY_LABELS[category] || capitalize(category || '');

const categoryRank = (category: string) =>
  CATEGORY_ORDER[category] ?? Object.keys(CATEGORY_ORDER).length;

export const AugmentMenu = (_props: unknown) => {
  return (
    <Window width={760} height={780}>
      <Window.Content scrollable>
        <Menu />
      </Window.Content>
    </Window>
  );
};

const LevelPips = (props: { level: number; maxLevel: number }) => {
  const max = Math.max(props.maxLevel, 1);
  return (
    <Box className="AugmentMenu__pips">
      {Array.from({ length: max }, (_, index) => (
        <Box
          key={index}
          className={
            'AugmentMenu__pip' +
            (index < props.level ? ' AugmentMenu__pip--filled' : '')
          }
        />
      ))}
      <Box as="span" className="AugmentMenu__pipsText">
        {props.level} / {props.maxLevel}
      </Box>
    </Box>
  );
};

type AbilityCardProps = {
  name: string;
  desc?: string;
  upgradeInfo?: string;
  category: string;
  level: number;
  maxLevel: number;
  cost: number;
  swarms: number;
  owned: boolean;
  stage?: number;
  locked?: boolean;
  lockedReason?: string;
  pending?: boolean;
  busy?: boolean;
  onPurchase?: () => void;
};

const AbilityCard = (props: AbilityCardProps) => {
  const maxed = props.level >= props.maxLevel;
  const affordable = props.cost <= props.swarms;
  const canBuy =
    !props.locked && !maxed && affordable && !props.busy && !!props.onPurchase;

  const tooltip = props.locked
    ? props.lockedReason
    : maxed
      ? 'Достигнут максимальный уровень'
      : !affordable
        ? `Не хватает ${props.cost - props.swarms} единиц роя`
        : undefined;

  const className = [
    'AugmentMenu__card',
    `AugmentMenu__card--${props.category}`,
    props.locked && 'AugmentMenu__card--locked',
    maxed && !props.pending && 'AugmentMenu__card--maxed',
    props.pending && 'AugmentMenu__card--pending',
  ]
    .filter(Boolean)
    .join(' ');

  return (
    <Box className={className}>
      <Flex align="center" wrap="wrap">
        <Flex.Item grow={1} basis={0}>
          <Flex align="center">
            <Icon
              name={categoryIcon(props.category)}
              className="AugmentMenu__cardIcon"
            />
            <Box bold className="AugmentMenu__cardTitle">
              {props.name}
            </Box>
            {maxed && !props.pending && (
              <Box className="AugmentMenu__badge AugmentMenu__badge--maxed">
                МАКС
              </Box>
            )}
            {props.owned && !maxed && (
              <Box className="AugmentMenu__badge">Изучено</Box>
            )}
            {props.stage !== undefined && props.stage > 1 && (
              <Box className="AugmentMenu__badge">Этап {props.stage}</Box>
            )}
          </Flex>
          <LevelPips level={props.level} maxLevel={props.maxLevel} />
        </Flex.Item>
        <Flex.Item className="AugmentMenu__cardAction">
          {maxed && !props.pending ? (
            <Box className="AugmentMenu__maxedLabel">
              <Icon name="check" mr={0.5} />
              Максимум
            </Box>
          ) : (
            <Flex align="center">
              <Box
                className={
                  'AugmentMenu__cost' +
                  (!affordable && !props.pending
                    ? ' AugmentMenu__cost--insufficient'
                    : '')
                }
              >
                <Icon name="circle-nodes" mr={0.5} />
                {props.cost}
              </Box>
              <Button
                ml={1}
                disabled={!canBuy}
                icon={
                  props.pending ? 'spinner' : props.owned ? 'arrow-up' : 'plus'
                }
                iconSpin={props.pending}
                tooltip={tooltip}
                onClick={props.onPurchase}
              >
                {props.pending
                  ? 'Обработка'
                  : props.owned
                    ? 'Улучшить'
                    : 'Приобрести'}
              </Button>
            </Flex>
          )}
        </Flex.Item>
      </Flex>
      {!!props.desc && (
        <Box className="AugmentMenu__cardDesc">{props.desc}</Box>
      )}
      {!!props.upgradeInfo && (
        <Flex className="AugmentMenu__cardUpgrade" align="start">
          <Box>
            <Box as="span" bold>
              Улучшение:{' '}
            </Box>
            {props.upgradeInfo}
          </Box>
        </Flex>
      )}
    </Box>
  );
};

const Menu = () => {
  const { act, data } = useBackend<AugmentMenuData>();
  const {
    usable_swarms = 0,
    can_pick_capstone = true,
    category_stages = [],
    ability_tabs = [],
    known_abilities = [],
  } = data;

  const [selectedTabName, setSelectedTabName] = useState(
    ability_tabs[0]?.category_name || '',
  );
  const [searchText, setSearchText] = useState('');
  const [pending, setPending] = useState<PendingPurchase | null>(null);

  // Static data can arrive in a later message than the first render.
  useEffect(() => {
    if (!selectedTabName && ability_tabs.length > 0) {
      setSelectedTabName(ability_tabs[0].category_name);
    }
  }, [ability_tabs, selectedTabName]);

  // Any fresh payload from the server resolves (and clears) the optimistic lock.
  useEffect(() => {
    setPending(null);
  }, [data]);

  // Safety net in case the server never answers a purchase request.
  useEffect(() => {
    if (!pending) {
      return;
    }
    const timeout = setTimeout(() => setPending(null), 3000);
    return () => clearTimeout(timeout);
  }, [pending]);

  const stageByCategory = useMemo(() => {
    const stages: Record<string, number> = {};
    for (const stage of category_stages) {
      stages[stage.category_name] = stage.category_stage;
    }
    return stages;
  }, [category_stages]);

  const knownByPath = useMemo(() => {
    const known: Record<string, KnownAbility> = {};
    for (const ability of known_abilities) {
      known[ability.ability_path] = ability;
    }
    return known;
  }, [known_abilities]);

  const swarms = pending ? pending.swarms_after : usable_swarms;
  const searchLower = searchText.trim().toLowerCase();

  const pendingFor = (path: string) =>
    pending && pending.path === path ? pending : null;

  const matchesSearch = (name: string, desc?: string) =>
    !searchLower ||
    name.toLowerCase().includes(searchLower) ||
    (desc || '').toLowerCase().includes(searchLower);

  const startPurchase = (
    path: string,
    cost: number,
    level: number,
    maxLevel: number,
    upgradeIncrease: number,
  ) => {
    if (pending) {
      return;
    }
    const nextLevel = Math.min(level + 1, maxLevel);
    setPending({
      path,
      next_level: nextLevel,
      next_cost: nextLevel >= maxLevel ? cost : cost + upgradeIncrease,
      swarms_after: Math.max(0, swarms - cost),
    });
    act('purchase', { ability_path: path });
  };

  const renderEmpty = (text: string) => (
    <Box className="AugmentMenu__empty">
      <Icon name="ghost" size={2} />
      <Box mt={0.5}>{text}</Box>
    </Box>
  );

  const currentTab = ability_tabs.find(
    (tab) => tab.category_name === selectedTabName,
  );

  const renderAbilityTab = () => {
    if (!currentTab) {
      return renderEmpty('Способности не найдены.');
    }
    const currentStage = stageByCategory[currentTab.category_name] ?? 1;
    const abilities = currentTab.abilities
      .filter((ability) => ability.stage <= currentStage)
      .filter((ability) => matchesSearch(ability.name, ability.desc))
      .sort((a, b) => a.stage - b.stage || a.name.localeCompare(b.name, 'ru'));
    const hiddenAhead = currentTab.abilities.some(
      (ability) => ability.stage > currentStage,
    );

    if (abilities.length === 0) {
      return renderEmpty('Способности не найдены.');
    }

    return (
      <Box>
        {abilities.map((ability) => {
          const known = knownByPath[ability.ability_path];
          const preview = pendingFor(ability.ability_path);
          const isPending = !!preview;
          const level = preview
            ? preview.next_level
            : known
              ? known.current_level
              : 0;
          const cost = preview
            ? preview.next_cost
            : known
              ? known.cost
              : ability.cost;
          const capstoneBlocked =
            ability.stage >= CAPSTONE_STAGE && !can_pick_capstone && !known;
          return (
            <AbilityCard
              key={ability.ability_path}
              name={ability.name}
              desc={ability.desc}
              upgradeInfo={
                ability.max_level > 1 ? ability.upgrade_info : undefined
              }
              category={ability.category}
              level={level}
              maxLevel={ability.max_level}
              cost={cost}
              swarms={swarms}
              owned={!!known}
              stage={ability.stage}
              locked={capstoneBlocked}
              lockedReason="Вы уже выбрали высшую форму"
              pending={isPending}
              busy={!!pending}
              onPurchase={() =>
                startPurchase(
                  ability.ability_path,
                  cost,
                  level,
                  ability.max_level,
                  ability.upgrade_increase,
                )
              }
            />
          );
        })}
        {hiddenAhead && (
          <Box className="AugmentMenu__hint">
            <Icon name="lock" mr={0.5} />
            Следующий этап откроется после приобретения способности текущего
            этапа.
          </Box>
        )}
      </Box>
    );
  };

  const renderUpgradeTab = () => {
    const visible = known_abilities.filter((known) =>
      matchesSearch(known.name, known.desc),
    );
    const sortKnown = (a: KnownAbility, b: KnownAbility) =>
      categoryRank(a.category) - categoryRank(b.category) ||
      a.name.localeCompare(b.name, 'ru');

    const upgradable = visible
      .filter((known) => !known.is_maxed)
      .sort(sortKnown);
    const maxed = visible.filter((known) => known.is_maxed).sort(sortKnown);

    if (visible.length === 0) {
      return renderEmpty('Улучшения не найдены.');
    }

    const renderKnown = (known: KnownAbility) => {
      const preview = pendingFor(known.ability_path);
      const isPending = !!preview;
      const level = preview ? preview.next_level : known.current_level;
      const cost = preview ? preview.next_cost : known.cost;
      return (
        <AbilityCard
          key={known.ability_path}
          name={known.name}
          desc={known.desc}
          upgradeInfo={known.upgrade_info}
          category={known.category}
          level={level}
          maxLevel={known.max_level}
          cost={cost}
          swarms={swarms}
          owned
          stage={known.stage}
          pending={isPending}
          busy={!!pending}
          onPurchase={
            known.is_maxed
              ? undefined
              : () =>
                  startPurchase(
                    known.ability_path,
                    cost,
                    level,
                    known.max_level,
                    known.upgrade_increase,
                  )
          }
        />
      );
    };

    return (
      <Box>
        {upgradable.map(renderKnown)}
        {maxed.length > 0 && (
          <Box mt={1}>
            <Divider />
            <Box className="AugmentMenu__subheader">
              Максимальный уровень · {maxed.length}
            </Box>
            {maxed.map(renderKnown)}
          </Box>
        )}
        {upgradable.length === 0 && maxed.length > 0 && (
          <Box className="AugmentMenu__hint">
            <Icon name="check" mr={0.5} />
            Все приобретённые способности уже достигли максимального уровня.
          </Box>
        )}
      </Box>
    );
  };

  return (
    <Box className="AugmentMenu">
      <Section className="AugmentMenu__header">
        <Flex align="center">
          <Flex.Item ml={1} grow={1}>
            <Box bold fontSize="1.05rem">
              Протоколы улучшения
            </Box>
          </Flex.Item>
          <Box textAlign="right">
            <Box className="AugmentMenu__headerLabel">ДОСТУПНО РОЯ</Box>
            <Box className="AugmentMenu__swarms">
              <AnimatedNumber value={swarms} />
            </Box>
          </Box>
        </Flex>
      </Section>

      <Section>
        <Tabs fluid>
          {ability_tabs.map((tab) => {
            const stage = stageByCategory[tab.category_name] ?? 1;
            const showStage = tab.category_name !== 'general';
            return (
              <Tabs.Tab
                key={tab.category_name}
                selected={selectedTabName === tab.category_name}
                onClick={() => {
                  setSelectedTabName(tab.category_name);
                  setSearchText('');
                }}
              >
                <Icon name={categoryIcon(tab.category_name)} mr={0.5} />
                {categoryLabel(tab.category_name)}
                {showStage && (
                  <Box as="span" className="AugmentMenu__tabStage">
                    {' '}
                    · этап {Math.min(stage, CAPSTONE_STAGE)}
                  </Box>
                )}
              </Tabs.Tab>
            );
          })}
          <Tabs.Tab
            key={UPGRADES_TAB}
            selected={selectedTabName === UPGRADES_TAB}
            onClick={() => {
              setSelectedTabName(UPGRADES_TAB);
              setSearchText('');
            }}
          >
            <Icon name="arrow-up" mr={0.5} />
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
          {selectedTabName === UPGRADES_TAB
            ? renderUpgradeTab()
            : renderAbilityTab()}
        </Box>
      </Section>
    </Box>
  );
};
