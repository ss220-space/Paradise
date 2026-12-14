import { AppGrid, AppIcon } from '../common/AppGrid';
import { Box, Button } from 'tgui-core/components';
import { useBackend } from '../../backend';

type MainMenuData = {
  owner: string;
  ownjob: string;
  idInserted: boolean;
  pai?: boolean;
  categories: string[];
  notifying: string[];
  apps: Record<string, App[]>;
};

type App = {
  name: string;
  uid: string;
  notify_icon: string;
  icon: string;
};

export const pda_main_menu = () => {
  const { act, data } = useBackend<MainMenuData>();
  const { idInserted, notifying, apps, pai } = data;

  const allApps: App[] = Object.values(apps || {}).flat();

  const notifyList = Array.isArray(notifying)
    ? notifying
    : Object.keys(notifying || {});

  return (
    <Box style={{ padding: '0.75rem' }}>
      <Box
        mb="0.75rem"
        p="0.75rem"
        style={{
          borderRadius: '0.75rem',
        }}
      >
        <Button
          fluid
          icon="sync"
          color={idInserted ? 'average' : 'disabled'}
          disabled={!idInserted}
          onClick={() => act('UpdateInfo')}
          tooltip={idInserted ? 'Обновить данные из ID' : 'Вставьте ID карту'}
          style={{
            padding: '0.5rem 0.75rem',
            fontSize: '1rem',
            borderRadius: '0.5rem',
            overflow: 'hidden',
          }}
        >
          Синхронизировать кпк с ID-картой
        </Button>
      </Box>

      {!!pai && (
        <Box
          mb="0.75rem"
          p="0.75rem"
          style={{
            borderRadius: '0.75rem',
            backgroundColor: 'rgba(255, 255, 255, 0.05)',
          }}
        >
          <Button
            fluid
            icon="eject"
            color="average"
            onClick={() => act('pai', { option: 2 })}
            style={{
              padding: '0.5rem 0.75rem',
              fontSize: '1rem',
              borderRadius: '0.5rem',
              overflow: 'hidden',
            }}
          >
            Извлечь плату pAI
          </Button>
        </Box>
      )}

      <AppGrid>
        {allApps.map((app) => (
          <AppIcon
            key={app.uid}
            app={app}
            isNotifying={notifyList.includes(app.uid)}
            onClick={() => act('StartProgram', { program: app.uid })}
          />
        ))}
      </AppGrid>
    </Box>
  );
};
