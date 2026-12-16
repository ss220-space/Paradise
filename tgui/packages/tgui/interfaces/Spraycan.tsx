import { useEffect, useRef, useState } from 'react';
import {
  Box,
  Button,
  DmIcon,
  Input,
  LabeledList,
  NumberInput,
  Section,
  Slider,
  Stack,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

const PRESET_COLORS = [
  { name: 'Красный', hex: '#d93838' },
  { name: 'Оранжевый', hex: '#e08a3c' },
  { name: 'Жёлтый', hex: '#e0d44c' },
  { name: 'Зелёный', hex: '#3cb35a' },
  { name: 'Голубой', hex: '#47b5d9' },
  { name: 'Синий', hex: '#4a6cd9' },
  { name: 'Фиолетовый', hex: '#a64dd9' },
  { name: 'Розовый', hex: '#e06ca6' },
  { name: 'Белый', hex: '#f0f0f0' },
  { name: 'Чёрный', hex: '#282828' },
];

const QUICK_ANGLES = [-45, 0, 45, 90];
const QUICK_SCALES = [0.5, 0.75, 1, 1.25, 1.5, 2];

type SprayMode = 'text' | 'letters' | 'graffiti' | 'rune';
type OutlineMode = 'dark' | 'light' | 'none' | 'custom';

type SpraycanData = {
  capped: boolean;
  colour: string;
  uses: number;
  max_uses: number;
  spray_mode: SprayMode;
  spray_text: string;
  spray_font: string;
  text_index: number;
  loop_text: boolean;
  drawtype: string;
  rotation: number;
  scale: number;
  font_list: Record<string, string>;
  graffiti_list: string[];
  rune_list: string[];
  valid_letters: string[];
  outline_mode: OutlineMode;
  outline_color: string;
  resolved_outline_color: string | null;
};

const getNextDrawableChar = (
  chars: string[],
  currentIndex: number,
  loop: boolean,
): string | null => {
  if (!chars.length) {
    return null;
  }
  const total = chars.length;
  for (let step = 1; step <= total; step++) {
    let idx = currentIndex - 1 + step;
    if (idx >= total) {
      if (!loop) {
        return null;
      }
      idx = idx % total;
    }
    if (chars[idx] !== ' ') {
      return chars[idx];
    }
  }
  return null;
};

type TintedDecalIconProps = {
  iconState: string;
  color: string;
  outlineColor: string | null;
  size: number;
};

const TintedDecalIcon = (props: TintedDecalIconProps) => {
  const { iconState, color, outlineColor, size } = props;
  const offset = size + 16;

  const outlineFilter = outlineColor
    ? [
        `drop-shadow(-2px 0 0 ${outlineColor})`,
        `drop-shadow(2px 0 0 ${outlineColor})`,
        `drop-shadow(0 -2px 0 ${outlineColor})`,
        `drop-shadow(0 2px 0 ${outlineColor})`,
      ].join(' ')
    : 'none';

  return (
    <Box
      width={`${size}px`}
      height={`${size}px`}
      style={{
        position: 'relative',
        lineHeight: 0,
        filter: outlineFilter,
      }}
    >
      <Box
        width={`${size}px`}
        height={`${size}px`}
        style={{
          overflow: 'hidden',
          position: 'relative',
        }}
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
            icon_state={iconState}
            width={`${size}px`}
            height={`${size}px`}
          />
        </Box>
        <Box
          position="absolute"
          top={0}
          left={0}
          style={{
            mixBlendMode: 'multiply',
            imageRendering: 'pixelated',
          }}
        >
          <DmIcon
            icon="icons/effects/crayondecal.dmi"
            icon_state={iconState}
            width={`${size}px`}
            height={`${size}px`}
          />
        </Box>
      </Box>
    </Box>
  );
};

type DecalGridPickerProps = {
  randomLabel: string;
  onRandom: () => void;
  items: string[];
  selectedItem: string;
  onSelect: (state: string) => void;
  formatTooltip?: (state: string) => string;
};

const DecalGridPicker = (props: DecalGridPickerProps) => {
  const {
    randomLabel,
    onRandom,
    items,
    selectedItem,
    onSelect,
    formatTooltip = (s) => s,
  } = props;

  return (
    <Stack vertical>
      <Stack.Item>
        <Button fluid icon="random" onClick={onRandom}>
          {randomLabel}
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Stack wrap justify="center">
          {items.map((state) => (
            <Stack.Item key={state}>
              <Button
                tooltip={formatTooltip(state)}
                selected={selectedItem === state}
                p={0.5}
                onClick={() => onSelect(state)}
              >
                <DmIcon
                  icon="icons/effects/crayondecal.dmi"
                  icon_state={state}
                  width="32px"
                  height="32px"
                />
              </Button>
            </Stack.Item>
          ))}
        </Stack>
      </Stack.Item>
    </Stack>
  );
};

type PixelTextPreviewProps = {
  char: string;
  font: string;
  color: string;
  outlineColor: string | null;
  rotation: number;
  scale: number;
};

const PixelTextPreview = (props: PixelTextPreviewProps) => {
  const { char, font, color, outlineColor, rotation, scale } = props;
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  const renderedSize = Math.max(8, Math.round(15 * scale));
  const boxSize = Math.max(32, Math.round(40 * scale));
  const displaySize = Math.round(boxSize * 3);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) {
      return;
    }
    const ctx = canvas.getContext('2d');
    if (!ctx) {
      return;
    }

    ctx.clearRect(0, 0, boxSize, boxSize);
    ctx.imageSmoothingEnabled = false;

    const resolvedFont =
      !font || font === 'Small Fonts'
        ? `${renderedSize}px "Small Fonts", "Courier New", monospace`
        : `${renderedSize}px "${font}", sans-serif`;

    ctx.font = resolvedFont;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';

    const cx = Math.floor(boxSize / 2);
    const cy = Math.floor(boxSize / 2) + 1;

    if (outlineColor) {
      ctx.fillStyle = outlineColor;
      ctx.fillText(char, cx - 1, cy);
      ctx.fillText(char, cx + 1, cy);
      ctx.fillText(char, cx, cy - 1);
      ctx.fillText(char, cx, cy + 1);
      ctx.fillText(char, cx - 1, cy - 1);
      ctx.fillText(char, cx + 1, cy - 1);
      ctx.fillText(char, cx - 1, cy + 1);
      ctx.fillText(char, cx + 1, cy + 1);
    }

    ctx.fillStyle = color;
    ctx.fillText(char, cx, cy);
  }, [char, font, color, outlineColor, renderedSize, boxSize]);

  return (
    <canvas
      ref={canvasRef}
      width={boxSize}
      height={boxSize}
      style={{
        position: 'absolute',
        top: '50%',
        left: '50%',
        width: `${displaySize}px`,
        height: `${displaySize}px`,
        marginLeft: `-${Math.round(displaySize / 2)}px`,
        marginTop: `-${Math.round(displaySize / 2)}px`,
        imageRendering: 'pixelated',
        transformOrigin: 'center center',
        transform: `rotate(${rotation}deg)`,
        pointerEvents: 'none',
      }}
    />
  );
};

