export const NULL_REF = '[0x0]';
export const ABSOLUTE_Y_OFFSET = -32;

export const MOUSE_BUTTON_LEFT = 0;
export const OPTION_DROPDOWN_LARGE_CHAR_AMOUNT = 12;
export const TIME_UNTIL_PORT_RELEASE_WORKS = 100;
export const DEFAULT_COMPONENT_MENU_LIMIT = 6;
export const noop = () => {};

export const VARIABLE_NOT_A_LIST = 1;
export const VARIABLE_LIST = 2;
export const VARIABLE_ASSOC_LIST = 3;

const ICON_FALLBACK_MAP: Record<string, string> = {
  'circle-question': 'question-circle',
  'circle-info': 'info-circle',
  'circle-exclamation': 'exclamation-circle',
  'triangle-exclamation': 'exclamation-triangle',
  xmark: 'times',
  gear: 'cog',
  gears: 'cogs',
  'volume-high': 'volume-up',
  'volume-xmark': 'volume-mute',
  'floppy-disk': 'save',
  'trash-can': 'trash',
  'pen-to-square': 'edit',
  'up-down-left-right': 'arrows-alt',
};

export const normalizeIcon = (icon?: string): string => {
  if (!icon) {
    return 'question-circle';
  }
  return ICON_FALLBACK_MAP[icon] || icon;
};

const CATEGORY_MAP: Record<string, string> = {
  Утилиты: 'Utility',
  Utility: 'Utility',
  Сущности: 'Entity',
  Entity: 'Entity',
  Сенсоры: 'Sensor',
  Sensor: 'Sensor',
  Математика: 'Math',
  Math: 'Math',
  Логика: 'Logic',
  Logic: 'Logic',
  Время: 'Time',
  Time: 'Time',
  Питание: 'Power',
  Power: 'Power',
  Память: 'Memory',
  Memory: 'Memory',
  Строки: 'String',
  String: 'String',
  Списки: 'List',
  List: 'List',
  Действия: 'Action',
  Action: 'Action',
  Вывод: 'Output',
  Output: 'Output',
  Ввод: 'Input',
  Input: 'Input',
  Подсистемы: 'Subsystems',
  Subsystems: 'Subsystems',
  ID: 'ID',
  NTNet: 'NTNet',
  Абстрактное: 'Abstract',
  Abstract: 'Abstract',
  Админ: 'Admin',
  Admin: 'Admin',
  BCI: 'BCI',
  'Не задано': 'Unassigned',
  Unassigned: 'Unassigned',
};

export const normalizeCategory = (category?: string): string => {
  if (!category) {
    return 'Unassigned';
  }
  return CATEGORY_MAP[category] || 'Unassigned';
};
