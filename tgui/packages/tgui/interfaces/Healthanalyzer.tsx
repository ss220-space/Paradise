import { Box, Button, LabeledList, Section } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { useBackend } from '../backend';
import { TraumaButtons, TraumaDoll, type TraumaSnapshot } from './common/TraumaDoll';
import { Window } from '../layouts';

const DAMAGE_LOCALIZATION_MAP = new Map([
  ['upper body', 'Грудь'],
  ['lower body', 'Живот'],
  ['head', 'Голова'],
  ['left arm', 'Левая рука'],
  ['right arm', 'Правая рука'],
  ['left leg', 'Левая нога'],
  ['right leg', 'Правая нога'],
  ['left foot', 'Левая ступня'],
  ['right foot', 'Правая ступня'],
  ['left hand', 'Левая кисть'],
  ['right hand', 'Правая кисть'],
  ['monkey tail', 'Хвост обезьяны'],
  ['wolpin tail', 'Хвост вульпина'],
  ['unathi tail', 'Хвост унатха'],
  ['tajaran tail', 'Хвост таярана'],
  ['vulpkanin tail', 'Хвост вульпканина'],
  ['vox tail', 'Хвост вокса'],
  ['wryn tail', 'Хвост врина'],
  ['luam wings', 'Крылья луам'],
]);

const BLOOD_TYPE_MAP = new Map([
  ['Diona', 'Диона'],
  ['Human', 'Человек'],
  ['Drask', 'Драск'],
  ['Grey', 'Грей'],
  ['Vulpkanin', 'Вульпакин'],
  ['Tajaran', 'Таяран'],
  ['Skrell', 'Скрелл'],
  ['Nian', 'Ниан'],
  ['Unathi', 'Унатх'],
  ['Kidan', 'Кидан'],
  ['Wryn', 'Врин'],
  ['Vox', 'Вокс'],
]);

type HealthanalyzerData = {
  scan_data: ScanData;
  live?: BooleanLike;
  scan_title: string;
  theme: string;
  advanced: BooleanLike;
  localize: BooleanLike;
};

type ScanData = {
  status: string | number;
  fieldStatus?: string;
  damageLevels?: DamageLevels;
  health: number;
  DRN: BooleanLike;
  timeofdeath: string;
  bodyTemperatureC: number;
  bodyTemperatureF: number;
  coreTemperatureC: number;
  coreTemperatureF: number;
  pulse: number;
  pulse_status: number;
  flowPressure?: number;
  ventilation?: number;
  respiratoryRate?: number;
  ecg?: string;
  cardiacAdvice?: string;
  metabolism?: string;
  saturation?: number | null;
  saturationLabel?: string;
  deliveryLabel?: string;
  oxygenDelivery?: number;
  traumaFindings?: string[];
  traumaDoll?: TraumaSnapshot;
  bloodData: BloodData;
  genes: number;
  timetodefib: number;
  timetodefibText: string;
  heartCondition: string;
  liverCondition: string;
  damageLocalization: DamageLocalization[];
  fractureList: string[];
  infectedList: string[];
  bleedingList: string[];
  extraFacture: BooleanLike;
  extraBleeding: BooleanLike;
  insuranceType: string;
  reqInsurance: number;
  insurance: number;
  brainDamage: number | string;
  brainDead?: BooleanLike;
  bleed: BooleanLike;
  staminaStatus: BooleanLike;
  cloneStatus: number;
  brainWorms: BooleanLike;
  diseases: Disease[];
  reagentList: Reagent[];
  addictionList: Addiction[];
  implantDetect: string[];
  hasIrradiated: string[];
};

type DamageLocalization = {
  name: string;
  burn: number;
  brute: number;
  bleed: number;
  high_bleed: number;
};

type DamageLevels = {
  oxy: number;
  tox: number;
  burn: number;
  brute: number;
};

type BloodData = {
  blood_volume: number;
  blood_percent: number;
  blood_type: string;
  blood_species: string;
};

type Disease = {
  name: string;
  form: string;
  stage: number;
  max_stages: number;
  additional_info: string;
  cure_text: string;
};

type Reagent = {
  name: string;
  volume: number;
  overdosed: boolean;
};

type Addiction = {
  name: string;
  addiction_stage: number;
};

