import { NtosWindow } from '../layouts';
import { pda_signaler as SignalerContent } from './PDA/pda_signaler';

export const NtosSignaler = () => {
  return (
    <NtosWindow width={400} height={300}>
      <NtosWindow.Content>
        <SignalerContent />
      </NtosWindow.Content>
    </NtosWindow>
  );
};
