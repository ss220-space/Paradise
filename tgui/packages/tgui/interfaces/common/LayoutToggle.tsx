import { Button, Stack } from 'tgui-core/components';

import { useBackend } from '../../backend';

type Props = {
  /** Current layout state, which will be passed. */
  state: LAYOUT;
  /** useState function that must be passed in order to make a toggle functional. */
  setState: (newState: LAYOUT) => void;
};

export enum LAYOUT {
  Grid = 'grid',
  List = 'list',
}

export function getLayoutState(defaultState?: LAYOUT): LAYOUT {
  const { config } = useBackend();
  const savedLayout = config.interface.layout;
  return savedLayout === LAYOUT.Grid || savedLayout === LAYOUT.List
    ? savedLayout
    : (defaultState ?? LAYOUT.Grid);
}

/**
 * Allows the user to toggle between grid and list layouts, if preference on Default value.
 * Otherwise it'll be controlled by preferences.
 */
export function LayoutToggle(props: Props) {
  const { setState, state } = props;
  const { act } = useBackend();

  const handleClick = () => {
    const newState = state === LAYOUT.Grid ? LAYOUT.List : LAYOUT.Grid;
    setState(newState);
    act('change_ui_state', {
      new_state: newState,
    });
  };

  return (
    <Stack.Item>
      <Button
        icon={state === LAYOUT.Grid ? 'list' : 'border-all'}
        tooltip={state === LAYOUT.Grid ? 'Показать списком' : 'Показать сеткой'}
        tooltipPosition={'bottom-end'}
        onClick={handleClick}
      />
    </Stack.Item>
  );
}
