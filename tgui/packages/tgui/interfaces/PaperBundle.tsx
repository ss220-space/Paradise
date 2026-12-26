import { useEffect } from 'react';
import { Box, Button, Image, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { useBackend, useLocalState } from '../backend';
import { Window } from '../layouts';
import { TEXTAREA_INPUT_HEIGHT } from './PaperSheet/constants';
import { canEdit } from './PaperSheet/helpers';
import { PrimaryView } from './PaperSheet/PrimaryView';
import type { PaperContext } from './PaperSheet/types';

type PaperBundleContext = PaperContext & {
  bundle_page: number;
  page_uid: string;
  bundle_total: number;
  is_photo: BooleanLike;
  photo_icon?: string;
  photo_scribble?: string;
};

export function PaperBundle(props) {
  const { act, data } = useBackend<PaperBundleContext>();
  const {
    paper_color,
    paper_name,
    held_item_details,
    bundle_page,
    page_uid,
    bundle_total,
    is_photo,
    photo_icon,
    photo_scribble,
  } = data;

  const writeMode = !is_photo && canEdit(held_item_details);
  const [inputFieldData, setInputFieldData] = useLocalState(
    'inputFieldData',
    {},
  );

  useEffect(() => {
    if (Object.keys(inputFieldData).length) {
      setInputFieldData({});
    }
  }, [bundle_page, writeMode]);

  return (
    <Window
      title={paper_name}
      theme="paper"
      width={420}
      height={500 + (writeMode ? TEXTAREA_INPUT_HEIGHT : 0) + 34}
    >
      <Window.Content backgroundColor={paper_color || '#ffffff'}>
        <Stack vertical fill>
          <Stack.Item>
            <Stack
              align="center"
              justify="space-between"
              p={0.5}
              backgroundColor="#2b2b2b"
            >
              <Stack.Item>
                <Button
                  icon="chevron-left"
                  disabled={bundle_page <= 1}
                  onClick={() => act('prev_page')}
                />
              </Stack.Item>
              <Stack.Item color="white">
                Страница {bundle_page} / {bundle_total}
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="eject"
                  tooltip="Вытащить лист"
                  mr={0.5}
                  onClick={() => act('remove_page')}
                />
                <Button
                  icon="chevron-right"
                  disabled={bundle_page >= bundle_total}
                  onClick={() => act('next_page')}
                />
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item grow position="relative">
            {is_photo ? (
              <Section fill scrollable>
                <Stack vertical fill align="center" justify="center" p={2}>
                  {!!photo_icon && (
                    <Stack.Item>
                      <Image
                        src={`data:image/png;base64,${photo_icon}`}
                        style={{
                          width: '240px',
                          height: '240px',
                          imageRendering: 'pixelated',
                        }}
                      />
                    </Stack.Item>
                  )}
                  {!!photo_scribble && (
                    <Stack.Item mt={1.5}>
                      <Box color="black" italic textAlign="center">
                        {photo_scribble}
                      </Box>
                    </Stack.Item>
                  )}
                </Stack>
              </Section>
            ) : (
              <PrimaryView key={page_uid} />
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
}
