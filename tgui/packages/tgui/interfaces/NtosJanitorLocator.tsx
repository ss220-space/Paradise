import { NtosWindow } from '../layouts';
import { pda_janitor as Content } from './PDA/pda_janitor';

export const NtosJanitorLocator = () => (
  <NtosWindow width={450} height={500}>
    <NtosWindow.Content scrollable>
      <Content />
    </NtosWindow.Content>
  </NtosWindow>
);
