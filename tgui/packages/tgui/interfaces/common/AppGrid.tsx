import type { ReactNode } from 'react';
import { Box, Button } from 'tgui-core/components';

export const AppGrid = ({
  children,
  large,
}: {
  children: ReactNode;
  large?: boolean;
}) => (
  <Box
    style={{
      display: 'grid',
      gridTemplateColumns: large
        ? 'repeat(auto-fill, minmax(7.5rem, 1fr))'
        : 'repeat(auto-fit, minmax(6rem, 1fr))',
      gap: '0.8rem 0.6rem',
      justifyItems: 'center',
    }}
  >
    {children}
  </Box>
);

const APP_ICON_SIZE = '4.4rem';
const APP_BUTTON_WIDTH = '7.2rem';
const APP_TEXT_SIZE = 'var(--app-label, 1rem)';
const APP_ICON_FONT_SIZE = 'var(--app-icon, 2rem)';

export const AppIcon = ({
  app,
  isNotifying,
  onClick,
}: {
  app: { name: string; icon: string; notify_icon?: string };
  isNotifying: boolean;
  onClick: () => void;
}) => {
  const rawIconName =
    isNotifying && app.notify_icon ? app.notify_icon : app.icon;
  const iconName = rawIconName || 'cube';

  return (
    <Button
      color="transparent"
      onClick={onClick}
      width={APP_BUTTON_WIDTH}
      p={0.35}
      style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
      }}
    >
      <Box
        width={APP_ICON_SIZE}
        height={APP_ICON_SIZE}
        mb={0.4}
        style={{
          borderRadius: '0.9rem',
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          justifyContent: 'center',
          margin: '0 auto',
        }}
      >
        <i
          className={`fa fa-${iconName}`}
          style={{
            fontSize: APP_ICON_FONT_SIZE,
            color: isNotifying ? '#ffcf54' : 'var(--app-color, #fff)',
          }}
        />
      </Box>

      <Box
        width="100%"
        color="var(--app-color, #ddd)"
        textAlign="center"
        lineHeight={1.2}
        fontSize={APP_TEXT_SIZE}
        overflow="hidden"
        minHeight={2.4}
        maxHeight="var(--app-height, 3.4rem)"
        style={{
          whiteSpace: 'normal',
          wordBreak: 'break-word',
          margin: '0 auto',
        }}
      >
        {app.name}
      </Box>
    </Button>
  );
};