export const Spraycan = () => {
  const { act, data } = useBackend<SpraycanData>();
  const {
    capped,
    resolved_outline_color,
    colour,
    uses,
    max_uses,
    spray_mode,
    spray_text,
    spray_font,
    text_index,
    loop_text,
    drawtype,
    rotation,
    scale,
    font_list = {},
    graffiti_list = [],
    rune_list = [],
    valid_letters = [],
    outline_mode = 'none',
    outline_color = '#111111',
  } = data;

  const [draftText, setDraftText] = useState(spray_text);

  useEffect(() => {
    setDraftText(spray_text);
  }, [spray_text]);

  const textChars = Array.from(spray_text);
  const currentChar =
    textChars.length > 0 && text_index >= 1 && text_index <= textChars.length
      ? textChars[text_index - 1]
      : '';

  const nextChar =
    spray_mode === 'text'
      ? getNextDrawableChar(textChars, text_index, loop_text)
      : null;

  const resolvedOutlineColor =
    outline_mode === 'none' ? null : (resolved_outline_color ?? null);

  return (
    <Window width={540} height={650}>
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Section
              title="Управление баллончиком"
              buttons={
                <Stack>
                  <Stack.Item>
                    <Box color="label" px={1} py={0.3}>
                      Краска: {uses} / {max_uses}
                    </Box>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon={capped ? 'lock' : 'lock-open'}
                      color={capped ? 'bad' : 'good'}
                      onClick={() => act('toggle_cap')}
                    >
                      {capped ? 'Колпачок надет' : 'Колпачок снят'}
                    </Button>
                  </Stack.Item>
                </Stack>
              }
            >
              <LabeledList>
                <LabeledList.Item label="Цвет краски">
                  <Stack align="center" wrap>
                    {PRESET_COLORS.map((preset) => (
                      <Stack.Item key={preset.hex}>
                        <Button
                          tooltip={preset.name}
                          selected={
                            colour.toLowerCase() === preset.hex.toLowerCase()
                          }
                          p={0.3}
                          onClick={() =>
                            act('set_color', { color: preset.hex })
                          }
                        >
                          <Box
                            width="16px"
                            height="16px"
                            backgroundColor={preset.hex}
                          />
                        </Button>
                      </Stack.Item>
                    ))}
                    <Stack.Item>
                      <Button
                        icon="palette"
                        onClick={() => act('custom_color')}
                      >
                        Свой...
                      </Button>
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
              </LabeledList>
            </Section>
          </Stack.Item>

          <Stack.Item>
            <Section
              title="Трансформация и предпросмотр"
              buttons={
                <Button
                  icon="undo"
                  tooltip="Сбросить поворот (0°) и масштаб (1x)"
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
              <Stack align="center">
                <Stack.Item grow>
                  <LabeledList>
                    <LabeledList.Item label="Поворот">
                      <Stack align="center">
                        <Stack.Item grow>
                          <Slider
                            minValue={-180}
                            maxValue={180}
                            step={5}
                            stepPixelSize={2}
                            value={rotation}
                            unit="°"
                            onChange={(_, value) =>
                              act('set_rotation', { rotation: value })
                            }
                          />
                        </Stack.Item>
                        {QUICK_ANGLES.map((angle) => (
                          <Stack.Item key={angle}>
                            <Button
                              selected={rotation === angle}
                              onClick={() =>
                                act('set_rotation', { rotation: angle })
                              }
                            >
                              {angle > 0 ? `+${angle}°` : `${angle}°`}
                            </Button>
                          </Stack.Item>
                        ))}
                      </Stack>
                    </LabeledList.Item>
                    <LabeledList.Item label="Масштаб">
                      <Stack align="center">
                        <Stack.Item grow>
                          <Slider
                            minValue={0.5}
                            maxValue={2}
                            step={0.25}
                            stepPixelSize={18}
                            value={scale}
                            unit="x"
                            onChange={(_, value) =>
                              act('set_scale', {
                                scale: Math.round(value * 4) / 4,
                              })
                            }
                          />
                        </Stack.Item>
                        {QUICK_SCALES.map((s) => (
                          <Stack.Item key={s}>
                            <Button
                              selected={scale === s}
                              onClick={() => act('set_scale', { scale: s })}
                            >
                              {s}x
                            </Button>
                          </Stack.Item>
                        ))}
                      </Stack>
                    </LabeledList.Item>
                    <LabeledList.Item label="Обводка">
                      <Stack align="center" wrap>
                        <Stack.Item>
                          <Button
                            selected={outline_mode === 'dark'}
                            onClick={() =>
                              act('set_outline_mode', { mode: 'dark' })
                            }
                          >
                            Тёмная
                          </Button>
                        </Stack.Item>
                        <Stack.Item>
                          <Button
                            selected={outline_mode === 'light'}
                            onClick={() =>
                              act('set_outline_mode', { mode: 'light' })
                            }
                          >
                            Светлая
                          </Button>
                        </Stack.Item>
                        <Stack.Item>
                          <Button
                            selected={outline_mode === 'none'}
                            onClick={() =>
                              act('set_outline_mode', { mode: 'none' })
                            }
                          >
                            Без обводки
                          </Button>
                        </Stack.Item>
                        <Stack.Item>
                          <Button
                            icon="palette"
                            selected={outline_mode === 'custom'}
                            onClick={() =>
                              act('set_outline_mode', { mode: 'custom' })
                            }
                          >
                            Цвет...
                          </Button>
                        </Stack.Item>
                      </Stack>
                    </LabeledList.Item>
                  </LabeledList>
                </Stack.Item>

                <Stack.Item>
                  <Box
                    width="96px"
                    height="96px"
                    backgroundColor="#3b3b3b"
                    position="relative"
                    style={{
                      border: '1px solid #666',
                      overflow: 'hidden',
                    }}
                  >
                    {spray_mode === 'text' ? (
                      currentChar && currentChar !== ' ' ? (
                        <PixelTextPreview
                          char={currentChar}
                          font={spray_font}
                          color={colour}
                          outlineColor={resolvedOutlineColor}
                          rotation={rotation}
                          scale={scale}
                        />
                      ) : (
                        <Box
                          color="label"
                          fontSize="11px"
                          textAlign="center"
                          mt="40px"
                        >
                          Пусто
                        </Box>
                      )
                    ) : (
                      <Box
                        position="absolute"
                        top="50%"
                        left="50%"
                        width="64px"
                        height="64px"
                        style={{
                          marginLeft: '-32px',
                          marginTop: '-32px',
                          lineHeight: 0,
                          transformOrigin: 'center center',
                          transform: `rotate(${rotation}deg) scale(${scale})`,
                        }}
                      >
                        <TintedDecalIcon
                          iconState={drawtype || 'amyjon'}
                          color={colour}
                          outlineColor={resolvedOutlineColor}
                          size={64}
                        />
                      </Box>
                    )}

                    {nextChar && (
                      <Box
                        position="absolute"
                        bottom="2px"
                        right="4px"
                        px={0.5}
                        backgroundColor="rgba(0, 0, 0, 0.65)"
                        color="label"
                        fontSize="10px"
                        style={{
                          borderRadius: '2px',
                          pointerEvents: 'none',
                        }}
                      >
                        → {nextChar}
                      </Box>
                    )}
                  </Box>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>

          <Stack.Item grow>
            <Section
              fill
              scrollable
              title="Режим"
              buttons={
                <Stack>
                  <Stack.Item>
                    <Button
                      icon="font"
                      selected={spray_mode === 'text'}
                      onClick={() => act('set_mode', { mode: 'text' })}
                    >
                      Текст (UTF-8)
                    </Button>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="th"
                      selected={spray_mode === 'letters'}
                      onClick={() => act('set_mode', { mode: 'letters' })}
                    >
                      Символы
                    </Button>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="spray-can"
                      selected={spray_mode === 'graffiti'}
                      onClick={() => act('set_mode', { mode: 'graffiti' })}
                    >
                      Граффити
                    </Button>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="star"
                      selected={spray_mode === 'rune'}
                      onClick={() => act('set_mode', { mode: 'rune' })}
                    >
                      Руны
                    </Button>
                  </Stack.Item>
                </Stack>
              }
            >
              {spray_mode === 'text' && (
                <Stack vertical>
                  <Stack.Item>
                    <Box color="label" mb={0.5}>
                      Кириллица, латиница, цифры и знаки. Каждый клик ставит
                      выделенный символ и сдвигает указатель:
                    </Box>
                    <Stack>
                      <Stack.Item grow>
                        <Input
                          fluid
                          value={draftText}
                          maxLength={64}
                          placeholder="Например: ПРИВЕТ СБ!"
                          onChange={(value) => setDraftText(value)}
                          onEnter={() => act('set_text', { text: draftText })}
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="check"
                          color="good"
                          onClick={() => act('set_text', { text: draftText })}
                        >
                          Применить
                        </Button>
                      </Stack.Item>
                    </Stack>
                  </Stack.Item>

                  <Stack.Item>
                    <Stack align="center" wrap>
                      <Stack.Item>
                        <Box color="label">Шрифт:</Box>
                      </Stack.Item>
                      {Object.entries(font_list).map(([label, family]) => (
                        <Stack.Item key={family}>
                          <Button
                            selected={spray_font === family}
                            onClick={() => act('set_font', { font: family })}
                          >
                            <span style={{ fontFamily: family }}>{label}</span>
                          </Button>
                        </Stack.Item>
                      ))}
                    </Stack>
                  </Stack.Item>

                  <Stack.Item>
                    <Stack align="center" wrap>
                      <Stack.Item>
                        <Button
                          icon="step-backward"
                          tooltip="В начало"
                          onClick={() => act('set_index', { index: 1 })}
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="arrow-left"
                          tooltip="Предыдущий символ"
                          disabled={text_index <= 1}
                          onClick={() =>
                            act('set_index', { index: text_index - 1 })
                          }
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <NumberInput
                          minValue={1}
                          maxValue={Math.max(1, textChars.length)}
                          value={text_index}
                          step={1}
                          width="42px"
                          onChange={(value) =>
                            act('set_index', { index: value })
                          }
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="arrow-right"
                          tooltip="Следующий символ"
                          disabled={text_index >= textChars.length}
                          onClick={() =>
                            act('set_index', { index: text_index + 1 })
                          }
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button.Checkbox
                          checked={loop_text}
                          onClick={() => act('toggle_loop')}
                        >
                          По кругу
                        </Button.Checkbox>
                      </Stack.Item>
                    </Stack>
                  </Stack.Item>

                  <Stack.Item>
                    <Stack wrap>
                      {textChars.map((ch, idx) => {
                        const pos = idx + 1;
                        const isCurrent = pos === text_index;
                        return (
                          <Stack.Item key={pos}>
                            <Button
                              selected={isCurrent}
                              color={isCurrent ? 'good' : undefined}
                              onClick={() => act('set_index', { index: pos })}
                            >
                              {ch === ' ' ? '_' : ch}
                            </Button>
                          </Stack.Item>
                        );
                      })}
                    </Stack>
                  </Stack.Item>
                </Stack>
              )}

              {spray_mode === 'letters' && (
                <DecalGridPicker
                  randomLabel="Случайный символ"
                  onRandom={() => act('random_letter')}
                  items={valid_letters}
                  selectedItem={drawtype}
                  formatTooltip={(s) => s.toUpperCase()}
                  onSelect={(state) =>
                    act('select_drawtype', { drawtype: state })
                  }
                />
              )}

              {spray_mode === 'graffiti' && (
                <DecalGridPicker
                  randomLabel="Случайное граффити"
                  onRandom={() => act('random_graffiti')}
                  items={graffiti_list}
                  selectedItem={drawtype}
                  onSelect={(state) =>
                    act('select_drawtype', { drawtype: state })
                  }
                />
              )}

              {spray_mode === 'rune' && (
                <DecalGridPicker
                  randomLabel="Случайная руна"
                  onRandom={() => act('random_rune')}
                  items={rune_list}
                  selectedItem={drawtype}
                  onSelect={(state) =>
                    act('select_drawtype', { drawtype: state })
                  }
                />
              )}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
