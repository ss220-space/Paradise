import { Dimmer, Flex, Icon } from 'tgui-core/components';

type OperatingProps = {
  /**
   * Is the machine currently operating
   */
  operating: boolean;
  /**
   * The name of the machine
   */
  name: string;
  /** Optional localized processing message. */
  message?: string;
};

/**
 * Shows a spinner while a machine is processing
 * @property {OperatingProps} props
 */
export const Operating = (props: OperatingProps) => {
  const { operating, name, message } = props;
  if (operating) {
    return (
      <Dimmer>
        <Flex mb="30px">
          <Flex.Item bold color="silver" textAlign="center">
            <Icon name="spinner" spin size={4} mb="15px" />
            <br />
            {message ?? `The ${name} is processing...`}
          </Flex.Item>
        </Flex>
      </Dimmer>
    );
  }
};
