import { NtosWindow } from '../layouts';
import { pda_supplyrecords as Content } from './PDA/pda_supplyrecords';

export const NtosSupplyJournal = () => (
  <NtosWindow width={450} height={500}>
    <NtosWindow.Content scrollable>
      <Content />
    </NtosWindow.Content>
  </NtosWindow>
);
