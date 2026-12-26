import { useEffect, useRef } from 'react';
import {
  Box,
  Button,
  DmIcon,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import { toTitleCase } from 'tgui-core/string';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type Design = {
  name: string;
  desc: string;
  cost: Record<string, number>;
  id: string;
  categories: string[];
  icon: string;
  IconState: string;
};

type Material = {
  name: string;
  ref: string;
  amount: number;
};

type ExportPayload = {
  id: number;
  name: string;
  json: string;
};

type ComponentPrinterData = {
  designs: Record<string, Design>;
  materials: Material[];
  export_data?: ExportPayload;
};

export const ComponentPrinter = (props) => {
  const { act, data } = useBackend<ComponentPrinterData>();
  const { designs, export_data } = data;
  const pendingHandleRef = useRef<any>(null);
  const lastExportIdRef = useRef<number | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  useEffect(() => {
    if (!export_data || export_data.id === lastExportIdRef.current) {
      return;
    }
    lastExportIdRef.current = export_data.id;
    const writeFile = async () => {
      if (pendingHandleRef.current) {
        const handle = pendingHandleRef.current;
        pendingHandleRef.current = null;
        const writable = await handle.createWritable();
        await writable.write(export_data.json);
        await writable.close();
        return;
      }
      try {
        await navigator.clipboard.writeText(export_data.json);
        act('export_clipboard_status', { ok: 1 });
      } catch {
        act('export_clipboard_status', { ok: 0 });
      }
    };
    writeFile();
  }, [export_data?.id]);

  const handleExportClick = async (design: Design) => {
    pendingHandleRef.current = null;
    const filename = `${design.name || 'circuit'}.json`;
    try {
      if ('showSaveFilePicker' in window) {
        pendingHandleRef.current = await (window as any).showSaveFilePicker({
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
      pendingHandleRef.current = null;
      if (err?.name === 'AbortError') {
        return;
      }
    }
    act('export', { designId: design.id, designName: design.name });
  };

  const handleFileUpload = async (event) => {
    const file = event.target.files?.[0];
    if (!file) {
      return;
    }
    const reader = new FileReader();
    reader.onload = async (e) => {
      const content = e.target?.result;
      if (typeof content === 'string') {
        const chunkSize = 400;
        const total = Math.max(1, Math.ceil(content.length / chunkSize));
        if (total > 150) {
          return;
        }
        for (let i = 0; i < total; i++) {
          if (i > 0) {
            await new Promise((r) => setTimeout(r, 50));
          }
          act('import_part', {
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

  return (
    <Window title={'Дубликатор печатных плат'} width={670} height={600}>
      <Window.Content>
        <Section
          title="Сохраненные схемы"
          buttons={
            <>
              <input
                ref={fileInputRef}
                type="file"
                accept=".json,application/json"
                style={{ display: 'none' }}
                onChange={handleFileUpload}
              />
              <Button
                icon="upload"
                onClick={() => fileInputRef.current?.click()}
              >
                Импорт
              </Button>
            </>
          }
        />
        <Box>
          {Object.values(designs).length === 0 && (
            <Stack.Item mt={1} fontSize={1}>
              <NoticeBox info>Сохранённые схемы отсутствуют.</NoticeBox>
            </Stack.Item>
          )}
          {Object.values(designs).map((design) => (
            <Section key={design.id} style={{ position: 'relative' }}>
              <DmIcon
                icon={design.icon}
                icon_state={design.IconState}
                style={{
                  verticalAlign: 'middle',
                  width: '32px',
                  margin: '0px',
                  marginLeft: '0px',
                }}
              />
              <Button
                mr={1}
                icon="hammer"
                tooltip={design.desc}
                onClick={() =>
                  act('print', {
                    designId: design.id,
                  })
                }
              >
                {toTitleCase(design.name)}
              </Button>

              <Box style={{ display: 'inline' }}>
                {(design.cost &&
                  Object.keys(design.cost)
                    .map((mat) => `${toTitleCase(mat)}: ${design.cost[mat]}`)
                    .join(', ')) || <Box>Ресурсы для печати не требуются.</Box>}
              </Box>
              <Box
                style={{
                  position: 'absolute',
                  right: '8px',
                  top: '8px',
                  display: 'flex',
                  gap: '5px',
                }}
              >
                <Button icon="save" onClick={() => handleExportClick(design)}>
                  Экспорт
                </Button>
                <Button
                  icon="trash-can"
                  onClick={() =>
                    act('del_design', {
                      designId: design.id,
                    })
                  }
                />
              </Box>
            </Section>
          ))}
        </Box>
      </Window.Content>
    </Window>
  );
};
