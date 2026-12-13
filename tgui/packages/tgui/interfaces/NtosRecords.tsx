import { Button } from 'tgui-core/components';
import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';
import { type RecordsProps, SimpleRecords } from './common/SimpleRecords';

export const NtosRecords = () => {
  const { act, data } = useBackend<RecordsProps>();
  return (
    <NtosWindow>
      <NtosWindow.Content scrollable>
        {!!data.records && (
          <Button icon="arrow-left" onClick={() => act('Back')}>
            К списку
          </Button>
        )}
        <SimpleRecords
          typeOfRecord={data.recordType === 'medical' ? 'MED' : 'SEC'}
          {...data}
        />
      </NtosWindow.Content>
    </NtosWindow>
  );
};
