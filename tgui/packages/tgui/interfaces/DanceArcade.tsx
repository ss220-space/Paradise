import { useState } from 'react';
import {
  Box,
  Button,
  Collapsible,
  Flex,
  LabeledList,
  NoticeBox,
  Section,
  Slider,
  Table,
  Tabs,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type TrackEntry = {
  id: string;
  song_key: string;
  name: string;
  difficulty: string;
};

type PartyMember = {
  name: string;
  assignment: string;
  is_ready: boolean;
};

type ConnectedPlayer = {
  name: string;
  assignment: string;
  in_my_party: boolean;
  in_other_party: boolean;
  invited_by_me: boolean;
  invited_me: boolean;
};

type PlayerRecord = {
  name: string;
  assignment: string;
  track_scores: Record<string, number>;
  total_score: number;
};

type DanceArcadeData = {
  current_user_name: string | null;
  has_linked_pad: boolean;
  session_running: boolean;
  selected_track_id: string;
  music_volume: number;
  sfx_volume: number;
  reverse_scroll: boolean;
  is_emagged: boolean;
  in_party: boolean;
  is_user_ready: boolean;
  party_max_size: number;
  party_members: PartyMember[];
  connected_players: ConnectedPlayer[];
  tracks: TrackEntry[];
  leaderboard: PlayerRecord[];
};

export const DanceArcade = (props: unknown) => {
  const { act, data } = useBackend<DanceArcadeData>();
  const {
    current_user_name,
    has_linked_pad,
    session_running,
    selected_track_id,
    music_volume = 35,
    sfx_volume = 35,
    reverse_scroll = false,
    is_emagged = false,
    in_party,
    is_user_ready,
    party_max_size = 4,
    party_members = [],
    connected_players = [],
    tracks = [],
    leaderboard = [],
  } = data;

  const [activeTab, setActiveTab] = useState<'lobby' | 'party' | 'leaderboard'>(
    'lobby',
  );
  const [selectedSongFilter, setSelectedSongFilter] = useState<string>('total');
  const [selectedDiffFilter, setSelectedDiffFilter] = useState<string>('all');

  const isSessionActive = Boolean(session_running);
  const isUserInParty = Boolean(in_party);
  const isReady = Boolean(is_user_ready);
  const hasLinkedPad = Boolean(has_linked_pad);

  const songsMap = new Map<string, { name: string; variants: TrackEntry[] }>();
  for (const track of tracks) {
    const existing = songsMap.get(track.song_key);
    if (existing) {
      existing.variants.push(track);
    } else {
      songsMap.set(track.song_key, { name: track.name, variants: [track] });
    }
  }
  const groupedSongs = Array.from(songsMap.entries());

  const SONG_WEEKS: Record<string, string> = {
    tutorial: 'Tutorial',
    bopeebo: 'Week 1 — Daddy Dearest',
    fresh: 'Week 1 — Daddy Dearest',
    dadbattle: 'Week 1 — Daddy Dearest',
    spookeez: 'Week 2 — Spooky Month',
    south: 'Week 2 — Spooky Month',
    monster: 'Week 2 — Spooky Month',
    pico: 'Week 3 — Pico',
    'philly nice': 'Week 3 — Pico',
    blammed: 'Week 3 — Pico',
    'satin panties': 'Week 4 — Mommy Mearest',
    high: 'Week 4 — Mommy Mearest',
    'm.i.l.f': 'Week 4 — Mommy Mearest',
    cocoa: 'Week 5 — Red Snow',
    eggnog: 'Week 5 — Red Snow',
    'winter horrorland': 'Week 5 — Red Snow',
    senpai: 'Week 6 — Hating Simulator',
    roses: 'Week 6 — Hating Simulator',
    thorns: 'Week 6 — Hating Simulator',
    ugh: 'Week 7 — Tankman',
    guns: 'Week 7 — Tankman',
    stress: 'Week 7 — Tankman',
  };

  const weeksMap = new Map<
    string,
    Array<[string, { name: string; variants: TrackEntry[] }]>
  >();
  for (const entry of groupedSongs) {
    const weekTitle = SONG_WEEKS[entry[0]] || 'Бонусные уровни';
    const list = weeksMap.get(weekTitle);
    if (list) {
      list.push(entry);
    } else {
      weeksMap.set(weekTitle, [entry]);
    }
  }
  const groupedWeeks = Array.from(weeksMap.entries());

  const getPlayerFilteredScore = (player: PlayerRecord): number => {
    if (selectedSongFilter === 'total') {
      if (selectedDiffFilter === 'all') {
        return player.total_score;
      }
      return tracks
        .filter((track) => track.difficulty === selectedDiffFilter)
        .reduce((sum, track) => sum + (player.track_scores[track.id] || 0), 0);
    }
    const matchingTracks = tracks.filter(
      (track) =>
        track.song_key === selectedSongFilter &&
        (selectedDiffFilter === 'all' ||
          track.difficulty === selectedDiffFilter),
    );
    return matchingTracks.reduce(
      (sum, track) => sum + (player.track_scores[track.id] || 0),
      0,
    );
  };

  const sortedLeaderboard = [...leaderboard].sort(
    (first, second) =>
      getPlayerFilteredScore(second) - getPlayerFilteredScore(first),
  );

  const getDifficultyColor = (diffLabel: string): string | undefined => {
    if (diffLabel === 'Легкий') {
      return 'good';
    }
    if (diffLabel === 'Средний') {
      return 'average';
    }
    if (diffLabel === 'Экстрим') {
      return undefined;
    }
    return 'bad';
  };

  return (
    <Window width={580} height={540}>
      <Window.Content scrollable>
        <Tabs>
          <Tabs.Tab
            selected={activeTab === 'lobby'}
            icon="music"
            onClick={() => setActiveTab('lobby')}
          >
            Игровое лобби
          </Tabs.Tab>
          <Tabs.Tab
            selected={activeTab === 'party'}
            icon="users"
            onClick={() => setActiveTab('party')}
          >
            Игроки и Пати
          </Tabs.Tab>
          <Tabs.Tab
            selected={activeTab === 'leaderboard'}
            icon="trophy"
            onClick={() => setActiveTab('leaderboard')}
          >
            Таблица рекордов
          </Tabs.Tab>
        </Tabs>

        {activeTab === 'lobby' ? (
          <>
            <Section title="Статус установки">
              <LabeledList>
                <LabeledList.Item label="Текущий профиль">
                  {current_user_name ? (
                    <Box color="good" bold>
                      {current_user_name}
                    </Box>
                  ) : (
                    <Box color="bad">
                      Не авторизован (приложите ID-карту к автомату)
                    </Box>
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Режим игры">
                  {isUserInParty
                    ? `Матч в пати (${party_members.length}/${party_max_size} чел.)`
                    : 'Одиночный заезд'}
                </LabeledList.Item>
                <LabeledList.Item label="Громкость музыки">
                  <Slider
                    value={music_volume}
                    minValue={0}
                    maxValue={100}
                    step={5}
                    unit="%"
                    onChange={(e, value) =>
                      act('set_music_volume', { volume: value })
                    }
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Громкость эффектов">
                  <Slider
                    value={sfx_volume}
                    minValue={0}
                    maxValue={100}
                    step={5}
                    unit="%"
                    onChange={(e, value) =>
                      act('set_sfx_volume', { volume: value })
                    }
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Направление стрелок">
                  <Button
                    icon={reverse_scroll ? 'arrow-up' : 'arrow-down'}
                    selected={Boolean(reverse_scroll)}
                    disabled={isSessionActive}
                    onClick={() => act('toggle_reverse_scroll')}
                  >
                    {reverse_scroll
                      ? 'Снизу вверх (Upscroll)'
                      : 'Сверху вниз (Downscroll)'}
                  </Button>
                </LabeledList.Item>
              </LabeledList>
            </Section>

            <Section title="Выбор уровня">
              <Flex direction="column" gap={1}>
                {groupedWeeks.map(([weekTitle, weekSongs]) => {
                  const isWeekSelected = weekSongs.some(([, songGroup]) =>
                    songGroup.variants.some(
                      (variant) => variant.id === selected_track_id,
                    ),
                  );
                  return (
                    <Collapsible
                      key={weekTitle}
                      title={weekTitle}
                      open={isWeekSelected}
                    >
                      <Flex direction="column" gap={1}>
                        {weekSongs.map(([songKey, songGroup]) => {
                          const isSongSelected = songGroup.variants.some(
                            (variant) => variant.id === selected_track_id,
                          );
                          return (
                            <Flex
                              key={songKey}
                              align="center"
                              width="100%"
                              backgroundColor={
                                isSongSelected
                                  ? 'rgba(255, 255, 255, 0.06)'
                                  : undefined
                              }
                              p={0.75}
                              style={{ borderRadius: '4px' }}
                            >
                              <Flex.Item grow={1}>
                                <Box bold fontSize="14px" pl={0.5}>
                                  {songGroup.name}
                                </Box>
                              </Flex.Item>
                              <Flex.Item>
                                <Flex gap={0.5}>
                                  {songGroup.variants.map((variant) => {
                                    const isSelected =
                                      selected_track_id === variant.id;
                                    return (
                                      <Button
                                        key={variant.id}
                                        width="72px"
                                        textAlign="center"
                                        selected={isSelected}
                                        color={getDifficultyColor(
                                          variant.difficulty,
                                        )}
                                        style={
                                          variant.difficulty === 'Экстрим' &&
                                          !isSelected
                                            ? {
                                                backgroundColor: '#E91E63',
                                                color: '#FFFFFF',
                                              }
                                            : undefined
                                        }
                                        disabled={
                                          isSessionActive ||
                                          (Boolean(is_emagged) &&
                                            (variant.difficulty === 'Легкий' ||
                                              variant.difficulty === 'Средний'))
                                        }
                                        onClick={() =>
                                          act('select_track', {
                                            track_id: variant.id,
                                          })
                                        }
                                      >
                                        {variant.difficulty}
                                      </Button>
                                    );
                                  })}
                                </Flex>
                              </Flex.Item>
                            </Flex>
                          );
                        })}
                      </Flex>
                    </Collapsible>
                  );
                })}
              </Flex>
            </Section>

            {isUserInParty && !isSessionActive ? (
              <Section title="Готовность участников пати">
                <Box mb={1.5}>
                  {party_members.map((member) => (
                    <Box key={member.name} mb={0.5}>
                      <Box
                        inline
                        bold
                        color={member.is_ready ? 'good' : 'average'}
                      >
                        {member.is_ready ? '[ГОТОВ] ' : '[ОЖИДАНИЕ] '}
                      </Box>
                      <b>{member.name}</b>
                    </Box>
                  ))}
                </Box>

                <Button
                  fluid
                  color={isReady ? 'good' : 'default'}
                  textAlign="center"
                  lineHeight={2.4}
                  fontSize="15px"
                  icon={isReady ? 'check-square' : 'square'}
                  disabled={!hasLinkedPad || !current_user_name}
                  onClick={() => act('toggle_ready')}
                >
                  {isReady
                    ? 'Готов! (Нажмите, чтобы отменить)'
                    : 'Готов к запуску уровня'}
                </Button>
              </Section>
            ) : null}

            <Section>
              {!isSessionActive ? (
                !isUserInParty ? (
                  <Button
                    fluid
                    color="good"
                    textAlign="center"
                    lineHeight={2.5}
                    fontSize="15px"
                    icon="play"
                    disabled={!hasLinkedPad || !current_user_name}
                    onClick={() => act('start_solo')}
                  >
                    Начать одиночный танец
                  </Button>
                ) : null
              ) : (
                <Button
                  fluid
                  color="bad"
                  textAlign="center"
                  lineHeight={2.5}
                  fontSize="15px"
                  icon="stop"
                  disabled={Boolean(is_emagged)}
                  onClick={() => act('stop_game')}
                >
                  {is_emagged
                    ? 'ВЫХОД ЗАБЛОКИРОВАН'
                    : 'Остановить текущую сессию'}
                </Button>
              )}
            </Section>
          </>
        ) : null}

        {activeTab === 'party' ? (
          <>
            <Section
              title="Текущее пати"
              buttons={
                isUserInParty ? (
                  <Button
                    color="bad"
                    icon="sign-out-alt"
                    disabled={isSessionActive}
                    onClick={() => act('leave_party')}
                  >
                    Покинуть пати
                  </Button>
                ) : null
              }
            >
              {party_members.length === 0 ? (
                <Box color="label">
                  Вы не состоите в пати. Пригласите игрока из списка ниже (до{' '}
                  {party_max_size} участников).
                </Box>
              ) : (
                <>
                  <Table mb={1.5}>
                    <Table.Row header>
                      <Table.Cell width="55%">Участник</Table.Cell>
                      <Table.Cell width="25%">Должность</Table.Cell>
                      <Table.Cell width="20%" textAlign="right">
                        Статус
                      </Table.Cell>
                    </Table.Row>
                    {party_members.map((member) => (
                      <Table.Row key={member.name}>
                        <Table.Cell bold>{member.name}</Table.Cell>
                        <Table.Cell color="label">
                          {member.assignment}
                        </Table.Cell>
                        <Table.Cell
                          textAlign="right"
                          color={member.is_ready ? 'good' : 'average'}
                        >
                          {member.is_ready ? 'Готов' : 'Ожидание'}
                        </Table.Cell>
                      </Table.Row>
                    ))}
                  </Table>
                  <Button
                    fluid
                    color={isReady ? 'good' : 'default'}
                    textAlign="center"
                    lineHeight={2.2}
                    fontSize="14px"
                    icon={isReady ? 'check-square' : 'square'}
                    disabled={
                      isSessionActive || !hasLinkedPad || !current_user_name
                    }
                    onClick={() => act('toggle_ready')}
                  >
                    {isReady
                      ? 'Готов! (Ожидание остальных)'
                      : 'Подтвердить готовность к старту'}
                  </Button>
                </>
              )}
            </Section>

            <Section title="Подключенные игроки">
              {connected_players.length === 0 ? (
                <NoticeBox>
                  За игровыми автоматами сейчас нет авторизованных игроков.
                </NoticeBox>
              ) : (
                <Table>
                  <Table.Row header>
                    <Table.Cell width="38%">Игрок</Table.Cell>
                    <Table.Cell width="27%">Должность</Table.Cell>
                    <Table.Cell width="35%" textAlign="right">
                      Действие
                    </Table.Cell>
                  </Table.Row>
                  {connected_players.map((player) => {
                    const isSelf = player.name === current_user_name;
                    return (
                      <Table.Row key={player.name}>
                        <Table.Cell bold>{player.name}</Table.Cell>
                        <Table.Cell color="label">
                          {player.assignment}
                        </Table.Cell>
                        <Table.Cell textAlign="right">
                          {isSelf ? (
                            <Box color="label">Это вы</Box>
                          ) : player.in_my_party ? (
                            <Box color="good">В вашем пати</Box>
                          ) : player.in_other_party ? (
                            <Box color="label">В другом пати</Box>
                          ) : player.invited_me ? (
                            <Flex justify="flex-end" gap={0.5}>
                              <Button
                                color="good"
                                icon="check"
                                disabled={isSessionActive || !current_user_name}
                                onClick={() =>
                                  act('accept_duel_invite', {
                                    inviter_name: player.name,
                                  })
                                }
                              >
                                Принять
                              </Button>
                              <Button
                                color="bad"
                                icon="times"
                                disabled={isSessionActive}
                                onClick={() => act('decline_duel_invite')}
                              />
                            </Flex>
                          ) : player.invited_by_me ? (
                            <Button
                              color="bad"
                              icon="times"
                              disabled={isSessionActive || !current_user_name}
                              onClick={() =>
                                act('cancel_duel_invite', {
                                  target_name: player.name,
                                })
                              }
                            >
                              Отменить запрос
                            </Button>
                          ) : (
                            <Button
                              icon="bolt"
                              disabled={isSessionActive || !current_user_name}
                              onClick={() =>
                                act('send_duel_invite', {
                                  target_name: player.name,
                                })
                              }
                            >
                              Пригласить в пати
                            </Button>
                          )}
                        </Table.Cell>
                      </Table.Row>
                    );
                  })}
                </Table>
              )}
            </Section>
          </>
        ) : null}

        {activeTab === 'leaderboard' ? (
          <Section title="Общий рейтинг игроков станции">
            <Box mb={1.5}>
              <LabeledList>
                <LabeledList.Item label="Уровень">
                  <Flex wrap="wrap" gap={0.75}>
                    <Button
                      selected={selectedSongFilter === 'total'}
                      onClick={() => setSelectedSongFilter('total')}
                    >
                      Все уровни
                    </Button>
                    {groupedSongs.map(([songKey, songGroup]) => (
                      <Button
                        key={songKey}
                        selected={selectedSongFilter === songKey}
                        onClick={() => setSelectedSongFilter(songKey)}
                      >
                        {songGroup.name}
                      </Button>
                    ))}
                  </Flex>
                </LabeledList.Item>
                <LabeledList.Item label="Сложность">
                  <Flex wrap="wrap" gap={0.5}>
                    <Button
                      width="64px"
                      textAlign="center"
                      selected={selectedDiffFilter === 'all'}
                      onClick={() => setSelectedDiffFilter('all')}
                    >
                      Все
                    </Button>
                    {['Легкий', 'Средний', 'Сложный', 'Экстрим'].map(
                      (diffLabel) => (
                        <Button
                          key={diffLabel}
                          width="76px"
                          textAlign="center"
                          color={getDifficultyColor(diffLabel)}
                          style={
                            diffLabel === 'Экстрим' &&
                            selectedDiffFilter !== diffLabel
                              ? {
                                  backgroundColor: '#E91E63',
                                  color: '#FFFFFF',
                                }
                              : undefined
                          }
                          selected={selectedDiffFilter === diffLabel}
                          onClick={() => setSelectedDiffFilter(diffLabel)}
                        >
                          {diffLabel}
                        </Button>
                      ),
                    )}
                  </Flex>
                </LabeledList.Item>
              </LabeledList>
            </Box>

            {sortedLeaderboard.length === 0 ? (
              <NoticeBox>
                В этом раунде еще никто не зарегистрировал ID-карту на игровых
                автоматах.
              </NoticeBox>
            ) : (
              <Table>
                <Table.Row header>
                  <Table.Cell width="10%">#</Table.Cell>
                  <Table.Cell width="45%">Игрок</Table.Cell>
                  <Table.Cell width="25%">Должность</Table.Cell>
                  <Table.Cell width="20%" textAlign="right">
                    Очки
                  </Table.Cell>
                </Table.Row>
                {sortedLeaderboard.map((player, index) => (
                  <Table.Row key={player.name}>
                    <Table.Cell>{index + 1}</Table.Cell>
                    <Table.Cell bold>{player.name}</Table.Cell>
                    <Table.Cell color="label">{player.assignment}</Table.Cell>
                    <Table.Cell textAlign="right" bold>
                      {getPlayerFilteredScore(player)}
                    </Table.Cell>
                  </Table.Row>
                ))}
              </Table>
            )}
          </Section>
        ) : null}
      </Window.Content>
    </Window>
  );
};
