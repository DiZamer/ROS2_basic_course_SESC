import rclpy
from rclpy.node import Node
from rclpy.time import Time
from tf2_ros import Buffer, TransformListener


class FrameListener(Node):

    def __init__(self):
        super().__init__('frame_listener')
        self.buffer = Buffer()
        self.listener = TransformListener(self.buffer, self)
        self.create_timer(1.0, self._lookup)

    def _lookup(self):
        try:
            transform = self.buffer.lookup_transform(
                'world', 'lidar_link', Time())
        except Exception as exc:
            self.get_logger().warn(f'Transform unavailable: {exc}')
            return
        translation = transform.transform.translation
        self.get_logger().info(
            f'world -> lidar_link: '
            f'x={translation.x:.2f}, y={translation.y:.2f}, '
            f'z={translation.z:.2f}'
        )


def main(args=None):
    rclpy.init(args=args)
    node = FrameListener()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
