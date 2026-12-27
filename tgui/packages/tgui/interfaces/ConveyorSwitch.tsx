import {
  Button,
  Flex,
  LabeledList,
  Section,
  Slider,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type ConveyorSwitchData = {
  slowFactor: number;
  minSpeed: number;
  maxSpeed: number;
  oneWay: string;
  position: number;
};

export const ConveyorSwitch = (props: unknown) => {
  const { act, data } = useBackend<ConveyorSwitchData>();
  const { slowFactor, minSpeed, maxSpeed, oneWay, position } = data;

  return (
    <Window width={350} height={150}>
      <Window.Content>
        <Section>
          <LabeledList>
            <LabeledList.Item label="Положение рычага">
              {position > 0 ? 'вперёд' : position < 0 ? 'назад' : 'нейтральное'}
            </LabeledList.Item>
            <LabeledList.Item label="Разрешить реверс">
              <Button.Checkbox
                // content="allow reverse"
                checked={!oneWay}
                onClick={() => act('toggleOneWay')}
              />
            </LabeledList.Item>

            <LabeledList.Item label="Задержка шага">
              <Flex>
                <Flex.Item mx="1px">
                  {' '}
                  <Button
                    icon="angle-double-left"
                    onClick={() =>
                      act('slowFactor', { value: slowFactor - 0.5 })
                    }
                  />{' '}
                </Flex.Item>
                <Flex.Item mx="1px">
                  {' '}
                  <Button
                    icon="angle-left"
                    onClick={() =>
                      act('slowFactor', { value: slowFactor - 0.1 })
                    }
                  />{' '}
                </Flex.Item>
                <Flex.Item>
                  <Slider
                    width="100px"
                    mx="1px"
                    value={slowFactor}
                    fillValue={slowFactor}
                    minValue={minSpeed}
                    maxValue={maxSpeed}
                    step={0.1}
                    stepPixelSize={2}
                    format={(value) => `${value} с`}
                    onChange={(e, value) => act('slowFactor', { value: value })}
                  />
                </Flex.Item>
                <Flex.Item mx="1px">
                  {' '}
                  <Button
                    icon="angle-right"
                    onClick={() =>
                      act('slowFactor', { value: slowFactor + 0.1 })
                    }
                  />{' '}
                </Flex.Item>
                <Flex.Item mx="1px">
                  {' '}
                  <Button
                    icon="angle-double-right"
                    onClick={() =>
                      act('slowFactor', { value: slowFactor + 0.5 })
                    }
                  />{' '}
                </Flex.Item>
              </Flex>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
