import { Box, LabeledList, Section } from 'tgui-core/components';
import { useBackend } from '../../backend';

type SupplyRecordsData = {
  supply: SupplyRecord;
};

type SupplyRecord = {
  shuttle_loc: string;
  shuttle_time: string;
  shuttle_moving: boolean;
  approved: Request[];
  approved_count: number;
  requests: Request[];
  requests_count: number;
};

type Request = {
  Number: number;
  Name: string;
  ApprovedBy: string;
  OrderedBy: string;
};

export const pda_supplyrecords = (props: unknown) => {
  const { data } = useBackend<SupplyRecordsData>();
  const { supply } = data;
  const {
    shuttle_loc,
    shuttle_time,
    shuttle_moving,
    approved,
    approved_count,
    requests,
    requests_count,
  } = supply;

  return (
    <Box>
      <LabeledList>
        <LabeledList.Item label="Шаттл снабжения">
          {shuttle_moving ? (
            <Box>В пути {shuttle_time}</Box>
          ) : (
            <Box>{shuttle_loc}</Box>
          )}
        </LabeledList.Item>
      </LabeledList>
      <Section mt={1} title="Заявки">
        {requests_count > 0 &&
          requests.map((o) => (
            <Box key={o.Number}>
              #{o.Number} - &quot;{o.Name}&quot; для &quot;{o.OrderedBy}&quot;
            </Box>
          ))}
      </Section>
      <Section title="Одобренные заказы">
        {approved_count > 0 &&
          // By the way, ApprovedBy is actually the
          // person who ordered it
          // You can really see the copypaste in cargo code
          approved.map((o) => (
            <Box key={o.Number}>
              #{o.Number} - &quot;{o.Name}&quot; для &quot;{o.ApprovedBy}&quot;
            </Box>
          ))}
      </Section>
    </Box>
  );
};
