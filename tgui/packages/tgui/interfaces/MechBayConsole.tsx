import {
  AnimatedNumber,
  Button,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type MechBayConsoleData = {
  recharge_port: Port;
};

type Port = {
  mech: Mech;
};

type Mech = {
  name: string;
  cell: Cell;
  health: number;
  maxhealth: number;
};

type Cell = {
  charge: number;
  maxcharge: number;
};

export const MechBayConsole = (props: unknown) => {
  const { act, data } = useBackend<MechBayConsoleData>();
  const { recharge_port } = data;
  const mech = recharge_port?.mech;
  const cell = mech?.cell;
  const name = mech?.name;
  return (
    <Window width={400} height={150}>
      <Window.Content>
        <Section
          title={!name ? 'Состояние экзоскелета' : `Состояние: ${name}`}
          textAlign="center"
          buttons={
            <Button icon="sync" onClick={() => act('reconnect')}>
              Связать
            </Button>
          }
        >
          <LabeledList>
            <LabeledList.Item label="Целостность">
              {(!recharge_port && (
                <NoticeBox>
                  Порт питания не обнаружен. Повторите подключение.
                </NoticeBox>
              )) ||
                (!mech && <NoticeBox>Экзоскелет не обнаружен.</NoticeBox>) || (
                  <ProgressBar
                    value={mech.health / mech.maxhealth}
                    ranges={{
                      good: [0.7, Infinity],
                      average: [0.3, 0.7],
                      bad: [-Infinity, 0.3],
                    }}
                  />
                )}
            </LabeledList.Item>
            <LabeledList.Item label="Заряд">
              {(!recharge_port && (
                <NoticeBox>
                  Порт питания не обнаружен. Повторите подключение.
                </NoticeBox>
              )) ||
                (!mech && <NoticeBox>Экзоскелет не обнаружен.</NoticeBox>) ||
                (!cell && <NoticeBox>Батарея не установлена.</NoticeBox>) || (
                  <ProgressBar
                    value={cell.charge / cell.maxcharge}
                    ranges={{
                      good: [0.7, Infinity],
                      average: [0.3, 0.7],
                      bad: [-Infinity, 0.3],
                    }}
                  >
                    <AnimatedNumber value={cell.charge} />
                    {` / ${cell.maxcharge}`}
                  </ProgressBar>
                )}
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
