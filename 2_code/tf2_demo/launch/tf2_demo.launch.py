from launch import LaunchDescription
from launch_ros.actions import Node


def _static_transform(name, x, y, z, parent, child):
    return Node(
        package='tf2_ros',
        executable='static_transform_publisher',
        name=name,
        arguments=[
            '--x', str(x), '--y', str(y), '--z', str(z),
            '--yaw', '0.0', '--pitch', '0.0', '--roll', '0.0',
            '--frame-id', parent, '--child-frame-id', child,
        ],
    )


def generate_launch_description():
    return LaunchDescription([
        _static_transform('world_to_base', 1.0, 2.0, 0.0,
                          'world', 'base_link'),
        _static_transform('base_to_lidar', 0.2, 0.0, 0.1,
                          'base_link', 'lidar_link'),
        Node(
            package='tf2_demo',
            executable='frame_listener',
            name='frame_listener',
            output='screen',
        ),
    ])
