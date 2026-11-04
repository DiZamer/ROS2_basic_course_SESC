from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    config = PathJoinSubstitution([
        FindPackageShare('params_launch_demo'),
        'config', 'params.yaml'
    ])

    prefix_arg = DeclareLaunchArgument(
        'message_prefix', default_value='Launch',
        description='Override message_prefix from YAML'
    )

    node = Node(
        package='params_launch_demo',
        executable='timed_talker',
        name='timed_talker',
        parameters=[config, {
            'message_prefix': ParameterValue(
                LaunchConfiguration('message_prefix'), value_type=str
            ),
        }]
    )

    return LaunchDescription([prefix_arg, node])