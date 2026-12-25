import {
  Box,
  Button,
  DmIcon,
  Dimmer,
  Icon,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type CraftCategory = {
  name: string;
  icon: string;
};

type Requirement = {
  name: string;
  icon: string;
  icon_state: string;
  amount: number;
};

type CraftRecipe = {
  ref: string;
  name: string;
  desc: string;
  icon: string;
  icon_state: string;
  materials: Requirement[];
  tools: Requirement[];
  missing: string[];
  can_craft: boolean;
};

type PersonalCraftingData = {
  busy: boolean;
  display_craftable_only: boolean;
  categories: CraftCategory[];
  viewing_category: number;
  subcategories: string[];
  viewing_subcategory: number;
  recipes: CraftRecipe[];
};

export const PersonalCrafting = (_props: unknown) => {
  const { act, data } = useBackend<PersonalCraftingData>();
  const {
    busy,
    display_craftable_only,
    categories,
    viewing_category,
    subcategories,
    viewing_subcategory,
    recipes,
  } = data;
  const shownRecipes = display_craftable_only
    ? recipes.filter((recipe) => recipe.can_craft)
    : recipes;

  return (
    <Window width={920} height={560}>
      <Window.Content>
        <Stack fill>
          <Stack.Item width="180px">
            <Section fill>
              <Stack vertical>
                {categories.map((category, index) => (
                  <Stack.Item key={category.name}>
                    <Button
                      fluid
                      icon={category.icon}
                      selected={index + 1 === viewing_category}
                      onClick={() =>
                        act('set_category', { category: index + 1 })
                      }
                    >
                      {category.name}
                    </Button>
                  </Stack.Item>
                ))}
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Stack fill vertical>
              {subcategories.length > 0 && (
                <Stack.Item>
                  <Tabs>
                    {subcategories.map((subcategory, index) => (
                      <Tabs.Tab
                        key={subcategory}
                        selected={index + 1 === viewing_subcategory}
                        onClick={() =>
                          act('set_subcategory', { subcategory: index + 1 })
                        }
                      >
                        {subcategory}
                      </Tabs.Tab>
                    ))}
                  </Tabs>
                </Stack.Item>
              )}
              <Stack.Item grow>
                <Section
                  fill
                  scrollable
                  title={categories[viewing_category - 1]?.name}
                  buttons={
                    <Button
                      icon={display_craftable_only ? 'check-square-o' : 'square-o'}
                      selected={display_craftable_only}
                      onClick={() => act('toggle_recipes')}
                    >
                      Только доступные
                    </Button>
                  }
                >
                  {shownRecipes.length === 0 && (
                    <NoticeBox info>Нет доступных рецептов.</NoticeBox>
                  )}
                  {shownRecipes.map((recipe) => (
                    <RecipeCard key={recipe.ref} recipe={recipe} busy={busy} />
                  ))}
                </Section>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
      {!!busy && (
        <Dimmer fontSize="32px">
          <Icon name="cog" spin />
          {' Идёт крафт'}
        </Dimmer>
      )}
    </Window>
  );
};

type RecipeCardProps = {
  recipe: CraftRecipe;
  busy: boolean;
};

const RecipeCard = (props: RecipeCardProps) => {
  const { act } = useBackend<PersonalCraftingData>();
  const { recipe, busy } = props;
  return (
    <Section>
      <Stack>
        <Stack.Item>
          <DmIcon
            icon={recipe.icon}
            icon_state={recipe.icon_state}
            style={{ width: '48px', height: '48px' }}
          />
        </Stack.Item>
        <Stack.Item grow>
          <Box bold fontSize="1.1em">
            {recipe.name}
          </Box>
          <Box color="label" mb={0.5}>
            {recipe.desc}
          </Box>
          {recipe.materials.length > 0 && (
            <Box mb={0.5}>
              <Box inline color="label" mr={0.5}>
                Ресурсы:
              </Box>
              {recipe.materials.map((material, index) => (
                <RequirementTile
                  key={`${index}-${material.name}`}
                  requirement={material}
                  showAmount
                />
              ))}
            </Box>
          )}
          {recipe.tools.length > 0 && (
            <Box>
              <Box inline color="label" mr={0.5}>
                Инструменты:
              </Box>
              {recipe.tools.map((tool, index) => (
                <RequirementTile
                  key={`${index}-${tool.name}`}
                  requirement={tool}
                />
              ))}
            </Box>
          )}
        </Stack.Item>
        <Stack.Item width="150px">
          <Button
            fluid
            icon="hammer"
            selected={recipe.can_craft}
            disabled={!recipe.can_craft || busy}
            tooltip={
              recipe.can_craft ? undefined : `Не хватает: ${recipe.missing.join(', ')}`
            }
            onClick={() => act('make', { make: recipe.ref })}
          >
            Крафт
          </Button>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

type RequirementTileProps = {
  requirement: Requirement;
  showAmount?: boolean;
};

const RequirementTile = (props: RequirementTileProps) => {
  const { requirement, showAmount } = props;
  return (
    <Button
      color="transparent"
      tooltip={requirement.name}
      tooltipPosition="bottom"
      mr={0.5}
      mb={0.5}
    >
      <DmIcon
        icon={requirement.icon}
        icon_state={requirement.icon_state}
        style={{ width: '32px', height: '32px', verticalAlign: 'middle' }}
      />
      {!!showAmount && <Box inline bold ml={0.25}>x{requirement.amount}</Box>}
    </Button>
  );
};
