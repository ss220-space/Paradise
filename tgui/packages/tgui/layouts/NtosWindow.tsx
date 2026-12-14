/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { Box, Button, Icon } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Window } from './Window';

export type NTOSData = {
  comp_light_color: string;
  has_light: BooleanLike;
  id_name: string;
  light_on: BooleanLike;
  login: Login;
  pai: string | null;
  alert_style: number;
  alert_color: string;
  alert_name: string;
  PC_batteryicon: string | null;
  PC_batterypercent: string | null;
  PC_device_theme: string;
  PC_can_home?: BooleanLike;
  PC_can_theme?: BooleanLike;
  PC_previous?: string;
  PC_bank_back?: string;
  PC_lowpower_mode: BooleanLike;
  PC_ntneticon: string;
  PC_programheaders: Program[];
  PC_showexitprogram: BooleanLike;
  PC_stationdate: string;
  PC_stationtime: string;
  programs: Program[];
  proposed_login: Login;
  removable_media: string[];
  show_imprint: BooleanLike;
  flashlight_on?: BooleanLike;
};

type Program = {
  alert: BooleanLike;
  desc: string;
  header_program: BooleanLike;
  icon: string;
  name: string;
  running: BooleanLike;
};

type Login = {
  IDInserted?: BooleanLike;
  IDJob: string | null;
  IDName: string | null;
};

export const NtosWindow = (props) => {
  const { title, onBack, width = 575, height = 700, children } = props;
  const { act, data } = useBackend<NTOSData>();
  const {
    PC_device_theme,
    PC_batteryicon,
    PC_batterypercent,
    PC_ntneticon,
    PC_stationdate,
    PC_stationtime,
    PC_programheaders = [],
    PC_showexitprogram,
    PC_lowpower_mode,
    show_imprint: isPda,
    PC_can_home,
    PC_can_theme,
    PC_previous,
    PC_bank_back,
  } = data;

  return (
    <Window
      title={title}
      width={isPda ? 580 : width}
      height={isPda ? 850 : height}
      theme={props.theme ?? PC_device_theme}
    >
      <div className={isPda ? 'NtosWindow NtosPda' : 'NtosWindow'}>
        <div className="NtosWindow__screen">
          <div className="NtosWindow__header NtosHeader">
            <div className="NtosHeader__left">
              <Box inline bold mr={2}>
                <Button
                  width="26px"
                  lineHeight="22px"
                  textAlign="left"
                  tooltip={PC_stationdate}
                  color="transparent"
                  icon="calendar"
                  tooltipPosition="bottom"
                />
                {PC_stationtime}
              </Box>
              <Box inline italic mr={2} opacity={0.33}>
                {(PC_device_theme === 'syndicate' && 'Syndix') || 'NtOS'}
                {!!PC_lowpower_mode && ' - ЭКОНОМИЯ ЭНЕРГИИ'}
              </Box>
            </div>
            <div className="NtosHeader__right">
              {PC_programheaders.map((header) => (
                <Box key={header.icon} inline mr={1}>
                  <img
                    className="NtosHeader__icon"
                    src={resolveAsset(header.icon)}
                  />
                </Box>
              ))}
              <Box inline>
                {PC_ntneticon && (
                  <img
                    className="NtosHeader__icon"
                    src={resolveAsset(PC_ntneticon)}
                  />
                )}
              </Box>
              {!!PC_batteryicon && (
                <Box inline mr={1}>
                  <img
                    className="NtosHeader__icon"
                    src={resolveAsset(PC_batteryicon)}
                  />
                  {PC_batterypercent}
                </Box>
              )}
              {!!PC_showexitprogram && !isPda && (
                <Button
                  color="transparent"
                  icon="window-minimize-o"
                  tooltip="Свернуть"
                  tooltipPosition="bottom"
                  onClick={() => act('PC_minimize')}
                />
              )}
              {!!PC_showexitprogram && (
                <Button
                  color="transparent"
                  icon="window-close-o"
                  tooltip="Закрыть"
                  tooltipPosition="bottom-start"
                  onClick={() => act('PC_exit')}
                />
              )}
              {!PC_showexitprogram && (
                <Button
                  textAlign="center"
                  color="transparent"
                  icon="power-off"
                  tooltip="Выключить"
                  tooltipPosition="bottom-start"
                  onClick={() => act('PC_shutdown')}
                />
              )}
            </div>
          </div>
          {children}
        </div>
        {!!isPda && (
          <div className="NtosPda__controls">
            <button
              type="button"
              disabled={
                !onBack && !PC_bank_back && !PC_previous && !PC_can_home
              }
              onClick={
                onBack ??
                (() =>
                  PC_bank_back
                    ? act('bank_page', { page: 'main', token: PC_bank_back })
                    : PC_previous
                      ? act('PC_runprogram', { name: PC_previous })
                      : act('PC_minimize'))
              }
            >
              <Icon name="reply" /> Назад
            </button>
            <button
              type="button"
              disabled={!PC_can_home}
              title={
                PC_showexitprogram && !PC_can_home
                  ? 'Сворачивание недоступно — проверьте заряд и фоновые программы'
                  : 'На главный экран'
              }
              onClick={() => act('PC_minimize')}
            >
              <Icon name="home" /> Домой
            </button>
            <button
              type="button"
              disabled={!PC_can_theme || (!!PC_showexitprogram && !PC_can_home)}
              onClick={() => act('PC_runprogram', { name: 'themeify' })}
            >
              <Icon name="palette" /> Тема
            </button>
          </div>
        )}
      </div>
    </Window>
  );
};

const NtosWindowContent = (props) => {
  return (
    <div className="NtosWindow__content">
      <Window.Content {...props} />
    </div>
  );
};

NtosWindow.Content = NtosWindowContent;
