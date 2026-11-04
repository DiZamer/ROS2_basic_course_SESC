import json

import rclpy
from rclpy.node import Node
from std_msgs.msg import String


class PerceptionGate(Node):

    def __init__(self):
        super().__init__('perception_gate')
        self.declare_parameter('min_confidence', 0.7)
        self.declare_parameter('allowed_labels', ['person', 'box'])
        self.publisher = self.create_publisher(
            String, '/safety_decision', 10)
        self.subscription = self.create_subscription(
            String, '/perception_fact', self._on_fact, 10)
        self.get_logger().info('Perception gate ready')

    def _on_fact(self, msg):
        try:
            fact = json.loads(msg.data)
        except json.JSONDecodeError:
            self._reject('invalid_json')
            return

        label = fact.get('label', '')
        confidence = float(fact.get('confidence', 0.0))
        allowed = self.get_parameter('allowed_labels').value
        minimum = float(self.get_parameter('min_confidence').value)

        if label not in allowed:
            self._reject(f'blocked_label:{label}')
            return
        if confidence < minimum:
            self._reject(f'low_confidence:{confidence:.2f}')
            return
        self._allow(f'{label}:{confidence:.2f}')

    def _allow(self, reason):
        msg = String()
        msg.data = f'ALLOW {reason}'
        self.publisher.publish(msg)
        self.get_logger().info(msg.data)

    def _reject(self, reason):
        msg = String()
        msg.data = f'BLOCK {reason}'
        self.publisher.publish(msg)
        self.get_logger().warn(msg.data)


def main(args=None):
    rclpy.init(args=args)
    node = PerceptionGate()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
