import {
  Button,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type PoolPanelData = {
  connected: boolean;
  flow: 'off' | 'fill' | 'drain';
  flowRate: number;
  litres: number;
  capacity: number;
  depth: number;
  ice: number;
  temperature: number | null;
};

const DEPTHS = ['Сухо', 'Мелко', 'Глубоко'];

export const PoolPanel = (props: unknown) => {
  const { act, data } = useBackend<PoolPanelData>();
  const {
    connected,
    flow,
    flowRate,
    litres,
    capacity,
    depth,
    ice,
    temperature,
  } = data;
  if (!connected) {
    return (
      <Window width={380} height={90}>
        <Window.Content>
          <NoticeBox>Бассейн не найден</NoticeBox>
        </Window.Content>
      </Window>
    );
  }
  return (
    <Window width={380} height={ice > 0 ? 257 : 235}>
      <Window.Content>
        <Section title="Вода">
          <LabeledList>
            <LabeledList.Item label="Количество">
              <ProgressBar value={litres} minValue={0} maxValue={capacity}>
                {litres} / {capacity} л
              </ProgressBar>
            </LabeledList.Item>
            <LabeledList.Item label="Глубина">{DEPTHS[depth]}</LabeledList.Item>
            {ice > 0 && (
              <LabeledList.Item label="Лёд">{ice} % воды</LabeledList.Item>
            )}
            <LabeledList.Item label="Температура">
              {litres > 0 ? `${temperature} °C` : '—'}
            </LabeledList.Item>
          </LabeledList>
        </Section>
        <Section title="Трубы">
          <LabeledList>
            <LabeledList.Item label="Подача">
              <Button
                icon="tint"
                selected={flow === 'fill'}
                onClick={() =>
                  act('flow', { flow: flow === 'fill' ? 'off' : 'fill' })
                }
              >
                {flowRate} л/с
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Слив">
              <Button
                icon="tint-slash"
                selected={flow === 'drain'}
                onClick={() =>
                  act('flow', { flow: flow === 'drain' ? 'off' : 'drain' })
                }
              >
                {flowRate} л/с
              </Button>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