export const Healthanalyzer = (props: unknown) => {
  const { data } = useBackend<HealthanalyzerData>();

  const { scan_data } = data;

  return (
    <Window
      width={500}
      height={450}
      theme={data.theme ? data.theme : ''}
      title={data.scan_title ? data.scan_title : 'Анализатор здоровья'}
    >
      <Window.Content scrollable>
        {(() => {
          if (!scan_data) {
            return (
              <Box textAlign="center" bold>
                Память анализатора здоровья успешно очищена
              </Box>
            );
          }
          const machine = scan_data.status === 'MACHINE';
          const traumaSection = scan_data.traumaDoll && (
            <Section
              title={data.live ? 'Карта повреждений' : 'Сохранённый снимок'}
              buttons={<TraumaButtons live={!!data.live} />}
            >
              {machine && <Box mb={1}>{scan_data.fieldStatus}</Box>}
              {scan_data.cardiacAdvice && <Box mb={1} color="average">{scan_data.cardiacAdvice}</Box>}
              <TraumaDoll snapshot={scan_data.traumaDoll} />
              {!!scan_data.traumaFindings?.length && (
                <details>
                  <summary>Полное заключение</summary>
                  {scan_data.traumaFindings.map((finding) => (
                    <Box key={finding}>{finding}</Box>
                  ))}
                </details>
              )}
            </Section>
          );
          if (machine) {
            return (
              <Box>
                <TopButtons />
                {traumaSection}
              </Box>
            );
          }
          if (scan_data.status === 'ERROR' || scan_data.status === 'FLOOR') {
            return (
              <Box>
                <Section title="Повреждения">
                  <LabeledList>
                    <LabeledList.Item label="Тип повреждений">
                      <Box>
                        <span style={{ color: '#0080ff' }}>Удушье</span> /{' '}
                        <span style={{ color: 'green' }}>Отравление</span> /{' '}
                        <span style={{ color: '#FF8000' }}>Терм.</span> /{' '}
                        <span style={{ color: 'red' }}>Мех.</span>
                      </Box>
                    </LabeledList.Item>
                    <LabeledList.Item label="Степень повреждений">
                      <Box>
                        <span style={{ color: '#0080ff' }}>?</span> -{' '}
                        <span style={{ color: 'green' }}>?</span> -{' '}
                        <span style={{ color: '#FF8000' }}>?</span> -{' '}
                        <span style={{ color: 'red' }}>?</span>
                      </Box>
                    </LabeledList.Item>
                  </LabeledList>
                </Section>
                <Section title="Общее состояние">
                  <LabeledList>
                    <LabeledList.Item label="Оценка здоровья">
                      <Box color="#c51e1e" bold>
                        ОШИБКА
                      </Box>
                    </LabeledList.Item>

                    <LabeledList.Item label="Температура тела">
                      --- °C --- °F
                    </LabeledList.Item>

                    <LabeledList.Item label="Уровень крови">
                      --- %, --- u, тип: ---, кровь расы: ---
                    </LabeledList.Item>

                    <LabeledList.Item label="Пульс">
                      --- уд/мин
                    </LabeledList.Item>

                    <LabeledList.Item label="Гены">
                      Генная структура не обнаружена
                    </LabeledList.Item>
                  </LabeledList>
                </Section>
              </Box>
            );
          } else {
            return (
              <Box>
                <TopButtons />

                {scan_data.damageLevels && (
                  <Section title="Повреждения">
                    <LabeledList>
                      <LabeledList.Item label="Тип повреждений">
                        <Box>
                          <span style={{ color: '#0080ff' }}>Удушье</span> /{' '}
                          <span style={{ color: 'green' }}>Отравление</span> /{' '}
                          <span style={{ color: '#FF8000' }}>Терм.</span> /{' '}
                          <span style={{ color: 'red' }}>Мех.</span>
                        </Box>
                      </LabeledList.Item>
                      <LabeledList.Item label="Степень повреждений">
                        <Box>
                          {scan_data.damageLevels.oxy > 0 ? (
                            <span
                              style={{ color: '#0080ff', fontWeight: 'bold' }}
                            >
                              {scan_data.damageLevels.oxy}
                            </span>
                          ) : (
                            <span style={{ color: '#0080ff' }}>
                              {scan_data.damageLevels.oxy}
                            </span>
                          )}{' '}
                          -{' '}
                          {scan_data.damageLevels.tox > 0 ? (
                            <span style={{ color: 'green', fontWeight: 'bold' }}>
                              {scan_data.damageLevels.tox}
                            </span>
                          ) : (
                            <span style={{ color: 'green' }}>
                              {scan_data.damageLevels.tox}
                            </span>
                          )}{' '}
                          -{' '}
                          {scan_data.damageLevels.burn > 0 ? (
                            <span
                              style={{ color: '#FF8000', fontWeight: 'bold' }}
                            >
                              {scan_data.damageLevels.burn}
                            </span>
                          ) : (
                            <span style={{ color: '#FF8000' }}>
                              {scan_data.damageLevels.burn}
                            </span>
                          )}{' '}
                          -{' '}
                          {scan_data.damageLevels.brute > 0 ? (
                            <span style={{ color: 'red', fontWeight: 'bold' }}>
                              {scan_data.damageLevels.brute}
                            </span>
                          ) : (
                            <span style={{ color: 'red' }}>
                              {scan_data.damageLevels.brute}
                            </span>
                          )}
                        </Box>
                      </LabeledList.Item>
                    </LabeledList>
                  </Section>
                )}

                <Section title="Состояние">
                  <LabeledList>
                    <LabeledList.Item label="Статус">
                      {scan_data.status === 2 ? (
                        <Box color="red" bold>
                          {scan_data.fieldStatus || 'Смерть'}{' '}
                          {!!scan_data.DRN && (
                            <span style={{ fontWeight: 'bold' }}>[НР]</span>
                          )}
                        </Box>
                      ) : scan_data.fieldStatus ? (
                        <Box>{scan_data.fieldStatus}</Box>
                      ) : scan_data.health > 0 ? (
                        <Box>{scan_data.health}% </Box>
                      ) : (
                        <Box color="red" bold>
                          {scan_data.health}%{' '}
                        </Box>
                      )}
                    </LabeledList.Item>

                    {scan_data.status === 2 && (
                      <LabeledList.Item label="Время смерти">
                        {scan_data.timeofdeath}
                      </LabeledList.Item>
                    )}

                    <LabeledList.Item label="Температура тела">
                      {scan_data.bodyTemperatureC} °C (
                      {scan_data.bodyTemperatureF} °F)
                    </LabeledList.Item>

                    <LabeledList.Item label="Внутренняя температура тела">
                      {scan_data.coreTemperatureC} °C (
                      {scan_data.coreTemperatureF} °F)
                    </LabeledList.Item>

                    {scan_data.bloodData && (
                      <LabeledList.Item label="Уровень крови">
                        {scan_data.bloodData.blood_volume <= 501 &&
                          scan_data.bloodData.blood_volume > 346 && (
                            <span style={{ color: 'red', fontWeight: 'bold' }}>
                              НИЗКИЙ{' '}
                            </span>
                          )}
                        {scan_data.bloodData.blood_volume < 346 && (
                          <span style={{ color: 'red', fontWeight: 'bold' }}>
                            КРИТИЧЕСКИЙ{' '}
                          </span>
                        )}
                        {scan_data.bloodData.blood_percent} %,{' '}
                        {scan_data.bloodData.blood_volume} u, тип:{' '}
                        {scan_data.bloodData.blood_type}, кровь расы:{' '}
                        {BLOOD_TYPE_MAP.get(scan_data.bloodData.blood_species)}.
                      </LabeledList.Item>
                    )}

                    {scan_data.flowPressure != null && (
                      <LabeledList.Item label="Перфузионное давление">
                        {scan_data.flowPressure}% нормы
                      </LabeledList.Item>
                    )}
                    {scan_data.ventilation != null && (
                      <>
                        {scan_data.respiratoryRate != null && (
                          <LabeledList.Item label="Самостоятельное дыхание">
                            {scan_data.respiratoryRate} в мин
                          </LabeledList.Item>
                        )}
                        <LabeledList.Item label="Вентиляция">
                          {scan_data.ventilation}% нормы
                        </LabeledList.Item>
                        <LabeledList.Item label={scan_data.saturationLabel ?? 'Насыщение крови кислородом'}>
                          {scan_data.saturation != null
                            ? `${scan_data.saturation}%`
                            : 'нет сигнала'}
                        </LabeledList.Item>
                      </>
                    )}
                    {scan_data.oxygenDelivery != null && (
                      <LabeledList.Item label={scan_data.deliveryLabel ?? 'Доставка кислорода'}>
                        {scan_data.oxygenDelivery}% нормы
                      </LabeledList.Item>
                    )}
                    {scan_data.ecg && (
                      <LabeledList.Item label="ЭКГ">{scan_data.ecg}</LabeledList.Item>
                    )}
                    {scan_data.metabolism && (
                      <LabeledList.Item label="Газообмен и обмен веществ">
                        {scan_data.metabolism}
                      </LabeledList.Item>
                    )}
                    <LabeledList.Item label="Пульс">
                      <span
                        style={{
                          color:
                            scan_data.pulse_status === 2 ? '#0080ff' : 'red',
                        }}
                      >
                        {scan_data.pulse} уд/мин
                      </span>
                    </LabeledList.Item>

                    <LabeledList.Item label="Гены">
                      {scan_data.genes < 40 ? (
                        <Box color="red" bold>
                          Критическая генная нестабильность.
                        </Box>
                      ) : scan_data.genes < 70 ? (
                        <Box color="red" bold>
                          Тяжёлая генная нестабильность.
                        </Box>
                      ) : scan_data.genes < 85 ? (
                        <Box color="red">
                          Незначительная генная нестабильность.
                        </Box>
                      ) : (
                        scan_data.genes > 40 && (
                          <Box>Генная структура стабильна.</Box>
                        )
                      )}
                    </LabeledList.Item>
                  </LabeledList>

                  <StatusInfo />
                </Section>

                {scan_data.status === 2 && (
                  <Section>
                    <Box>
                      <Box textAlign="center" bold color="red">
                        Субъект умер {scan_data.timetodefib} назад
                      </Box>
                      <Box textAlign="center" bold color="red">
                        {scan_data.timetodefibText}
                      </Box>
                    </Box>
                  </Section>
                )}

                {traumaSection}

                {!!scan_data.hasIrradiated && (
                  <Section>
                    <Box textAlign="center" bold color="red">
                      Обнаружено радиационное облучение
                    </Box>
                  </Section>
                )}

                {scan_data.heartCondition === 'CRIT' && (
                  <Section
                    title="Внимание: Критическое состояние!"
                    mt={2}
                    mb={2}
                    color="red"
                  >
                    <LabeledList>
                      <LabeledList.Item label="Название">
                        <Box bold>Остановка сердца</Box>
                      </LabeledList.Item>
                      <LabeledList.Item label="Тип">
                        <Box bold>Сердце пациента остановилось</Box>
                      </LabeledList.Item>
                      <LabeledList.Item label="Стадия">
                        <Box bold>1/1</Box>
                      </LabeledList.Item>
                      <LabeledList.Item label="Лечение">
                        <Box bold>Электрический шок</Box>
                      </LabeledList.Item>
                    </LabeledList>
                  </Section>
                )}

                {data.localize &&
                (!!scan_data.damageLocalization ||
                  !!scan_data.fractureList[0] ||
                  scan_data.infectedList[0] ||
                  scan_data.bleedingList[0] ||
                  !!scan_data.extraFacture) ? (
                  <Section title="Локализация повреждений">
                    {!!scan_data.damageLocalization && (
                      <Box>
                        <LabeledList>
                          {scan_data.damageLocalization.map((local, index) => (
                            <LabeledList.Item
                              key={index}
                              label={DAMAGE_LOCALIZATION_MAP.get(local.name)}
                            >
                              <Box>
                                <span style={{ color: '#FF8000' }}>
                                  {local.burn}
                                </span>{' '}
                                -{' '}
                                <span style={{ color: 'red' }}>
                                  {local.brute}
                                </span>
                              </Box>
                            </LabeledList.Item>
                          ))}
                        </LabeledList>
                      </Box>
                    )}
                    {!!scan_data.fractureList[0] && (
                      <Box>
                        {scan_data.fractureList.map((local, index) => (
                          <Box key={index} color="#c51e1e" mt={1}>
                            Обнаружен перелом в {local}.
                          </Box>
                        ))}
                      </Box>
                    )}
                    {!!scan_data.bleedingList[0] && (
                      <Box>
                        {scan_data.bleedingList.map((local, index) => (
                          <Box key={index} color="#c51e1e" mt={1}>
                            {local}.
                          </Box>
                        ))}
                      </Box>
                    )}
                    {!!scan_data.infectedList[0] && (
                      <Box>
                        {scan_data.infectedList.map((local, index) => (
                          <Box key={index} color="#c51e1e" mt={1}>
                            Обнаружено заражение в {local}.
                          </Box>
                        ))}
                      </Box>
                    )}
                    {!!scan_data.extraFacture && (
                      <Box color="#c51e1e" mt={1}>
                        Обнаружены переломы. Локализация невозможна.
                      </Box>
                    )}
                    {!!scan_data.extraBleeding && (
                      <Box color="#c51e1e" mt={1}>
                        Обнаружено внутреннее кровотечение. Локализация
                        невозможна.
                      </Box>
                    )}
                  </Section>
                ) : (
                  !data.localize &&
                  (!!scan_data.fractureList[0] ||
                    scan_data.infectedList[0] ||
                    !!scan_data.extraFacture ||
                    !!scan_data.extraBleeding) && (
                    <Section title="Дополнительная информация">
                      {!!scan_data.fractureList[0] && (
                        <Box>
                          {scan_data.fractureList.map((local, index) => (
                            <Box key={index} color="#c51e1e" mt={1}>
                              Обнаружен перелом в {local}.
                            </Box>
                          ))}
                        </Box>
                      )}
                      {!!scan_data.bleedingList[0] && (
                        <Box>
                          {scan_data.bleedingList.map((local, index) => (
                            <Box key={index} color="#c51e1e" mt={1}>
                              {local}.
                            </Box>
                          ))}
                        </Box>
                      )}
                      {!!scan_data.infectedList[0] && (
                        <Box>
                          {scan_data.infectedList.map((local, index) => (
                            <Box key={index} color="#c51e1e" mt={1}>
                              Обнаружено заражение в {local}.
                            </Box>
                          ))}
                        </Box>
                      )}
                      {!!scan_data.extraFacture && (
                        <Box color="#c51e1e" mt={1}>
                          Обнаружены переломы. Требуется подробное сканирование.
                        </Box>
                      )}
                      {!!scan_data.extraBleeding && (
                        <Box color="#c51e1e" mt={1}>
                          Обнаружено внутреннее кровотечение. Локализация
                          невозможна.
                        </Box>
                      )}
                    </Section>
                  )
                )}

                {!!scan_data.reagentList && <ReagentList />}

                {!!scan_data.diseases[0] && <DiseasesList />}

                {!!scan_data.addictionList && <AddictionList />}

                {!!scan_data.implantDetect && <ImplantList />}

                <Section title="Страховка">
                  <LabeledList>
                    <LabeledList.Item label="Тип страховки ">
                      {scan_data.insuranceType}
                    </LabeledList.Item>
                    <LabeledList.Item label="Требуемое количество очков страховки">
                      {scan_data.reqInsurance}
                    </LabeledList.Item>
                    {!!scan_data.insurance && (
                      <LabeledList.Item label="Текущее количество очков страховки">
                        {scan_data.insurance}
                      </LabeledList.Item>
                    )}
                  </LabeledList>
                </Section>
              </Box>
            );
          }
        })()}
      </Window.Content>
    </Window>
  );
};

