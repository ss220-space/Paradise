import { Component } from 'react';
import { Box, Button, Stack } from 'tgui-core/components';
import { classes, shallowDiffers } from 'tgui-core/react';
import {
  ABSOLUTE_Y_OFFSET,
  noop,
  normalizeCategory,
  normalizeIcon,
} from './constants';
import { Port } from './Port';

import type {
  ComponentType,
  ObjectComponentProps,
  ObjectComponentState,
} from './types';

export class ObjectComponent extends Component<
  ObjectComponentProps & ComponentType,
  ObjectComponentState
> {
  constructor(props) {
    super(props);
    this.state = {
      isDragging: false,
      dragPos: null,
      startPos: null,
      lastMousePos: null,
    };

    this.handleStartDrag = this.handleStartDrag.bind(this);
    this.handleStopDrag = this.handleStopDrag.bind(this);
    this.handleDrag = this.handleDrag.bind(this);
  }

  handleStartDrag(e) {
    const { x, y } = this.props;
    e.stopPropagation();
    this.setState({
      lastMousePos: null,
      isDragging: true,
      dragPos: { x: x, y: y },
      startPos: { x: x, y: y },
    });
    window.addEventListener('mousemove', this.handleDrag);
    window.addEventListener('mouseup', this.handleStopDrag);
  }

  handleStopDrag(e) {
    const { dragPos, isDragging } = this.state;
    const { index, act = noop } = this.props;
    if (dragPos && isDragging) {
      act('set_component_coordinates', {
        component_id: index,
        rel_x: this.roundToGrid(dragPos.x),
        rel_y: this.roundToGrid(dragPos.y),
      });
    }

    window.removeEventListener('mousemove', this.handleDrag);
    window.removeEventListener('mouseup', this.handleStopDrag);
    this.setState({ isDragging: false });
  }

  handleDrag(e) {
    const { dragPos, isDragging, lastMousePos } = this.state;
    const { zoom = 1 } = this.props;
    const safeZoom = zoom || 1;
    if (dragPos && isDragging) {
      e.preventDefault();
      const { screenZoomX, screenZoomY, screenX, screenY } = e;
      const xPos = screenZoomX || screenX;
      const yPos = screenZoomY || screenY;
      if (lastMousePos) {
        this.setState({
          dragPos: {
            x: dragPos.x - (lastMousePos.x - xPos) / safeZoom,
            y: dragPos.y - (lastMousePos.y - yPos) / safeZoom,
          },
        });
      }
      this.setState({
        lastMousePos: { x: xPos, y: yPos },
      });
    }
  }

  shouldComponentUpdate(nextProps, nextState) {
    const { input_ports, output_ports } = this.props;

    return (
      shallowDiffers(this.props, nextProps) ||
      shallowDiffers(this.state, nextState) ||
      shallowDiffers(input_ports, nextProps.input_ports) ||
      shallowDiffers(output_ports, nextProps.output_ports)
    );
  }

  // Round the units to the grid (bypass if grid mode is off)
  roundToGrid(input_value) {
    if (!this.props.gridMode) return input_value;
    return Math.round(input_value / 10) * 10;
  }

  render() {
    const {
      input_ports,
      output_ports,
      name,
      x,
      y,
      index,
      category = 'Unassigned',
      removable,
      ui_alerts,
      ui_buttons,
      locations,
      onPortUpdated = noop,
      onPortLoaded = noop,
      onPortMouseDown = noop,
      onPortRightClick = noop,
      onPortMouseUp = noop,
      act = noop,
      gridMode = true,
      ...rest
    } = this.props;
    const { startPos, dragPos } = this.state;

    let [x_pos, y_pos] = [x, y];
    if (dragPos && startPos && startPos.x === x_pos && startPos.y === y_pos) {
      x_pos = this.roundToGrid(dragPos.x);
      y_pos = this.roundToGrid(dragPos.y);
    }

    // Assigned onto the ports
    const PortOptions = {
      onPortLoaded: onPortLoaded,
      onPortUpdated: onPortUpdated,
      onPortMouseDown: onPortMouseDown,
      onPortRightClick: onPortRightClick,
      onPortMouseUp: onPortMouseUp,
    };

    return (
      <Box
        className="ObjectComponent"
        position="absolute"
        left={`${x_pos}px`}
        top={`${y_pos}px`}
        onMouseUp={this.handleStopDrag}
        style={{
          userSelect: 'none',
        }}
        {...rest}
      >
        <Box
          py={1}
          px={1}
          onMouseDown={this.handleStartDrag}
          className={classes([
            'ObjectComponent__Titlebar',
            `ObjectComponent__Category_${normalizeCategory(category)}`,
          ])}
        >
          <Stack>
            <Stack.Item grow={1}>{name}</Stack.Item>
            {!!ui_buttons &&
              Object.keys(ui_buttons).map((icon) => (
                <Stack.Item key={icon}>
                  <Button
                    color="transparent"
                    icon={normalizeIcon(icon)}
                    compact
                    className={`ObjectComponent__Category_${normalizeCategory(category)}`}
                    onClick={() =>
                      act('perform_action', {
                        component_id: index,
                        action_name: ui_buttons[icon],
                      })
                    }
                  />
                </Stack.Item>
              ))}
            {!!ui_alerts &&
              Object.keys(ui_alerts).map((icon) => (
                <Stack.Item key={icon}>
                  <Button
                    color="transparent"
                    className={`ObjectComponent__Category_${normalizeCategory(category)}`}
                    icon={normalizeIcon(icon)}
                    compact
                    tooltip={ui_alerts[icon]}
                  />
                </Stack.Item>
              ))}
            <Stack.Item>
              <Button
                color="transparent"
                icon="info"
                compact
                className={`ObjectComponent__Category_${normalizeCategory(category)}`}
                onClick={(e) =>
                  act('set_examined_component', {
                    component_id: index,
                    x: e.pageX,
                    y: e.pageY + ABSOLUTE_Y_OFFSET,
                  })
                }
              />
            </Stack.Item>
            {!!removable && (
              <Stack.Item>
                <Button
                  color="transparent"
                  icon="times"
                  compact
                  className={`ObjectComponent__Category_${normalizeCategory(category)}`}
                  onClick={(event) =>
                    act('detach_component', {
                      component_id: index,
                      ctrl: !event.ctrlKey,
                    })
                  }
                />
              </Stack.Item>
            )}
          </Stack>
        </Box>
        <Box className="ObjectComponent__Content" py={1} px={1}>
          <Stack>
            <Stack.Item grow={1}>
              <Stack vertical fill>
                {input_ports.map((port, portIndex) => (
                  <Stack.Item key={portIndex}>
                    <Port
                      port={port}
                      portIndex={portIndex + 1}
                      componentId={index}
                      act={act}
                      {...PortOptions}
                    />
                  </Stack.Item>
                ))}
              </Stack>
            </Stack.Item>
            <Stack.Item ml={5}>
              <Stack vertical>
                {output_ports.map((port, portIndex) => (
                  <Stack.Item key={portIndex}>
                    <Port
                      act={act}
                      port={port}
                      portIndex={portIndex + 1}
                      componentId={index}
                      {...PortOptions}
                      isOutput
                    />
                  </Stack.Item>
                ))}
              </Stack>
            </Stack.Item>
          </Stack>
        </Box>
      </Box>
    );
  }
}
