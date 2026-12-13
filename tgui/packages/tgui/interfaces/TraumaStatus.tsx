import { Box, Section } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import { TraumaDoll, type TraumaSnapshot } from './common/TraumaDoll';

type State = { name: string; near: boolean; summary?: string; snapshot: TraumaSnapshot };

export const TraumaStatus = () => {
  const { data } = useBackend<State>();
  return (
    <Window width={440} height={540} title={`Состояние · ${data.name}`}>
      <Window.Content scrollable>
        <Section>
          <Box mb={1} color={data.near ? 'label' : 'average'}>
            {data.near ? data.summary : 'Вне досягаемости · Последний осмотр'}
          </Box>
          {data.snapshot && <TraumaDoll snapshot={data.snapshot} />}
        </Section>
      </Window.Content>
    </Window>
  );
};
