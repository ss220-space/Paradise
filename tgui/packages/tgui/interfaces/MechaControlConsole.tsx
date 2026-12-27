import {
  Button,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type MechaControlData = {
  beacons: Beakon[];
};

type Beakon = {
  name: string;
  uid: string;
  maxHealth: number;
  health: number;
  cell: boolean;
  cellMaxCharge: number;
  cellCharge: number;
  airtank: number;
  pilot: string;
  location: string;
  active_left: string;
  active_right: string;
  cargoMax: number;
  cargoUsed: number;
};

export const MechaControlConsole = (props: unknown) => {
  const { act, data } = useBackend<MechaControlData>();
  const { beacons } = data;

  return (
    <Window width={420} height={500}>
      <Window.Content scrollable>
        {(beacons.length &&
          beacons.map((beacon) => (
            <Section
              key={beacon.name}
              title={beacon.name}
              buttons={
                <>
                  <Button
                    icon="comment"
                    onClick={() => act('send_message', { mt: beacon.uid })}
                  >
                    Сообщение
                  </Button>
                  <Button.Confirm
                    color="red"
                    icon="bomb"
                    onClick={() => act('shock', { mt: beacon.uid })}
                  >
                    ЭМИ
                  </Button.Confirm>
                </>
              }
            >
              <LabeledList>
                <LabeledList.Item label="Целостность">
                  <ProgressBar
                    ranges={{
                      good: [beacon.maxHealth * 0.75, Infinity],
                      average: [
                        beacon.maxHealth * 0.5,
                        beacon.maxHealth * 0.75,
                      ],
                      bad: [-Infinity, beacon.maxHealth * 0.5],
                    }}
                    value={beacon.health}
                    maxValue={beacon.maxHealth}
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Заряд батареи">
                  {(beacon.cell && (
                    <ProgressBar
                      ranges={{
                        good: [beacon.cellMaxCharge * 0.75, Infinity],
                        average: [
                          beacon.cellMaxCharge * 0.5,
                          beacon.cellMaxCharge * 0.75,
                        ],
                        bad: [-Infinity, beacon.cellMaxCharge * 0.5],
                      }}
                      value={beacon.cellCharge}
                      maxValue={beacon.cellMaxCharge}
                    />
                  )) || <NoticeBox>Батарея не установлена</NoticeBox>}
                </LabeledList.Item>
                <LabeledList.Item label="Давление в баллоне">
                  {beacon.airtank} кПа
                </LabeledList.Item>
                <LabeledList.Item label="Пилот">
                  {beacon.pilot || 'Нет пилота'}
                </LabeledList.Item>
                <LabeledList.Item label="Местоположение">
                  {beacon.location || 'Неизвестно'}
                </LabeledList.Item>
                <LabeledList.Item label="Активное оборудование">
                  Левая рука: {beacon.active_left || 'Нет'}
                  <br />
                  Правая рука: {beacon.active_right || 'Нет'}
                </LabeledList.Item>
                {(beacon.cargoMax && (
                  <LabeledList.Item label="Грузовой отсек">
                    <ProgressBar
                      ranges={{
                        bad: [beacon.cargoMax * 0.75, Infinity],
                        average: [
                          beacon.cargoMax * 0.5,
                          beacon.cargoMax * 0.75,
                        ],
                        good: [-Infinity, beacon.cargoMax * 0.5],
                      }}
                      value={beacon.cargoUsed}
                      maxValue={beacon.cargoMax}
                    />
                  </LabeledList.Item>
                )) ||
                  null}
              </LabeledList>
            </Section>
          ))) || <NoticeBox>Маяки экзоскелетов не обнаружены.</NoticeBox>}
      </Window.Content>
    </Window>
  );
};
