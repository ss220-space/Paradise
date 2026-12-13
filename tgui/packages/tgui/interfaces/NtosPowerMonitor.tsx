import { NtosWindow } from '../layouts';
import { PowerMonitorMainContent } from './PowerMonitor';

export const NtosPowerMonitor = (props) => {
  return (
    <NtosWindow width={550} height={700}>
      <NtosWindow.Content>
        <PowerMonitorMainContent />
      </NtosWindow.Content>
    </NtosWindow>
  );
};