const TopButtons = (props: unknown) => {
  const { act, data } = useBackend<HealthanalyzerData>();

  return (
    <Section textAlign="center">
      <Box nowrap>
        <Button icon="trash" content="Очистить" onClick={() => act('clear')} />
        {data.scan_data?.status !== 'MACHINE' && (
          <Button
            icon="map-marker-alt"
            onClick={() => act('localize')}
            color={data.localize ? '' : 'red'}
          >
            Локализация
          </Button>
        )}
        {!!data.advanced && (
          <Button icon="print" onClick={() => act('print')}>
            Печать отчёта
          </Button>
        )}
        {!!data.advanced && data.scan_data?.status !== 'MACHINE' && (
          <Button icon="file-invoice-dollar" onClick={() => act('insurance')}>
            Списать страховку
          </Button>
        )}
      </Box>
    </Section>
  );
};

const StatusInfo = (props: unknown) => {
  const { data } = useBackend<HealthanalyzerData>();

  const {
    heartCondition,
    brainDamage,
    liverCondition,
    bleed,
    staminaStatus,
    cloneStatus,
    brainWorms,
  } = data.scan_data;

  return (
    <Box>
      {heartCondition === 'LESS' ? (
        <Box color="#d82020" mt={1} bold>
          Сердце не обнаружено.
        </Box>
      ) : (
        heartCondition === 'NECROSIS' && (
          <Box color="#d82020" mt={1} bold>
            Обнаружен некроз сердца.
          </Box>
        )
      )}

      {data.scan_data.brainDead ? (
        <Box color="#c51e1e" mt={1} bold>
          Мозг мёртв
        </Box>
      ) : (brainDamage as number) >= 60 ? (
        <Box color="#c51e1e" mt={1} bold>
          Обнаружено серьёзное повреждение мозга.
        </Box>
      ) : (brainDamage as number) >= 10 ? (
        <Box color="#c51e1e" mt={1}>
          Обнаружено значительное повреждение мозга.
        </Box>
      ) : (
        brainDamage === 'LESS' && (
          <Box color="#c51e1e" mt={1} bold>
            Мозг не обнаружен.
          </Box>
        )
      )}

      {liverCondition === 'LESS' ? (
        <Box color="#d82020" mt={1} bold>
          Печень не обнаружена.
        </Box>
      ) : (
        liverCondition === 'NECROSIS' && (
          <Box color="#d82020" mt={1} bold>
            Обнаружена острая печёночная недостаточность.
          </Box>
        )
      )}

      {!!bleed && (
        <Box color="#c51e1e" mt={1} bold>
          Обнаружено кровотечение!
        </Box>
      )}

      {!!staminaStatus && (
        <Box color="#0080ff" mt={1} bold>
          Обнаружено истощение.
        </Box>
      )}

      {cloneStatus > 30 ? (
        <Box color="#c51e1e" mt={1} bold>
          Обнаружено серьёзное клеточное повреждение!
        </Box>
      ) : (
        cloneStatus > 0 && (
          <Box color="#c51e1e" mt={1}>
            Обнаружено незначительное клеточное повреждение.
          </Box>
        )
      )}

      {!!brainWorms && (
        <Box color="#c51e1e" mt={1} bold>
          Обнаружены отклонения в работе мозга.
        </Box>
      )}
    </Box>
  );
};

