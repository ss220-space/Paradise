import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  ImageButton,
  Input,
  Section,
  Stack,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import '../styles/interfaces/DresserPicker.scss';

const categories = [
  { id: 'underwear', name: 'Нижнее бельё' },
  { id: 'undershirt', name: 'Нательные майки' },
  { id: 'socks', name: 'Носки и чулки' },
] as const;

type Category = (typeof categories)[number]['id'];

type StyleOption = {
  id: string;
  name: string;
  category: Category;
  icon?: string;
  icon_state?: string;
  colorable: boolean;
  nude: boolean;
  species_preview_missing?: boolean;
};

type Data = {
  options: StyleOption[];
  equipped?: Record<Category, string>;
};

export const DresserPicker = () => {
  const { act, data } = useBackend<Data>();
  const { options = [], equipped } = data;
  const [category, setCategory] = useState<Category>('underwear');
  const [selected, setSelected] = useState<string>(equipped?.underwear ?? '');
  const [search, setSearch] = useState('');
  const searchTerm = search.trim().toLowerCase();
  const matchingOptions = options.filter(
    (option) =>
      option.category === category &&
      (option.name.toLowerCase().includes(searchTerm) ||
        option.id
          .slice(option.category.length + 1)
          .toLowerCase()
          .includes(searchTerm)),
  );
  const chosen = matchingOptions.find((option) => option.id === selected);

  return (
    <Window width={560} height={600} title="Комод">
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Stack>
              {categories.map((entry) => (
                <Stack.Item key={entry.id} grow>
                  <Button
                    fluid
                    selected={category === entry.id}
                    onClick={() => {
                      setCategory(entry.id);
                      setSelected(equipped?.[entry.id] ?? '');
                      setSearch('');
                    }}
                  >
                    {entry.name}
                  </Button>
                </Stack.Item>
              ))}
            </Stack>
          </Stack.Item>
          <Stack.Item>
            <Input
              fluid
              placeholder="Поиск..."
              value={search}
              onChange={setSearch}
            />
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable title="Доступные варианты">
              {matchingOptions.map((option) => (
                <ImageButton
                  key={option.id}
                  className="DresserPicker__style"
                  dmIcon={option.icon}
                  dmIconState={option.icon_state}
                  fallbackIcon={option.nude ? 'ban' : 'question'}
                  selected={option.id === selected}
                  onClick={() => setSelected(option.id)}
                  tooltip={
                    option.species_preview_missing
                      ? `${option.name}. Образец: для вашей расы спрайт отсутствует.`
                      : option.name
                  }
                  imageSize={64}
                >
                  {option.name}
                </ImageButton>
              ))}
              {!matchingOptions.length && (
                <Box color="label">Нет подходящих вариантов.</Box>
              )}
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Stack align="center">
              <Stack.Item grow>
                {chosen ? chosen.name : 'Выберите вариант'}
                {chosen?.colorable && (
                  <Box color="label">
                    <Icon name="palette" /> Цвет выбирается после подтверждения
                  </Box>
                )}
                {chosen?.species_preview_missing && (
                  <Box color="average">
                    У выбранного варианта нет спрайта для вашей расы.
                  </Box>
                )}
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="check"
                  color="good"
                  disabled={!chosen}
                  onClick={() => chosen && act('submit', { entry: chosen.id })}
                >
                  Выбрать
                </Button>
                <Button icon="times" onClick={() => act('cancel')}>
                  Отмена
                </Button>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
