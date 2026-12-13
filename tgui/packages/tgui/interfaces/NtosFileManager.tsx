import { Button, Section, Table } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';

type FileEntry = {
  name: string;
  type: string;
  size: number;
  undeletable: BooleanLike;
  alert_able: BooleanLike;
  alert_silenced: BooleanLike;
};

type NtosFileManagerData = {
  usbconnected: BooleanLike;
  files: FileEntry[];
  usbfiles: FileEntry[];
};

export const NtosFileManager = (props) => {
  const { act, data } = useBackend<NtosFileManagerData>();
  const { usbconnected, files = [], usbfiles = [] } = data;
  return (
    <NtosWindow>
      <NtosWindow.Content scrollable>
        <Section>
          <FileTable
            files={files}
            usbconnected={usbconnected}
            onUpload={(file) => act('PRG_copytousb', { name: file })}
            onDelete={(file) => act('PRG_deletefile', { name: file })}
            onRename={(file, newName) =>
              act('PRG_renamefile', {
                name: file,
                new_name: newName,
              })
            }
            onToggleSilence={(file) => act('PRG_togglesilence', { name: file })}
          />
        </Section>
        {usbconnected && (
          <Section title="Диск данных">
            <FileTable
              usbmode
              files={usbfiles}
              usbconnected={usbconnected}
              onUpload={(file) => act('PRG_copyfromusb', { name: file })}
              onDelete={(file) => act('PRG_usbdeletefile', { name: file })}
              onRename={(file, newName) =>
                act('PRG_usbrenamefile', {
                  name: file,
                  new_name: newName,
                })
              }
            />
          </Section>
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};

type FileTableProps = {
  files: FileEntry[];
  usbconnected: BooleanLike;
  usbmode?: BooleanLike;
  onUpload: (file: string) => void;
  onDelete: (file: string) => void;
  onRename: (file: string, newName: string) => void;
  onToggleSilence?: (file: string) => void;
};

const FileTable = (props: FileTableProps) => {
  const {
    files = [],
    usbconnected,
    usbmode,
    onUpload,
    onDelete,
    onRename,
    onToggleSilence,
  } = props;
  return (
    <Table>
      <Table.Row header>
        <Table.Cell>Файл</Table.Cell>
        <Table.Cell collapsing>Тип</Table.Cell>
        <Table.Cell collapsing>Размер</Table.Cell>
      </Table.Row>
      {files.map((file) => (
        <Table.Row key={file.name} className="candystripe">
          <Table.Cell>
            {!file.undeletable ? (
              <Button.Input
                fluid
                value={file.name}
                onCommit={(value) => onRename(file.name, value)}
              />
            ) : (
              file.name
            )}
          </Table.Cell>
          <Table.Cell>{file.type}</Table.Cell>
          <Table.Cell>{file.size}</Table.Cell>
          <Table.Cell collapsing>
            {!!file.alert_able && (
              <Button
                icon={file.alert_silenced ? 'bell-slash' : 'bell'}
                color={file.alert_silenced ? 'red' : 'default'}
                tooltip={
                  file.alert_silenced
                    ? 'Включить уведомления'
                    : 'Отключить уведомления'
                }
                onClick={() => onToggleSilence!(file.name)}
              />
            )}
            {!file.undeletable && (
              <>
                <Button.Confirm
                  icon="trash"
                  confirmIcon="times"
                  confirmContent=""
                  tooltip="Удалить"
                  onClick={() => onDelete(file.name)}
                />
                {!!usbconnected &&
                  (usbmode ? (
                    <Button
                      icon="download"
                      tooltip="Скопировать с диска"
                      onClick={() => onUpload(file.name)}
                    />
                  ) : (
                    <Button
                      icon="upload"
                      tooltip="Скопировать на диск"
                      onClick={() => onUpload(file.name)}
                    />
                  ))}
              </>
            )}
          </Table.Cell>
        </Table.Row>
      ))}
    </Table>
  );
};