const DiseasesList = (props: unknown) => {
  const { data } = useBackend<HealthanalyzerData>();

  const { diseases } = data.scan_data;

  return (
    <Box>
      {diseases.map((disease, index) => (
        <Section
          title={`Внимание: ${disease.form}`}
          mt={2}
          mb={2}
          color="red"
          key={index}
        >
          <LabeledList>
            <LabeledList.Item label="Название">
              <Box bold>{disease.name}</Box>
            </LabeledList.Item>
            <LabeledList.Item label="Тип">
              <Box bold>{disease.additional_info}</Box>
            </LabeledList.Item>
            <LabeledList.Item label="Стадия">
              <Box bold>
                {disease.stage}/{disease.max_stages}
              </Box>
            </LabeledList.Item>
            <LabeledList.Item label="Лечение">
              <Box bold>{disease.cure_text}</Box>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      ))}
    </Box>
  );
};

const ReagentList = (props: unknown) => {
  const { data } = useBackend<HealthanalyzerData>();

  const { reagentList } = data.scan_data;

  return (
    <Section title="Обнаружены вещества">
      <LabeledList>
        {reagentList.map((reagent, index) => (
          <LabeledList.Item label={reagent.name} key={index}>
            <Box>
              {reagent.volume} ед.{' '}
              {!!reagent.overdosed && (
                <Box as="span" color="red" bold>
                  - ПЕРЕДОЗИРОВКА!
                </Box>
              )}
            </Box>
          </LabeledList.Item>
        ))}
      </LabeledList>
    </Section>
  );
};

const AddictionList = (props: unknown) => {
  const { data } = useBackend<HealthanalyzerData>();

  const { addictionList } = data.scan_data;

  return (
    <Section title="Обнаружены зависимости">
      <LabeledList>
        {addictionList.map((addiction, index) => (
          <LabeledList.Item label={addiction.name} key={index}>
            <Box>Стадия: {addiction.addiction_stage}/5</Box>
          </LabeledList.Item>
        ))}
      </LabeledList>
    </Section>
  );
};

const ImplantList = (props: unknown) => {
  const { data } = useBackend<HealthanalyzerData>();

  const { implantDetect } = data.scan_data;

  return (
    <Section title="Обнаружены кибернетические модификации:">
      <LabeledList>
        {implantDetect.map((implant, index) => (
          <Box key={index} ml={1} bold>
            {implant}
          </Box>
        ))}
      </LabeledList>
    </Section>
  );
};
