import os
from glob import glob
from setuptools import setup

package_name = 'qos_lifecycle_demo'

setup(
    name=package_name,
    version='0.0.1',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
        (os.path.join('share', package_name, 'launch'),
            glob('launch/*.launch.py')),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='Student',
    maintainer_email='student@example.com',
    description='QoS and lifecycle teaching demo',
    license='Apache-2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'qos_talker = qos_lifecycle_demo.qos_talker:main',
            'lifecycle_node = qos_lifecycle_demo.lifecycle_node:main',
        ],
    },
)
