import rclpy
from rclpy.node import Node
from rclpy.qos import (
    DurabilityPolicy,
    HistoryPolicy,
    QoSProfile,
    ReliabilityPolicy,
)
from std_msgs.msg import String


class QosTalker(Node):

    def __init__(self):
        super().__init__('qos_talker')
        self.declare_parameter('reliability', 'best_effort')
        reliability = self.get_parameter('reliability').value
        policy = (
            ReliabilityPolicy.BEST_EFFORT
            if reliability == 'best_effort'
            else ReliabilityPolicy.RELIABLE
        )
        qos = QoSProfile(
            depth=10,
            history=HistoryPolicy.KEEP_LAST,
            reliability=policy,
            durability=DurabilityPolicy.VOLATILE,
        )
        self.publisher = self.create_publisher(String, '/qos_chatter', qos)
        self.count = 0
        self.create_timer(1.0, self._publish)
        self.get_logger().info(f'QoS reliability: {reliability}')

    def _publish(self):
        msg = String()
        msg.data = f'qos message #{self.count}'
        self.publisher.publish(msg)
        self.count += 1


def main(args=None):
    rclpy.init(args=args)
    node = QosTalker()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
