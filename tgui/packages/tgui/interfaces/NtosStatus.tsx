import { NtosWindow } from '../layouts';
import { pda_status_display as StatusDisplayControls } from './PDA/pda_status_display';

export const NtosStatus = () => {
  return (
    <NtosWindow width={400} height={350}>
      <NtosWindow.Content>
        <StatusDisplayControls />
      </NtosWindow.Content>
    </NtosWindow>
  );
};
