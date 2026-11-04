import rclpy
from rclpy.lifecycle import LifecycleNode, TransitionCallbackReturn
from std_msgs.msg import String


class DemoLifecycleNode(LifecycleNode):

    def __init__(self):
        super().__init__('lifecycle_node')
        self.publisher = None
        self.timer = None
        self.count = 0

    def on_configure(self, state):
        self.get_logger().info('Configuring')
        self.publisher = self.create_lifecycle_publisher(
            String, '/lifecycle_chatter', 10)
        self.timer = self.create_timer(1.0, self._publish)
        return TransitionCallbackReturn.SUCCESS

    def on_activate(self, state):
        self.get_logger().info('Activating')
        return super().on_activate(state)

    def on_deactivate(self, state):
        self.get_logger().info('Deactivating')
        return super().on_deactivate(state)

    def on_cleanup(self, state):
        self.get_logger().info('Cleaning up')
        if self.timer is not None:
            self.destroy_timer(self.timer)
            self.timer = None
        if self.publisher is not None:
            self.destroy_publisher(self.publisher)
            self.publisher = None
        return TransitionCallbackReturn.SUCCESS

    def on_shutdown(self, state):
        self.get_logger().info('Shutting down')
        return TransitionCallbackReturn.SUCCESS

    def _publish(self):
        msg = String()
        msg.data = f'lifecycle message #{self.count}'
        self.publisher.publish(msg)
        self.count += 1


def main(args=None):
    rclpy.init(args=args)
    node = DemoLifecycleNode()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
