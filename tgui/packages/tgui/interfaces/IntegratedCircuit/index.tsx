import { Component } from 'react';
import { Box, Button, InfinitePlane, Input, Stack } from 'tgui-core/components';
import { resolveAsset } from '../../assets';
import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { Connections } from '../common/Connections';
import { CircuitInfo } from './CircuitInfo';
import { ComponentMenu } from './ComponentMenu';
import {
  ABSOLUTE_Y_OFFSET,
  MOUSE_BUTTON_LEFT,
  TIME_UNTIL_PORT_RELEASE_WORKS,
  VARIABLE_ASSOC_LIST,
  VARIABLE_LIST,
} from './constants';
import { DisplayComponent } from './DisplayComponent';
import { ObjectComponent } from './ObjectComponent';
import type { IntegratedCircuitData, IntegratedCircuitState } from './types';
import { VariableMenu } from './VariableMenu';

export class IntegratedCircuit extends Component<
  unknown,
  IntegratedCircuitState
> {
  timeUntilPortReleaseTimesOut: number = 0;
  currentAct: any = null;
  currentData: any = null;

  pendingFileHandle: any = null;
  lastHandledExportId: number | null = null;
  fileInputRef: any = null;

  handleExportClick = async () => {
    const rawName = this.currentData?.display_name?.trim();
    if (!rawName) {
      this.currentAct?.('save_circuit');
      return;
    }
    this.pendingFileHandle = null;
    const filename = `${rawName}.json`;
    try {
      if ('showSaveFilePicker' in window) {
        this.pendingFileHandle = await (window as any).showSaveFilePicker({
          suggestedName: filename,
          types: [
            {
              description: 'JSON Circuit',
              accept: { 'application/json': ['.json'] },
            },
          ],
        });
      }
    } catch (err: any) {
      this.pendingFileHandle = null;
      if (err?.name === 'AbortError') {
        return;
      }
    }
    this.currentAct?.('save_circuit');
  };

  writeExportedJson = async (jsonContent: string) => {
    if (this.pendingFileHandle) {
      const handle = this.pendingFileHandle;
      this.pendingFileHandle = null;
      const writable = await handle.createWritable();
      await writable.write(jsonContent);
      await writable.close();
      return;
    }
    try {
      await navigator.clipboard.writeText(jsonContent);
      this.currentAct?.('export_clipboard_status', { ok: 1 });
    } catch {
      this.currentAct?.('export_clipboard_status', { ok: 0 });
    }
  };

  handleFileUpload = (event) => {
    const file = event.target.files?.[0];
    if (!file) {
      return;
    }
    const reader = new FileReader();
    reader.onload = async (e) => {
      const content = e.target?.result;
      if (typeof content === 'string' && this.currentAct) {
        const chunkSize = 400;
        const total = Math.max(1, Math.ceil(content.length / chunkSize));
        if (total > 150) {
          return;
        }
        for (let i = 0; i < total; i++) {
          if (i > 0) {
            await new Promise((r) => setTimeout(r, 50));
          }
          this.currentAct('load_circuit_part', {
            index: i + 1,
            total,
            part: content.slice(i * chunkSize, (i + 1) * chunkSize),
          });
        }
      }
    };
    reader.readAsText(file);
    event.target.value = '';
  };

  constructor(props: unknown) {
    super(props);
    this.state = {
      locations: {},
      selectedPort: null,
      mouseX: undefined,
      mouseY: undefined,
      zoom: 1,
      backgroundX: 0,
      backgroundY: 0,
      variableMenuOpen: false,
      componentMenuOpen: false,
    };
    this.handlePortLocation = this.handlePortLocation.bind(this);
    this.handleMouseDown = this.handleMouseDown.bind(this);
    this.handleMouseUp = this.handleMouseUp.bind(this);
    this.handlePortClick = this.handlePortClick.bind(this);
    this.handlePortRightClick = this.handlePortRightClick.bind(this);
    this.handlePortUp = this.handlePortUp.bind(this);

    this.handleDragging = this.handleDragging.bind(this);
    this.handlePortRelease = this.handlePortRelease.bind(this);
    this.handleZoomChange = this.handleZoomChange.bind(this);
    this.handleBackgroundMoved = this.handleBackgroundMoved.bind(this);

    this.onVarClickedSetter = this.onVarClickedSetter.bind(this);
    this.onVarClickedGetter = this.onVarClickedGetter.bind(this);
    this.handleVarDropped = this.handleVarDropped.bind(this);

    this.handleMouseDownComponent = this.handleMouseDownComponent.bind(this);
    this.handleComponentDropped = this.handleComponentDropped.bind(this);
    this.handleDisplayLocation = this.handleDisplayLocation.bind(this);
  }

  getPosition(el): { x: number; y: number; color?: string } {
    let xPos = 0;
    let yPos = 0;

    while (el) {
      xPos += el.offsetLeft;
      yPos += el.offsetTop;
      el = el.offsetParent;
    }
    return {
      x: xPos,
      y: yPos + ABSOLUTE_Y_OFFSET,
    };
  }

  handleDisplayLocation(dom) {
    if (!dom) {
      return;
    }

    const position = this.getPosition(dom);
    this.setState({
      draggingComponentPos: position,
      draggingOffsetX: dom.offsetWidth / 2,
      draggingOffsetY: dom.offsetHeight / 2,
    });
  }

  handlePortLocation(port, dom) {
    const { locations } = this.state;

    if (!dom) {
      return;
    }

    const lastPosition = locations[port.ref];
    const position = this.getPosition(dom);
    position.color = port.color;

    if (
      Number.isNaN(position.x) ||
      Number.isNaN(position.y) ||
      (lastPosition &&
        lastPosition.x === position.x &&
        lastPosition.y === position.y)
    ) {
      return;
    }
    locations[port.ref] = position;
    this.setState({ locations: locations });
  }

  handlePortClick(portIndex, componentId, port, isOutput, event) {
    if (this.state.selectedPort) {
      this.handlePortUp(portIndex, componentId, port, isOutput, event);
      return;
    }

    if (event.button !== MOUSE_BUTTON_LEFT) {
      return;
    }

    event.stopPropagation();
    this.setState({
      selectedPort: {
        index: portIndex,
        component_id: componentId,
        is_output: isOutput,
        ref: port.ref,
      },
    });

    this.handleDragging(event);

    this.timeUntilPortReleaseTimesOut =
      Date.now() + TIME_UNTIL_PORT_RELEASE_WORKS;

    window.addEventListener('mousemove', this.handleDragging);
    window.addEventListener('mouseup', this.handlePortRelease);
  }
  handlePortUp(portIndex, componentId, port, isOutput, event) {
    const act = this.currentAct;
    const uiData = this.currentData;
    const { selectedPort } = this.state;
    if (!selectedPort || !act || !uiData) {
      return;
    }
    if (selectedPort.is_output === isOutput) {
      return;
    }
    this.setState({
      selectedPort: null,
    });
    let data;
    if (isOutput) {
      data = {
        input_port_id: selectedPort.index,
        output_port_id: portIndex,
        input_component_id: selectedPort.component_id,
        output_component_id: componentId,
      };
    } else {
      data = {
        input_port_id: portIndex,
        output_port_id: selectedPort.index,
        input_component_id: componentId,
        output_component_id: selectedPort.component_id,
      };
    }
    act('add_connection', data);

    const { components } = uiData;
    const {
      input_component_id,
      input_port_id,
      output_component_id,
      output_port_id,
    } = data;

    const input_comp = components[input_component_id - 1];
    const input_port = input_comp.input_ports[input_port_id - 1];
    const output_comp = components[output_component_id - 1];
    const output_port = output_comp.output_ports[output_port_id - 1];
    if (!input_port || input_port.type !== output_port.type) {
      return;
    }
    input_port.connected_to?.push(isOutput ? port.ref : selectedPort.ref);
  }

  handleDragging(event) {
    const data = this.currentData;
    if (!data) {
      return;
    }
    const { screen_x, screen_y } = data;
    this.setState((state) => ({
      mouseX:
        (event.clientX - (state.backgroundX || screen_x)) * state.zoom ** -1,
      mouseY:
        (event.clientY - (state.backgroundY || screen_y)) * state.zoom ** -1,
    }));
  }

  handlePortRelease(event) {
    window.removeEventListener('mouseup', this.handlePortRelease);

    if (this.timeUntilPortReleaseTimesOut > Date.now()) {
      return;
    }

    this.setState({
      selectedPort: null,
    });

    window.removeEventListener('mousemove', this.handleDragging);
    window.removeEventListener('mouseup', this.handlePortRelease);
  }

  handlePortRightClick(portIndex, componentId, port, isOutput, event) {
    const act = this.currentAct;
    event.preventDefault();
    if (!act) {
      return;
    }
    act('remove_connection', {
      component_id: componentId,
      is_input: !isOutput,
      port_id: portIndex,
    });
  }

  handleZoomChange(newZoom) {
    if (typeof newZoom !== 'number' || Number.isNaN(newZoom)) {
      return;
    }
    this.setState({
      zoom: newZoom,
    });
  }

  handleBackgroundMoved(newX, newY) {
    this.setState({
      backgroundX: newX,
      backgroundY: newY,
    });
  }

  componentDidMount() {
    window.addEventListener('mousedown', this.handleMouseDown, true);
    window.addEventListener('mouseup', this.handleMouseUp);
  }

  componentWillUnmount() {
    window.removeEventListener('mousedown', this.handleMouseDown, true);
    window.removeEventListener('mouseup', this.handleMouseUp);
  }

  handleMouseDown(event) {
    const act = this.currentAct;
    const data = this.currentData;
    if (act && data?.examined_name) {
      act('remove_examined_component');
    }
  }

  handleMouseUp(event) {
    const act = this.currentAct;
    const { backgroundX, backgroundY } = this.state;
    if (act && backgroundX && backgroundY) {
      act('move_screen', {
        screen_x: backgroundX,
        screen_y: backgroundY,
      });
    }
  }
  onVarClickedSetter(event, variable) {
    this.handleVarClicked(event, variable, true);
  }

  onVarClickedGetter(event, variable) {
    this.handleVarClicked(event, variable, false);
  }

  handleVarClicked(event, variable, is_setter) {
    const component: any = {
      name: is_setter ? 'Сеттер' : 'Геттер',
      description: 'Это компонент',
      color: 'blue',
      input_ports: [],
      output_ports: [],
    };

    if (is_setter) {
      component.input_ports = [
        {
          name: 'Ввод',
          type: variable.datatype,
          color: variable.color,
        },
      ];
    } else {
      component.output_ports = [
        {
          name: 'Значение',
          type: variable.datatype,
          color: variable.color,
        },
      ];
    }

    this.setState({
      selectedPort: null,
      draggingComponent: component,
      draggingVariable: variable.name,
      variableIsSetter: is_setter,
    });

    this.handleDragging(event);

    window.addEventListener('mouseup', this.handleVarDropped);
    window.addEventListener('mousemove', this.handleDragging);
  }

  handleVarDropped(event) {
    const act = this.currentAct;
    const {
      draggingVariable,
      variableIsSetter,
      mouseX = 0,
      mouseY = 0,
      draggingComponentPos,
    } = this.state;

    this.setState({
      draggingVariable: null,
      variableIsSetter: null,
      draggingComponent: null,
    });

    window.removeEventListener('mousemove', this.handleDragging);
    window.removeEventListener('mouseup', this.handleVarDropped);

    if (event.defaultPrevented || !act) {
      return;
    }

    const xPos = mouseX - (mouseX - (draggingComponentPos?.x || 0));
    const yPos = mouseY - (mouseY - (draggingComponentPos?.y || 0));

    act('add_setter_or_getter', {
      variable: draggingVariable,
      is_setter: variableIsSetter,
      rel_x: xPos,
      rel_y: yPos + ABSOLUTE_Y_OFFSET * this.state.zoom ** -1,
    });
  }

  handleMouseDownComponent(event, component) {
    this.setState({
      selectedPort: null,
      draggingComponent: component,
    });

    this.handleDragging(event);

    window.addEventListener('mousemove', this.handleDragging);
    window.addEventListener('mouseup', this.handleComponentDropped);
  }

  handleComponentDropped(event) {
    const act = this.currentAct;
    const {
      draggingComponent,
      draggingComponentPos,
      mouseX = 0,
      mouseY = 0,
    } = this.state;

    this.setState({
      draggingComponent: null,
    });

    window.removeEventListener('mouseup', this.handleComponentDropped);
    window.removeEventListener('mousemove', this.handleDragging);

    if (event.defaultPrevented || !act) {
      return;
    }

    const xPos = mouseX - (mouseX - (draggingComponentPos?.x || 0));
    const yPos = mouseY - (mouseY - (draggingComponentPos?.y || 0));

    act('print_component', {
      component_to_print: draggingComponent.type,
      rel_x: xPos,
      rel_y: yPos + ABSOLUTE_Y_OFFSET * this.state.zoom ** -1,
    });
  }

  render() {
    const { act, data } = useBackend<IntegratedCircuitData>();
    this.currentAct = act;
    this.currentData = data;
    if (data.export_data && data.export_data.id !== this.lastHandledExportId) {
      this.lastHandledExportId = data.export_data.id;
      this.writeExportedJson(data.export_data.json);
    }
    const {
      components,
      display_name,
      examined_name,
      examined_desc,
      examined_notices,
      examined_rel_x,
      examined_rel_y,
      screen_x,
      screen_y,
      grid_mode,
      is_admin,
      variables,
      global_basic_types,
      stored_designs,
    } = data;
    const {
      mouseX = 0,
      mouseY = 0,
      locations,
      selectedPort,
      variableMenuOpen,
      componentMenuOpen,
      draggingComponent,
      draggingOffsetX = 0,
      draggingOffsetY = 0,
    } = this.state;
    const connections: any[] = [];

    for (const comp of components) {
      if (comp === null) {
        continue;
      }

      for (const input of comp.input_ports) {
        for (const output of input.connected_to || []) {
          const output_port = locations[output];
          connections.push({
            color: output_port?.color || 'blue',
            from: output_port,
            to: locations[input.ref],
          });
        }
      }
    }

    if (selectedPort) {
      const isOutput = selectedPort.is_output;
      const portLocation = locations[selectedPort.ref];
      const mouseCoords = {
        x: mouseX,
        y: mouseY + ABSOLUTE_Y_OFFSET * this.state.zoom ** -1,
      };
      connections.push({
        color: portLocation?.color || 'blue',
        from: isOutput ? portLocation : mouseCoords,
        to: isOutput ? mouseCoords : portLocation,
      });
    }

    return (
      <Window
        width={1200}
        height={800}
        buttons={
          <Stack>
            <Stack.Item>
              <Input
                placeholder="Название"
                value={display_name}
                maxLength={24}
                expensive
                onChange={(value) =>
                  act('set_display_name', { display_name: value })
                }
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                color="transparent"
                tooltip="Показать меню переменных"
                icon="cog"
                selected={variableMenuOpen}
                onClick={() =>
                  this.setState((state) => ({
                    variableMenuOpen: !state.variableMenuOpen,
                  }))
                }
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                color="transparent"
                tooltip="Показать меню компонентов"
                icon="plus"
                selected={componentMenuOpen}
                onClick={() =>
                  this.setState((state) => ({
                    componentMenuOpen: !state.componentMenuOpen,
                  }))
                }
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                color="transparent"
                tooltip="Привязка к сетке"
                icon="th-large"
                selected={grid_mode}
                onClick={() => act('toggle_grid_mode')}
              />
            </Stack.Item>
            <Stack.Item>
              <Button
                color="transparent"
                tooltip="Экспортировать схему"
                onClick={this.handleExportClick}
                icon="save"
              />
            </Stack.Item>
            <Stack.Item>
              <input
                ref={(el) => {
                  this.fileInputRef = el;
                }}
                type="file"
                accept=".json,application/json"
                style={{ display: 'none' }}
                onChange={this.handleFileUpload}
              />
              <Button
                color="transparent"
                tooltip="Импортировать схему"
                onClick={() => this.fileInputRef?.click()}
                icon="upload"
              />
            </Stack.Item>
          </Stack>
        }
      >
        <Window.Content
          style={{
            backgroundImage: 'none',
          }}
        >
          <InfinitePlane
            width="100%"
            height="100%"
            backgroundImage={resolveAsset('grid_background.png')}
            imageWidth={900}
            minimumZoom={0.25}
            maximumZoom={2}
            zoomIncrement={0.1}
            zoomPadding={componentMenuOpen ? 300 : 0}
            onMouseDown={(e) => {
              if (this.state.selectedPort) {
                this.handlePortRelease(e);
              }
              if (!e.altKey) {
                e.stopPropagation();
              }
            }}
            onWheel={(e) => {
              if (e.deltaY === 0) {
                return;
              }
              const buttons =
                e.currentTarget.lastElementChild?.querySelectorAll(
                  'button, .Button',
                );
              if (!buttons || buttons.length < 2) {
                return;
              }
              const targetButton = (
                e.deltaY < 0 ? buttons[1] : buttons[0]
              ) as HTMLElement;
              targetButton?.click();
            }}
            onZoomChange={this.handleZoomChange}
            onBackgroundMoved={this.handleBackgroundMoved}
            initialLeft={screen_x}
            initialTop={screen_y}
          >
            {components.map(
              (comp, index) =>
                comp && (
                  <ObjectComponent
                    key={index}
                    {...comp}
                    zoom={this.state.zoom}
                    index={index + 1}
                    onPortUpdated={this.handlePortLocation}
                    onPortLoaded={this.handlePortLocation}
                    onPortMouseDown={this.handlePortClick}
                    onPortRightClick={this.handlePortRightClick}
                    onPortMouseUp={this.handlePortUp}
                    act={act}
                    gridMode={grid_mode}
                  />
                ),
            )}
            {!!draggingComponent && (
              <DisplayComponent
                component={draggingComponent}
                left={`${mouseX - draggingOffsetX}px`}
                top={`${mouseY - draggingOffsetY}px`}
                onDisplayUpdated={this.handleDisplayLocation}
                onDisplayLoaded={this.handleDisplayLocation}
                style={{
                  position: 'absolute',
                }}
              />
            )}
            <Connections connections={connections} />
          </InfinitePlane>

          {!!examined_name && (
            <CircuitInfo
              position="absolute"
              className="CircuitInfo__Examined"
              top={`${examined_rel_y}px`}
              left={`${examined_rel_x}px`}
              name={examined_name}
              desc={examined_desc}
              notices={examined_notices}
            />
          )}
          {!!variableMenuOpen && (
            <Box
              position="absolute"
              left={0}
              bottom={0}
              height="20%"
              minHeight="175px"
              minWidth="600px"
              width="50%"
              style={{
                borderRadius: '0px 32px 0px 0px',
                backgroundColor: 'rgba(0, 0, 0, 0.75)',
                userSelect: 'none',
              }}
            >
              <VariableMenu
                variables={variables}
                types={global_basic_types}
                onClose={() => this.setState({ variableMenuOpen: false })}
                onAddVariable={(name, type, listType) =>
                  act('add_variable', {
                    variable_name: name,
                    variable_datatype: type,
                    is_list: listType === VARIABLE_LIST,
                    is_assoc_list: listType === VARIABLE_ASSOC_LIST,
                  })
                }
                onRemoveVariable={(name) =>
                  act('remove_variable', {
                    variable_name: name,
                  })
                }
                handleMouseDownSetter={this.onVarClickedSetter}
                handleMouseDownGetter={this.onVarClickedGetter}
              />
            </Box>
          )}
          {!!componentMenuOpen && (
            <Box
              position="absolute"
              right={0}
              top={0}
              height="100%"
              width="300px"
              style={{
                backgroundColor: 'rgba(0, 0, 0, 0.75)',
                userSelect: 'none',
              }}
            >
              <ComponentMenu
                components={
                  (stored_designs && Object.keys(stored_designs)) || []
                }
                onClose={() => this.setState({ componentMenuOpen: false })}
                onMouseDownComponent={this.handleMouseDownComponent}
                showAll={is_admin}
              />
            </Box>
          )}
        </Window.Content>
      </Window>
    );
  }
}
