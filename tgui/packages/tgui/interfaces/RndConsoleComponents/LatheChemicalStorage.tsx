import { Button, LabeledList, Section } from 'tgui-core/components';
import { useBackend } from '../../backend';

type ChemicalStorageData = {
  loaded_chemicals: Chemical[];
} & RndData;

export const LatheChemicalStorage = (_properties: unknown) => {
  const { data, act } = useBackend<ChemicalStorageData>();

  const { loaded_chemicals } = data;

  const lathe = data.menu === 4;

  return (
    <Section title="Хранилище веществ">
      <Button
        icon="trash"
        onClick={() => {
          const action = lathe ? 'disposeallP' : 'disposeallI';
          act(action);
        }}
      >
        Удалить всё
      </Button>

      <LabeledList>
        {loaded_chemicals.map(({ volume, name, id }) => (
          <LabeledList.Item
            label={name}
            key={id}
            buttons={
              <Button
                icon="trash"
                onClick={() => {
                  const action = lathe ? 'disposeP' : 'disposeI';
                  act(action, { id });
                }}
              >
                Удалить
              </Button>
            }
          >
            {volume} ед.
          </LabeledList.Item>
        ))}
      </LabeledList>
    </Section>
  );
};
