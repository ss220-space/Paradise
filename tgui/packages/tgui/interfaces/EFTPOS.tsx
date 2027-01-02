import {
  Box,
  Button,
  LabeledList,
  NoticeBox,
  Section,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type UnlockedViewData = {
  transaction_purpose: string;
  transaction_amount: number;
  linked_account: string;
  transaction_paid: boolean;
};

type LockedViewData = {} & UnlockedViewData;

type EFTPOSData = {
  transaction_locked: boolean;
  machine_name: string;
};

export const EFTPOS = (props: unknown) => {
  const { data } = useBackend<EFTPOSData>();
  const { transaction_locked, machine_name } = data;
  return (
    <Window width={800} height={300}>
      <Window.Content>
        <Box italic>
          Этот терминал: {machine_name}. Сообщите этот код при обращении в
          техподдержку "Нанотрейзен".
        </Box>
        {transaction_locked ? <LockedView /> : <UnlockedView />}
      </Window.Content>
    </Window>
  );
};

const LockedView = (props: unknown) => {
  const { act, data } = useBackend<LockedViewData>();
  const {
    transaction_purpose,
    transaction_amount,
    linked_account,
    transaction_paid,
  } = data;
  return (
    <Section title="Текущий платёж" mt={1}>
      <LabeledList>
        <LabeledList.Item label="Назначение платежа">
          {transaction_purpose}
        </LabeledList.Item>
        <LabeledList.Item label="Сумма">
          {/* Ternary required otherwise the 0 is offset weirdly */}
          {transaction_amount ? transaction_amount : '0'}
        </LabeledList.Item>
        <LabeledList.Item label="Счёт получателя">
          {linked_account ? linked_account : 'Не привязан'}
        </LabeledList.Item>
        <LabeledList.Item label="Действия">
          <Button icon="unlock" onClick={() => act('toggle_lock')}>
            {transaction_paid ? 'Завершить' : 'Сбросить (нужен код)'}
          </Button>
        </LabeledList.Item>
      </LabeledList>
      <NoticeBox mt={1}>
        <Button icon="id-card" mr={2} onClick={() => act('scan_card')}>
          ------
        </Button>
        {transaction_paid
          ? 'Платёж успешно проведён.'
          : 'Проведите ID-картой, чтобы совершить платёж.'}
      </NoticeBox>
    </Section>
  );
};

const UnlockedView = (props: unknown) => {
  const { act, data } = useBackend<UnlockedViewData>();
  const { transaction_purpose, transaction_amount, linked_account } = data;
  return (
    <Section title="Настройки платежа" mt={1}>
      <LabeledList>
        <LabeledList.Item label="Назначение платежа">
          <Button icon="edit" onClick={() => act('trans_purpose')}>
            {transaction_purpose}
          </Button>
        </LabeledList.Item>
        <LabeledList.Item label="Сумма">
          <Button
            // Ternary required otherwise the 0 is offset weirdly
            icon="edit"
            onClick={() => act('trans_value')}
          >
            {transaction_amount ? transaction_amount : '0'}
          </Button>
        </LabeledList.Item>
        <LabeledList.Item label="Счёт получателя">
          <Button icon="edit" onClick={() => act('link_account')}>
            {linked_account ? linked_account : 'Не привязан'}
          </Button>
        </LabeledList.Item>
        <LabeledList.Item label="Действия">
          <Button icon="lock" onClick={() => act('toggle_lock')}>
            Подтвердить платёж
          </Button>
          <Button icon="key" onClick={() => act('change_code')}>
            Изменить код доступа
          </Button>
          <Button
            tooltip="Требуется доступ капитана, главы персонала или ЦентКома"
            icon="sync-alt"
            onClick={() => act('reset')}
          >
            Сбросить код доступа
          </Button>
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};
