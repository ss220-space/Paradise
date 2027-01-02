import { Box, Button, Section, Stack, Tabs } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type TextPart = {
  type: 'text';
  text: string;
  tone?: string | null;
};

type ButtonPart = {
  type: 'button';
  label: string;
  action: string;
  params: Record<string, unknown>;
  tone?: string | null;
};

type Part = TextPart | ButtonPart;

type PanelLine = {
  parts: Part[];
};

type SectionInfo = {
  id: string;
  title: string;
  active: boolean;
};

type Objective = {
  ref: string;
  text: string;
  completed: boolean;
};

type CriticalItem = {
  name: string;
  uid: string;
  admin_z: boolean;
};

type MindPanelData = {
  mind: {
    name: string;
    real_name?: string | null;
    key?: string | null;
    active: number;
    assigned_role: string;
    special_role?: string | null;
  };
  sections: SectionInfo[];
  selected: string | null;
  section: PanelLine[];
  memory: string;
  objectives: Objective[];
  uplink: PanelLine[];
  critical_items: CriticalItem[];
};

const toneColor = (tone?: string | null) => {
  switch (tone) {
    case 'danger':
      return 'red';
    case 'warning':
      return 'orange';
    case 'success':
      return 'green';
    case 'muted':
      return 'label';
    default:
      return undefined;
  }
};

const PanelLineView = ({ line }: { line: PanelLine }) => {
  const { act } = useBackend<MindPanelData>();
  return (
    <Stack wrap my={0.5}>
      {line.parts.map((part, index) => (
        <Stack.Item key={index} mr={0.5}>
          {part.type === 'text' ? (
            <Box as="span" color={toneColor(part.tone)}>
              {part.text}
            </Box>
          ) : (
            <Button
              compact
              color={toneColor(part.tone)}
              onClick={() => act(part.action, part.params)}
            >
              {part.label}
            </Button>
          )}
        </Stack.Item>
      ))}
    </Stack>
  );
};

const LineList = ({ lines }: { lines: PanelLine[] }) => (
  <>
    {lines.map((line, index) => (
      <PanelLineView key={index} line={line} />
    ))}
  </>
);

const CriticalItemsSection = () => {
  const { act, data } = useBackend<MindPanelData>();
  return (
    <Section title="Важные предметы">
      {data.critical_items.length === 0 ? (
        <Box color="label">Нет важных предметов.</Box>
      ) : (
        data.critical_items.map((item) => (
          <Stack key={item.uid} align="center" mb={0.5}>
            <Stack.Item grow>
              <Box color={item.admin_z ? 'label' : undefined}>{item.name}</Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                compact
                onClick={() =>
                  act('critical_item_follow', { value: item.uid })
                }
              >
                FLW
              </Button>
            </Stack.Item>
          </Stack>
        ))
      )}
    </Section>
  );
};

const ObjectivesSection = () => {
  const { act, data } = useBackend<MindPanelData>();
  return (
    <Section
      title="Objectives"
      buttons={
        <>
          <Button onClick={() => act('obj_add')}>Add objective</Button>
          <Button onClick={() => act('obj_announce')}>Announce</Button>
        </>
      }
    >
      {data.objectives.length === 0 ? (
        <Box color="label">EMPTY</Box>
      ) : (
        data.objectives.map((objective, index) => (
          <Stack key={objective.ref} align="center" mb={0.5}>
            <Stack.Item grow>
              <Box as="span" color={objective.completed ? 'green' : undefined}>
                #{index + 1}: {objective.text}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                compact
                onClick={() => act('obj_edit', { value: objective.ref })}
              >
                Edit
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Button
                compact
                onClick={() => act('obj_delete', { value: objective.ref })}
              >
                Delete
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Button
                compact
                color={objective.completed ? 'green' : 'red'}
                onClick={() => act('obj_completed', { value: objective.ref })}
              >
                Toggle completion
              </Button>
            </Stack.Item>
          </Stack>
        ))
      )}
    </Section>
  );
};

export const MindPanel = () => {
  const { act, data } = useBackend<MindPanelData>();
  const { mind, sections, selected, section, memory, uplink } = data;
  return (
    <Window title="Mind Panel" width={760} height={700}>
      <Window.Content scrollable>
        <Section
          title={
            <>
              {mind.name}
              {mind.real_name && mind.real_name !== mind.name
                ? ` (as ${mind.real_name})`
                : ''}
            </>
          }
          buttons={
            <Button
              icon="pen"
              onClick={() => act('role_edit')}
              tooltip="Change assigned role"
            >
              {mind.assigned_role}
            </Button>
          }
        >
          <Box>
            Key: {mind.key || 'none'}{' '}
            {mind.active ? '(synced)' : '(not synced)'}
          </Box>
          <Box>Special role: {mind.special_role || 'none'}</Box>
        </Section>

        <Stack>
          <Stack.Item width="190px">
            <Tabs vertical>
              {sections.map((entry) => (
                <Tabs.Tab
                  key={entry.id}
                  selected={selected === entry.id}
                  textColor={entry.active ? 'good' : undefined}
                  onClick={() => act('select_section', { value: entry.id })}
                >
                  {entry.title}
                </Tabs.Tab>
              ))}
            </Tabs>
          </Stack.Item>
          <Stack.Item grow>
            <Section title="Role">
              {section.length > 0 && <LineList lines={section} />}
              {uplink.length > 0 && <LineList lines={uplink} />}
              {section.length === 0 && uplink.length === 0 && (
                <Box color="label">No actions available.</Box>
              )}
            </Section>
          </Stack.Item>
        </Stack>

        <CriticalItemsSection />

        <Section
          title="Memory"
          buttons={
            <Button icon="pen" onClick={() => act('memory_edit')}>
              Edit
            </Button>
          }
        >
          {memory ? (
            <Box preserveWhitespace>{memory}</Box>
          ) : (
            <Box color="label">EMPTY</Box>
          )}
        </Section>

        <ObjectivesSection />
      </Window.Content>
    </Window>
  );
};
