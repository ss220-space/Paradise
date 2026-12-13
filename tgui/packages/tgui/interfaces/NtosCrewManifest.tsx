import { NtosWindow } from '../layouts';
import { CrewManifest } from './common/CrewManifest';

export const NtosCrewManifest = () => (
  <NtosWindow width={480} height={540}>
    <NtosWindow.Content scrollable>
      <CrewManifest />
    </NtosWindow.Content>
  </NtosWindow>
);
