import { Button, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  AtmosHandbookContent,
  atmosHandbookHooks,
} from './common/AtmosHandbook';
import type { Gasmix } from './common/GasmixParser';
import { GasmixParser } from './common/GasmixParser';

export type GasAnalyzerData = {
  gasmixes: Gasmix[] | null;
  autoUpdating: BooleanLike;
};

export const GasAnalyzerContent = () => {
  const { data, act } = useBackend<GasAnalyzerData>();
  const { gasmixes, autoUpdating } = data;
  const [setActiveGasId, setActiveReactionId] = atmosHandbookHooks();
  return (
    <Stack vertical fill>
      <Stack.Item>
        <Button
          icon={autoUpdating ? 'unlock' : 'lock'}
          onClick={() => act('autoscantoggle')}
          tooltip={
            autoUpdating ? 'Auto-Update Enabled' : 'Auto-Update Disabled'
          }
          fluid
          align="right"
          textAlign="center"
          selected={autoUpdating}
        />
      </Stack.Item>
      <Stack.Item>
        {gasmixes?.map((gasmix) => (
          <Section title={gasmix.name} key={gasmix.reference}>
            <GasmixParser
              gasmix={gasmix}
              gasesOnClick={setActiveGasId}
              reactionOnClick={setActiveReactionId}
            />
          </Section>
        ))}
      </Stack.Item>
      <Stack.Item grow>
        <AtmosHandbookContent />
      </Stack.Item>
    </Stack>
  );
};

export const GasAnalyzer = () => {
  return (
    <Window width={520} height={560}>
      <Window.Content>
        <GasAnalyzerContent />
      </Window.Content>
    </Window>
  );
};
