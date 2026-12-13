import { Button } from 'tgui-core/components';
import { useBackend } from '../../backend';
import { setupTraumaTips } from 'common/trauma/tips';

setupTraumaTips();

export function TraumaButtons({
  live = true,
  patient,
}: {
  live?: boolean;
  patient?: string;
}) {
  const { act } = useBackend();
  return (
    <>
      <Button icon="comment-medical" onClick={() => act('output', { patient })}>ВЫВОД</Button>
      <Button icon="up-right-from-square" disabled={!live} onClick={() => act('window', { patient })}>В окне</Button>
    </>
  );
}

const zoneNames: Record<string, string> = {
  general: 'Общие признаки',
  head: 'Голова',
  chest: 'Грудь',
  groin: 'Живот',
  l_arm: 'Левая рука',
  r_arm: 'Правая рука',
  l_leg: 'Левая нога',
  r_leg: 'Правая нога',
  l_hand: 'Левая кисть',
  r_hand: 'Правая кисть',
  l_foot: 'Левая ступня',
  r_foot: 'Правая ступня',
  wing: 'Крылья',
  tail: 'Хвост',
};

type TraumaSign = {
  zone: string;
  target?: string;
  ready?: boolean;
  title: string;
  symbol: string;
  tone: 'warning' | 'danger' | 'treated' | 'unknown';
  badge?: string;
};

export type TraumaSnapshot = {
  parts?: Record<string, string>;
  robotic?: Record<string, boolean>;
  limbs: Record<string, number>;
  regions?: { zone: string; short: string; side: number; row: number }[];
  marks: (TraumaSign & {
    x?: number;
    y?: number;
    row: number;
    side?: number;
    slot?: number;
  })[];
  extra: TraumaSign[];
  height: number;
};

function TraumaIcon({ mark, onUse }: { mark: TraumaSign; onUse?: () => void }) {
  return (
    <span
      className={`TraumaDoll__icon TraumaDoll--${mark.tone}${mark.ready ? ' TraumaDoll--ready' : ''}`}
      onClick={onUse}
      tabIndex={onUse ? 0 : undefined}
      onKeyDown={(e) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          onUse?.();
        }
      }}
      data-trauma-info={mark.title}
      aria-label={mark.title}
      role={onUse ? "button" : "img"}
    >
      <span className={`TraumaDoll__glyph icon--${mark.symbol}`} />
      {mark.badge && <span className={`TraumaDoll__badge icon--${mark.badge}`} />}
    </span>
  );
}

export function TraumaDoll({
  snapshot,
  patient,
}: {
  snapshot: TraumaSnapshot;
  patient?: string;
}) {
  const { act } = useBackend();
  const useSite = (zone: string, target?: string) => {
    const part = snapshot.parts?.[zone];
    return part && target ? () => act('treat', { part, target, patient }) : undefined;
  };
  const dense = !!snapshot.regions?.length;
  return (
    <div className={dense ? 'TraumaDoll TraumaDoll--dense' : 'TraumaDoll'}>
      <div className="TraumaDoll__body" style={{ height: snapshot.height }}>
        {Object.entries(snapshot.limbs).map(([zone, level]) => {
          const robotic = snapshot.robotic?.[zone];
          const label = zoneNames[zone] ?? zone;
          const detail = level === -1 ? ' — отсутствует' : robotic ? ' — механическая часть' : '';
          return (
            <span
              key={zone}
              className={`TraumaDoll__part part--${zone} level--${level}${robotic ? ' part--robotic' : ''}`}
              onClick={useSite(zone, 'limb')}
              data-operable={snapshot.parts?.[zone] ? 'true' : undefined}
              title={label + detail}
            />
          );
        })}
        {snapshot.regions?.map(({ zone, short, side, row }) => (
          <span
            key={zone}
            className="TraumaDoll__region"
            title={zoneNames[zone] ?? zone}
            data-short={short}
            style={{ '--side': side, '--row': `${row}px` } as React.CSSProperties}
          >
            {zoneNames[zone] ?? zone}
          </span>
        ))}
        {snapshot.marks.map((mark, i) => (
          <span
            key={i}
            className={`TraumaDoll__site TraumaDoll--${mark.tone}`}
            style={
              {
                '--x': mark.x,
                '--side': mark.side ?? ((mark.x ?? 0) > 0 ? 1 : -1),
                '--slot': mark.slot,
                '--y': mark.y == null ? undefined : `${mark.y}px`,
                '--row': `${mark.row}px`,
              } as React.CSSProperties
            }
          >
            {mark.x != null && (
              <span
                className={`TraumaDoll__point icon--${mark.symbol}`}
                data-trauma-info={mark.title}
                data-operable={mark.ready ? 'true' : undefined}
                onClick={useSite(mark.zone, mark.target)}
              />
            )}
            <TraumaIcon mark={mark} onUse={useSite(mark.zone, mark.target)} />
          </span>
        ))}
      </div>
      {!!snapshot.extra.length && (
        <div className="TraumaDoll__extra">
          {snapshot.extra.map((mark, i) => (
            <TraumaIcon key={i} mark={mark} />
          ))}
        </div>
      )}
    </div>
  );
}
