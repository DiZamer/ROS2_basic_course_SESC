from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue


def generate_launch_description():
    reliability = LaunchConfiguration('reliability')
    return LaunchDescription([
        DeclareLaunchArgument(
            'reliability', default_value='best_effort',
            description='QoS reliability for qos_talker'),
        Node(
            package='qos_lifecycle_demo',
            executable='qos_talker',
            name='qos_talker',
            parameters=[{
                'reliability': ParameterValue(
                    reliability, value_type=str),
            }],
            output='screen',
        ),
        Node(
            package='qos_lifecycle_demo',
            executable='lifecycle_node',
            name='lifecycle_node',
            output='screen',
        ),
    ])
