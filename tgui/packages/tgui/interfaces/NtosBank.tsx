import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';
import { BankContent, type Page, type RaingorBankData } from './PDA/pda_bank';

export const NtosBank = () => {
  const {
    act,
    data: { bank },
  } = useBackend<{ bank: RaingorBankData & { page: Page; token: string } }>();
  return (
    <NtosWindow width={580} height={850} theme="brg">
      <NtosWindow.Content>
        {bank && (
          <BankContent
            key={bank.token}
            data={bank}
            page={bank.page}
            setPage={(page) => act('bank_page', { page, token: bank.token })}
          />
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
