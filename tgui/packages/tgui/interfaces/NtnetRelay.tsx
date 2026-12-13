import {
  AnimatedNumber,
  Box,
  Button,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Data = {
  enabled: BooleanLike;
  dos_capacity: number;
  dos_overload: number;
  dos_crashed: BooleanLike;
};

const OUTAGE_WARNING = `Сетевой буфер переполнен. Пока реле обрабатывает накопленные данные, новые запросы отклоняются.`;

export const NtnetRelay = (props) => {
  const { act, data } = useBackend<Data>();
  const { enabled, dos_capacity, dos_overload, dos_crashed } = data;

  return (
    <Window title="Квантовое реле NTNet" width={400} height={300}>
      <Window.Content>
        <Section
          title="Сетевой буфер"
          buttons={
            <Button
              icon="power-off"
              selected={enabled}
              content={enabled ? 'ВКЛ.' : 'ВЫКЛ.'}
              onClick={() => act('toggle')}
            />
          }
        >
          {!dos_crashed ? (
            <ProgressBar
              value={dos_overload}
              minValue={0}
              maxValue={dos_capacity}
            >
              <AnimatedNumber value={dos_overload} /> GQ
              {' / '}
              {dos_capacity} GQ
            </ProgressBar>
          ) : (
            <Box fontFamily="monospace">
              <Box fontSize="20px">БУФЕР ПЕРЕПОЛНЕН</Box>
              <Box fontSize="16px">ВОССТАНОВЛЕНИЕ</Box>
              <Box>{OUTAGE_WARNING}</Box>
              <Box fontSize="20px" color="bad">
                РУЧНАЯ ОЧИСТКА
              </Box>
              <Box fontSize="16px" color="bad">
                ВОЗМОЖНА ПОТЕРЯ ДАННЫХ
              </Box>
              <Button
                icon="signal"
                content="ОЧИСТИТЬ БУФЕР"
                mt={1}
                color="bad"
                onClick={() => act('restart')}
              />
            </Box>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
