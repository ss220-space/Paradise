import { Box } from 'tgui-core/components';
import { useBackend } from '../../backend';
import { LogisticsButton } from '../common/LogisticsButton';
import { MENU, SUBMENU } from '../RndConsole';
import { RndNavButton, RndRoute } from './index';

export const RndNavbar = () => {
  const { data } = useBackend<{ logistics_enabled?: boolean }>();
  return (
    <Box className="RndConsole__RndNavbar">
      <RndRoute
        menu={(n) => n !== MENU.MAIN}
        render={() => (
          <RndNavButton menu={MENU.MAIN} submenu={SUBMENU.MAIN} icon="reply">
            Главное меню
          </RndNavButton>
        )}
      />

      {/* Links to return to submenu 0 for each menu other than main menu */}
      <RndRoute
        submenu={(n) => n !== SUBMENU.MAIN}
        render={() => (
          <Box>
            <RndRoute
              menu={MENU.DISK}
              render={() => (
                <RndNavButton submenu={SUBMENU.MAIN} icon="reply">
                  Операции с дискетами
                </RndNavButton>
              )}
            />

            <RndRoute
              menu={MENU.LATHE}
              render={() => (
                <RndNavButton submenu={SUBMENU.MAIN} icon="reply">
                  Протолат
                </RndNavButton>
              )}
            />

            <RndRoute
              menu={MENU.IMPRINTER}
              render={() => (
                <RndNavButton submenu={SUBMENU.MAIN} icon="reply">
                  Принтер плат
                </RndNavButton>
              )}
            />

            <RndRoute
              menu={MENU.SETTINGS}
              render={() => (
                <RndNavButton submenu={SUBMENU.MAIN} icon="reply">
                  Настройки
                </RndNavButton>
              )}
            />
          </Box>
        )}
      />

      <RndRoute
        menu={(n) => n === MENU.LATHE || n === MENU.IMPRINTER}
        submenu={SUBMENU.MAIN}
        render={() => (
          <Box>
            <LogisticsButton enabled={!!data.logistics_enabled} />
            <RndNavButton submenu={SUBMENU.LATHE_MAT_STORAGE} icon="arrow-up">
              Хранилище материалов
            </RndNavButton>
            <RndNavButton submenu={SUBMENU.LATHE_CHEM_STORAGE} icon="arrow-up">
              Хранилище веществ
            </RndNavButton>
          </Box>
        )}
      />
    </Box>
  );
};
