import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  DmIcon,
  Input,
  LabeledList,
  Section,
  Slider,
  Stack,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type CrayonData = {
  drawtype: string;
  colour: string;
  can_change_colour: boolean | number;
  is_mime: boolean | number;
  spray_mode: string;
  spray_text: string;
  text_index: number;
  rotation: number;
  scale: number;
  graffiti_list: string[];
  rune_list: string[];
  valid_letters: string[];
};

const TintedIcon = (props: { state: string; color: string; size?: number }) => {
  const { state, color, size = 32 } = props;
  const offset = size + 16;
  return (
    <Box
      width={`${size}px`}
      height={`${size}px`}
      style={{ overflow: 'hidden', position: 'relative', lineHeight: 0 }}
    >
      <Box
        style={{
          position: 'relative',
          left: `-${offset}px`,
          filter: `drop-shadow(${offset}px 0 0 ${color})`,
          imageRendering: 'pixelated',
        }}
      >
        <DmIcon
          icon="icons/effects/crayondecal.dmi"
          icon_state={state}
          width={`${size}px`}
          height={`${size}px`}
        />
      </Box>
    </Box>
  );
};

export const Crayon = () => {
  const { act, data } = useBackend<CrayonData>();
  const {
    drawtype,
    colour,
    can_change_colour,
    is_mime,
    spray_mode,
    spray_text = '',
    text_index = 1,
    rotation = 0,
    scale = 1,
    graffiti_list = [],
    rune_list = [],
    valid_letters = [],
  } = data;

  const [draftText, setDraftText] = useState(spray_text);
  useEffect(() => setDraftText(spray_text), [spray_text]);

  const canChangeColor = Boolean(can_change_colour || is_mime);
  const isTextSynced = spray_mode === 'text' && draftText === spray_text;

  return (
    <Window width={420} height={580}>
      <Window.Content scrollable>
        <Stack vertical>
          <Stack.Item>
            <Section
              title="Настройки мелка"
              buttons={
                <Button
                  icon="undo"
                  disabled={rotation === 0 && scale === 1}
                  onClick={() => {
                    act('set_rotation', { rotation: 0 });
                    act('set_scale', { scale: 1 });
                  }}
                >
                  Сброс
                </Button>
              }
            >
              <LabeledList>
                <LabeledList.Item label="Поворот">
                  <Slider
                    minValue={-180}
                    maxValue={180}
                    step={5}
                    value={rotation}
                    unit="°"
                    onChange={(_, v) => act('set_rotation', { rotation: v })}
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Масштаб">
                  <Slider
                    minValue={0.5}
                    maxValue={2}
                    step={0.25}
                    value={scale}
                    unit="x"
                    onChange={(_, v) =>
                      act('set_scale', { scale: Math.round(v * 4) / 4 })
                    }
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Текст">
                  <Stack>
                    <Stack.Item grow>
                      <Input
                        fluid
                        value={draftText}
                        maxLength={64}
                        placeholder="Введите текст..."
                        onChange={(v) => setDraftText(v)}
                        onEnter={() => {
                          act('set_mode', { mode: 'text' });
                          act('set_text', { text: draftText });
                        }}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="check"
                        selected={isTextSynced}
                        color={isTextSynced ? 'good' : undefined}
                        onClick={() => {
                          act('set_mode', { mode: 'text' });
                          act('set_text', { text: draftText });
                        }}
                      >
                        {isTextSynced ? `Буква #${text_index}` : 'Применить'}
                      </Button>
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                {canChangeColor && (
                  <LabeledList.Item label="Цвет">
                    <Button icon="palette" onClick={() => act('change_color')}>
                      {Boolean(is_mime) ? 'Белый / Чёрный' : 'Выбрать цвет'}
                    </Button>
                  </LabeledList.Item>
                )}
              </LabeledList>
            </Section>
          </Stack.Item>

          {[
            {
              title: 'Руны',
              items: rune_list,
              rnd: 'random_rune',
              mode: 'rune',
            },
            {
              title: 'Буквы',
              items: valid_letters,
              rnd: 'random_letter',
              mode: 'letters',
            },
            {
              title: 'Граффити',
              items: graffiti_list,
              rnd: 'random_graffiti',
              mode: 'graffiti',
            },
          ].map((group) => (
            <Stack.Item key={group.title}>
              <Section
                title={group.title}
                buttons={
                  <Button icon="random" onClick={() => act(group.rnd)}>
                    Случайно
                  </Button>
                }
              >
                <Stack wrap justify="center">
                  {group.items.map((state) => (
                    <Stack.Item key={state}>
                      <Button
                        tooltip={state}
                        selected={spray_mode !== 'text' && drawtype === state}
                        p={0.4}
                        onClick={() => {
                          act('set_mode', { mode: group.mode });
                          act('select_drawtype', { drawtype: state });
                        }}
                      >
                        <TintedIcon state={state} color={colour} />
                      </Button>
                    </Stack.Item>
                  ))}
                </Stack>
              </Section>
            </Stack.Item>
          ))}
        </Stack>
      </Window.Content>
    </Window>
  );
};
