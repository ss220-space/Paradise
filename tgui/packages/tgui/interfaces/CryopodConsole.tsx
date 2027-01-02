import {
  Button,
  Collapsible,
  LabeledList,
  NoticeBox,
  Section,
} from 'tgui-core/components';
import { decodeHtmlEntities, toTitleCase } from 'tgui-core/string';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type CryopodConsoleData = {
  account_name: string;
  allow_items: boolean;
  frozen_crew: Crew[];
  frozen_items: Item[];
};

type Crew = {
  name: string;
  rank: string;
};

type Item = {
  display_name?: string;
  name: string;
  uid: string;
};

export const CryopodConsole = (props: unknown) => {
  const { data } = useBackend<CryopodConsoleData>();
  const { account_name, allow_items } = data;

  return (
    <Window width={400} height={480}>
      <Window.Content>
        <Section title={`Hello, ${account_name || '[REDACTED]'}!`}>
          This automated cryogenic freezing unit will safely store your
          corporeal form until your next assignment.
        </Section>
        <CrewList />
        {!!allow_items && <ItemList />}
      </Window.Content>
    </Window>
  );
};

const CrewList = (props: unknown) => {
  const { data } = useBackend<CryopodConsoleData>();
  const { frozen_crew } = data;

  return (
    <Collapsible title="Stored Crew">
      {!frozen_crew.length ? (
        <NoticeBox>No stored crew!</NoticeBox>
      ) : (
        <Section scrollable>
          <LabeledList>
            {frozen_crew.map((person, index) => (
              <LabeledList.Item key={index} label={person.name}>
                {person.rank}
              </LabeledList.Item>
            ))}
          </LabeledList>
        </Section>
      )}
    </Collapsible>
  );
};

const ItemList = (props: unknown) => {
  const { act, data } = useBackend<CryopodConsoleData>();
  const { frozen_items } = data;

  const replaceItemName = (item: string) => {
    let itemName = item.toString();
    if (itemName.startsWith('the ')) {
      itemName = itemName.slice(4, itemName.length);
    }
    return toTitleCase(itemName);
  };

  return (
    <Collapsible title="Stored Items">
      {!frozen_items.length ? (
        <NoticeBox>No stored items!</NoticeBox>
      ) : (
        <>
          <Section scrollable>
            <LabeledList>
              {frozen_items.map((item) => (
                <LabeledList.Item
                  key={item.uid}
                  label={
                    item.display_name
                      ? decodeHtmlEntities(item.display_name)
                      : replaceItemName(item.name)
                  }
                  buttons={
                    <Button
                      icon="arrow-down"
                      mr={1}
                      onClick={() => act('one_item', { item: item.uid })}
                    >
                      Drop
                    </Button>
                  }
                />
              ))}
            </LabeledList>
          </Section>
          <Button color="red" onClick={() => act('all_items')}>
            Drop All Items
          </Button>
        </>
      )}
    </Collapsible>
  );
};
