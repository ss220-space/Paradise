import { Box, Button, LabeledList, Stack } from 'tgui-core/components';

type GasEntry = [string, string, number]; // ID, name, and amount.

type ReactionEntry = [string, string, number]; // ID, name, and amount.

export type Gasmix = {
  name?: string;
  gases: GasEntry[]; // ID, name, and amount.
  temperature: number;
  volume: number;
  pressure: number;
  total_moles: number;
  heat_capacity: number;
  reactions: ReactionEntry[]; // ID, name, and amount.
  reference: string;
};

type GasmixParserProps = {
  gasmix: Gasmix;
  gasesOnClick?: (gas_id: string) => void;
  temperatureOnClick?: () => void;
  volumeOnClick?: () => void;
  pressureOnClick?: () => void;
  heatCapacityOnClick?: () => void;
  reactionOnClick?: (reaction_id: string) => void;
  // Whether we need to show the number of the reaction or not
  detailedReactions?: boolean;
};

export const GasmixParser = (props: GasmixParserProps) => {
  const {
    gasmix,
    gasesOnClick,
    temperatureOnClick,
    volumeOnClick,
    pressureOnClick,
    reactionOnClick,
    heatCapacityOnClick,
    detailedReactions,
    ...rest
  } = props;

  const {
    gases,
    temperature,
    volume,
    pressure,
    total_moles,
    reactions,
    heat_capacity,
  } = gasmix;

  if (total_moles <= 0) {
    return (
      <Box nowrap italic mb="10px">
        Газ не обнаружен!
      </Box>
    );
  }

  return (
    <Stack vertical>
      <Stack.Item>
        <Stack>
          <Stack.Item width="60%">
            {gases?.map((gas) => (
              <LabeledList.Item
                label={
                  gasesOnClick ? (
                    <Button fluid onClick={() => gasesOnClick(gas[0])}>
                      {gas[1]}
                    </Button>
                  ) : (
                    gas[1]
                  )
                }
                key={gas[1]}
              >
                {gas[2].toFixed(2) +
                  ' моль (' +
                  ((gas[2] / total_moles) * 100).toFixed(2) +
                  ' %)'}
              </LabeledList.Item>
            ))}
          </Stack.Item>
          <Stack.Item grow>
            <LabeledList>
              <LabeledList.Item
                label={
                  temperatureOnClick ? (
                    <Button onClick={() => temperatureOnClick()}>
                      Температура
                    </Button>
                  ) : (
                    'Температура'
                  )
                }
              >
                {`${total_moles ? temperature.toFixed(2) : '-'} К`}
              </LabeledList.Item>
              <LabeledList.Item
                label={
                  volumeOnClick ? (
                    <Button onClick={() => volumeOnClick()}>Объём</Button>
                  ) : (
                    'Объём'
                  )
                }
              >
                {`${total_moles ? volume.toFixed(2) : '-'} Л`}
              </LabeledList.Item>
              <LabeledList.Item
                label={
                  pressureOnClick ? (
                    <Button onClick={() => pressureOnClick()}>Давление</Button>
                  ) : (
                    'Давление'
                  )
                }
              >
                {`${total_moles ? pressure.toFixed(2) : '-'} кПА`}
              </LabeledList.Item>
              <LabeledList.Item
                label={
                  heatCapacityOnClick ? (
                    <Button onClick={() => heatCapacityOnClick()}>
                      Теплоёмкость
                    </Button>
                  ) : (
                    'Теплоёмкость'
                  )
                }
              >
                {`${heat_capacity ? heat_capacity.toFixed(2) : '-'} Дж/К`}
              </LabeledList.Item>
            </LabeledList>
          </Stack.Item>
        </Stack>
      </Stack.Item>
      {!!reactions.length && (
        <Stack.Item>
          <Stack vertical>
            <Stack.Item align="center" fontSize="1.2rem" color="label">
              Активные реакции(Не работает на тайлах)
            </Stack.Item>
            {detailedReactions ? (
              <Stack.Item>
                {reactions?.map((reaction) => (
                  <Stack.Item key={`${gasmix.reference}-${reaction[0]}`}>
                    {reactionOnClick ? (
                      <Button
                        onClick={() => reactionOnClick(reaction[0])}
                        mr={1}
                      >
                        {reaction[1]}
                      </Button>
                    ) : (
                      reaction[1]
                    )}
                    - {reaction[2]}
                  </Stack.Item>
                ))}
              </Stack.Item>
            ) : (
              <Stack.Item>
                <Stack>
                  {reactions?.map((reaction) => (
                    <Stack.Item key={`${gasmix.reference}-${reaction[0]}`}>
                      {reactionOnClick ? (
                        <Button
                          onClick={() => reactionOnClick(reaction[0])}
                          mr={1}
                        >
                          {reaction[1]}
                        </Button>
                      ) : (
                        reaction[1]
                      )}
                    </Stack.Item>
                  ))}
                </Stack>
              </Stack.Item>
            )}
          </Stack>
        </Stack.Item>
      )}
    </Stack>
  );
};
