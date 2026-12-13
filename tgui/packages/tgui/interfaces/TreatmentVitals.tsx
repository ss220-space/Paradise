import { LabeledList } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

export type TreatmentReadout = {
  condition: string;
  perfusion: number;
  delivery: number;
  wounds: number;
  unprepared: number;
  bleeding: BooleanLike;
  metabolites: number;
};

export function TreatmentVitals({ data }: { data: TreatmentReadout }) {
  return (
    <>
      <LabeledList.Item label="Перфузионное давление">
        {data.perfusion}%
      </LabeledList.Item>
      <LabeledList.Item
        label="Снабжение тканей"
        color={data.delivery < 55 ? 'bad' : undefined}
      >
        {data.delivery}%
      </LabeledList.Item>
      <LabeledList.Item label="Раны" color={data.bleeding ? 'bad' : undefined}>
        {data.wounds} · требуют обработки {data.unprepared}
        {!!data.bleeding && ' · кровотечение'}
      </LabeledList.Item>
      <LabeledList.Item label="Метаболиты">
        {data.metabolites} ед.
      </LabeledList.Item>
    </>
  );
}
