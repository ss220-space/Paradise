import { Box, Button, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type Data = {
  has_soul: BooleanLike;
  subject: string;
  subject_text: string;
  target_name: string;
  devil_name: string;
  signed: BooleanLike;
};

export const InfernalContract = (props) => {
  const { act, data } = useBackend<Data>();
  const { has_soul, subject, subject_text, target_name, devil_name, signed } =
    data;

  const bgUrl = resolveAsset('contract_background.png');

  return (
    <Window title={`Адский контракт ${subject}`} width={400} height={520}>
      <Window.Content
        style={{
          backgroundImage: `url("${bgUrl}")`,
          backgroundSize: 'cover',
          backgroundPosition: 'center',
          backgroundColor: '#e8d098',
          color: '#600A0A',
          fontFamily: "'Old English Text MT', 'Times New Roman', serif",
        }}
      >
        <Stack
          vertical
          fill
          align="center"
          justify="center"
          p={3}
          textAlign="center"
        >
          {!has_soul ? (
            <Stack.Item>
              <Box fontSize="16px" lineHeight={1.5} bold>
                Бездушные существа не могут видеть условия данного договора.
                <br />
                <br />
                Данный контракт гарантирует, что обещанное в нём благо будет
                получено подписавшим его существом.
              </Box>
            </Stack.Item>
          ) : (
            <>
              <Stack.Item mb={2.5}>
                <Box fontSize="24px" bold>
                  Контракт {subject}
                </Box>
              </Stack.Item>

              <Stack.Item mb={3}>
                <Box fontSize="16px" lineHeight={1.5}>
                  Я, <b>{target_name}</b>, будучи в здравом уме, добровольно
                  отдаю свою душу в адские глубины через агента{' '}
                  <b>{devil_name}</b>
                  {subject_text}. Я осознаю, что после моей смерти моя душа
                  попадёт в адские глубины, а моё тело не может быть воскрешено,
                  клонировано или иным образом возвращено к жизни. Я также
                  понимаю, что это предотвратит использование моего мозга в НКИ.
                </Box>
              </Stack.Item>

              <Stack.Item>
                <Box fontSize="16px" mb={1}>
                  Подписано,
                </Box>
                {signed ? (
                  <Box
                    fontSize="22px"
                    color="#960f0f"
                    italic
                    style={{
                      fontFamily: "'Segoe Script', cursive",
                      textDecoration: 'underline',
                    }}
                  >
                    {target_name || 'Анонимно'}
                  </Box>
                ) : (
                  <Button
                    onClick={() => act('sign')}
                    style={{
                      fontSize: '18px',
                      color: '#ffffff',
                      backgroundColor: '#600A0A',
                      padding: '8px 20px',
                      borderRadius: '5px',
                      boxShadow: '0 0 10px rgba(255, 0, 0, 0.8)',
                    }}
                  >
                    Подписать кровью
                  </Button>
                )}
              </Stack.Item>
            </>
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};
