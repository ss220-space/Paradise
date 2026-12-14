import { Box, Button, Section, Stack, Table } from 'tgui-core/components';

import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';
import type { NTOSData } from '../layouts/NtosWindow';

import { AppGrid, AppIcon } from './common/AppGrid';

export enum alert_relevancies {
  ALERT_RELEVANCY_SAFE,
  ALERT_RELEVANCY_WARN,
  ALERT_RELEVANCY_PERTINENT,
}

export const NtosMain = (props) => {
  const { act, data } = useBackend<NTOSData & { has_pai_card?: boolean }>();
  const {
    alert_style,
    alert_color,
    alert_name,
    PC_device_theme,
    show_imprint,
    programs = [],
    removable_media = [],
    login,
    proposed_login,
  } = data;
  const filtered_programs = programs.filter(
    (program) =>
      program.header_program && !(show_imprint && program.name === 'themeify'),
  );

  return (
    <NtosWindow
      title={
        (PC_device_theme === 'syndicate' && 'Главное меню Syndix') ||
        'Главное меню NTOS'
      }
      width={400}
      height={500}
    >
      <NtosWindow.Content scrollable>
        {!!data.has_pai_card && (
          <Section>
            <Button icon="robot" onClick={() => act('PC_pai')}>
              Управление пИИ
            </Button>
            <Button icon="eject" onClick={() => act('PC_eject_pai')}>
              Извлечь карту пИИ
            </Button>
          </Section>
        )}
        {Boolean(
          removable_media.length || filtered_programs.length || show_imprint,
        ) && (
          <Section>
            <Stack>
              {filtered_programs.map((app) => (
                <Stack.Item key={app.name}>
                  <Button
                    content={app.desc}
                    icon={app.icon}
                    onClick={() =>
                      act('PC_runprogram', {
                        name: app.name,
                      })
                    }
                  />
                </Stack.Item>
              ))}
              <Stack.Item right={0}>
                <Button
                  className={
                    alert_style === alert_relevancies.ALERT_RELEVANCY_PERTINENT
                      ? 'alertIndicator alertBlink'
                      : 'alertIndicator'
                  }
                  textColor={
                    alert_style === alert_relevancies.ALERT_RELEVANCY_SAFE
                      ? alert_color
                      : '#000000'
                  }
                  backgroundColor={
                    alert_style === alert_relevancies.ALERT_RELEVANCY_SAFE
                      ? '#0000000'
                      : alert_color
                  }
                  tooltip="Текущий уровень тревоги станции."
                >
                  {alert_name}
                </Button>
              </Stack.Item>
            </Stack>
            <Stack>
              {removable_media.map((device) => (
                <Stack.Item key={device} mt={1}>
                  <Button
                    fluid
                    icon="eject"
                    content={device === 'ID' ? 'Извлечь ID' : 'Извлечь диск'}
                    onClick={() => act('PC_Eject_Disk', { name: device })}
                    disabled={!device}
                  />
                </Stack.Item>
              ))}
            </Stack>
          </Section>
        )}
        <Section
          title="Сведения"
          buttons={
            <>
              <Button
                icon="eject"
                content="Извлечь ID"
                disabled={!proposed_login.IDInserted}
                onClick={() => act('PC_Eject_Disk', { name: 'ID' })}
              />
              {!!show_imprint && (
                <Button
                  icon="dna"
                  content="Записать данные ID"
                  disabled={
                    !proposed_login.IDName ||
                    (proposed_login.IDName === login.IDName &&
                      proposed_login.IDJob === login.IDJob)
                  }
                  onClick={() => act('PC_Imprint_ID', { name: 'ID' })}
                />
              )}
            </>
          }
        >
          <Table>
            <Table.Row>
              Владелец ID:{' '}
              {show_imprint
                ? login.IDName +
                  ' ' +
                  (proposed_login.IDName ? `(${proposed_login.IDName})` : '')
                : (proposed_login.IDName ?? '')}
            </Table.Row>
            <Table.Row>
              Должность:{' '}
              {show_imprint
                ? login.IDJob +
                  ' ' +
                  (proposed_login.IDJob ? `(${proposed_login.IDJob})` : '')
                : (proposed_login.IDJob ?? '')}
            </Table.Row>
          </Table>
        </Section>
        {show_imprint ? <ProgramsGrid /> : <ProgramsTable />}
      </NtosWindow.Content>
    </NtosWindow>
  );
};

const ProgramsTable = (props) => {
  const { act, data } = useBackend<NTOSData>();
  const { programs = [] } = data;
  // add the program filename to this list to have it excluded from the main menu program list table
  const filtered_programs = programs.filter(
    (program) => !program.header_program,
  );

  return (
    <Section title="Программы">
      <Table>
        {filtered_programs.map((program) => (
          <Table.Row key={program.name}>
            <Table.Cell>
              <Button
                fluid
                color={program.alert ? 'yellow' : 'transparent'}
                icon={program.icon}
                content={program.desc}
                onClick={() =>
                  act('PC_runprogram', {
                    name: program.name,
                  })
                }
              />
            </Table.Cell>
            <Table.Cell collapsing width="18px">
              {!!program.running && (
                <Button
                  color="transparent"
                  icon="times"
                  tooltip="Закрыть программу"
                  tooltipPosition="left"
                  onClick={() =>
                    act('PC_killprogram', {
                      name: program.name,
                    })
                  }
                />
              )}
            </Table.Cell>
          </Table.Row>
        ))}
      </Table>
    </Section>
  );
};

const ProgramsGrid = () => {
  const { act, data } = useBackend<NTOSData>();
  return (
    <AppGrid large>
      {data.flashlight_on !== undefined && (
        <AppIcon
          app={{
            name: data.flashlight_on ? 'Выкл фонарь' : 'Вкл фонарь',
            icon: 'lightbulb',
          }}
          isNotifying={false}
          onClick={() => act('PC_flashlight')}
        />
      )}
      {data.programs
        ?.filter((app) => !app.header_program)
        .map((app) => (
          <Box key={app.name} position="relative">
            <AppIcon
              app={{ name: app.desc, icon: app.icon }}
              isNotifying={!!app.alert}
              onClick={() => act('PC_runprogram', { name: app.name })}
            />
            {!!app.running && (
              <Box position="absolute" top={0} right={0}>
                <Button
                  icon="times"
                  tooltip="Закрыть программу"
                  onClick={() => act('PC_killprogram', { name: app.name })}
                />
              </Box>
            )}
          </Box>
        ))}
    </AppGrid>
  );
};
