import {
  Button,
  LabeledList,
  NoticeBox,
  NumberInput,
  Section,
} from 'tgui-core/components';
import { formatPower } from 'tgui-core/format';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type BluespaceTapData = {
  desiredPower: number;
  miningPower: number;
  stabilizerPower: number;
  availablePower: number;
  points: number;
  totalPoints: number;
  autoShutdown: boolean;
  stabilizers: boolean;
  stabilizerPriority: boolean;
  emagged: boolean;
  dirty: boolean;
  portaling: boolean;
  product: { key: number; name: string; price: number }[];
};

const megawatt = 1_000_000;

export const BluespaceTap = () => {
  const { act, data } = useBackend<BluespaceTapData>();
  const { desiredPower, miningPower, stabilizerPower, emagged } = data;

  return (
    <Window width={590} height={470} title="Блюспейс-сборщик">
      <Window.Content scrollable>
        {!!data.portaling && (
          <NoticeBox danger>Открыты враждебные порталы.</NoticeBox>
        )}
        {!!emagged && (
          <NoticeBox danger>
            Защита отключена. Сборщик использует всю доступную мощность.
          </NoticeBox>
        )}
        {!!data.dirty && (
          <NoticeBox>Добыча приостановлена. Вымойте сборщик.</NoticeBox>
        )}
        <Section title="Питание">
          <LabeledList>
            <LabeledList.Item label="Заданная мощность">
              <NumberInput
                width="8em"
                value={desiredPower / megawatt}
                unit=" МВт"
                minValue={0}
                maxValue={Number.MAX_SAFE_INTEGER / megawatt}
                step={desiredPower >= megawatt ? 1 : 0.05}
                disabled={!!emagged}
                onChange={(value) =>
                  act('set', {
                    power: Math.round(value * megawatt),
                  })
                }
              />
              <Button
                ml={1}
                disabled={!!emagged || !desiredPower}
                onClick={() => act('set', { power: 0 })}
              >
                Остановить
              </Button>
            </LabeledList.Item>
            <LabeledList.Item label="Добыча">
              {formatPower(miningPower)}
            </LabeledList.Item>
            <LabeledList.Item label="Стабилизаторы">
              {formatPower(stabilizerPower)}
            </LabeledList.Item>
            <LabeledList.Item label="Резерв сети">
              {formatPower(data.availablePower)}
            </LabeledList.Item>
          </LabeledList>
          <Button.Checkbox
            mt={1}
            checked={!!data.autoShutdown && !emagged}
            disabled={!!emagged}
            onClick={() => act('auto_shutdown')}
          >
            Автоотключение
          </Button.Checkbox>
          <Button.Checkbox
            checked={!!data.stabilizers && !emagged}
            disabled={!!emagged}
            onClick={() => act('stabilizers')}
          >
            Стабилизаторы
          </Button.Checkbox>
          <Button.Checkbox
            checked={
              !!data.stabilizerPriority && !!data.stabilizers && !emagged
            }
            disabled={!!emagged || !data.stabilizers}
            onClick={() => act('stabilizer_priority')}
          >
            Приоритет стабилизаторов
          </Button.Checkbox>
        </Section>
        <Section title="Добыча">
          <LabeledList>
            <LabeledList.Item label="Доступно очков">
              {Math.floor(data.points)}
            </LabeledList.Item>
            <LabeledList.Item label="Добыто за смену">
              {Math.floor(data.totalPoints)}
            </LabeledList.Item>
            {data.product.map((product) => (
              <LabeledList.Item key={product.key} label={product.name}>
                <Button
                  icon="cart-shopping"
                  disabled={data.points < product.price}
                  onClick={() => act('vend', { target: product.key })}
                >
                  {product.price}
                </Button>
              </LabeledList.Item>
            ))}
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
