# ==========================================================
# Dockerfile — auto-download ZIP from GitHub and unpack
# ==========================================================
ARG ROS_DISTRO=humble
FROM ros:${ROS_DISTRO}-ros-base

# ----------------------------
# 1. Core dependencies
# ----------------------------
RUN apt-get update && apt-get install -y \
    git wget curl unzip python3-vcstool \
    python3-colcon-common-extensions build-essential \
    ros-${ROS_DISTRO}-xacro ros-${ROS_DISTRO}-rviz2 \
    ros-${ROS_DISTRO}-moveit ros-${ROS_DISTRO}-ros2-control \
    ros-${ROS_DISTRO}-ros2-controllers ros-${ROS_DISTRO}-gazebo-ros-pkgs \
    ros-${ROS_DISTRO}-moveit-kinematics python3-pip sudo && \
    pip install --no-cache-dir jupyterlab notebook matplotlib numpy pandas && \
    useradd -ms /bin/bash dev && echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    rm -rf /var/lib/apt/lists/*

# ----------------------------
# 2. Download and extract repo ZIP automatically
# ----------------------------
WORKDIR /ros2_ws/src

# Tip: use the GitHub “raw” zip download URL
RUN wget -O repo.zip https://github.com/libishm1/Ur_rg6/raw/main/ur10e_rg6_ros2_full_dev_autojupyter.zip && \
    unzip repo.zip && \
    rm repo.zip && \
    mv ur10e_rg6_ros2/* . && \
    rm -rf ur10e_rg6_ros2

# ----------------------------
# 3. Build workspace
# ----------------------------
WORKDIR /ros2_ws
RUN . /opt/ros/${ROS_DISTRO}/setup.sh && colcon build --merge-install && rm -rf build log

# ----------------------------
# 4. Auto-start Jupyter on container start
# ----------------------------
EXPOSE 8888
USER dev
ENTRYPOINT ["/bin/bash","-lc","source /opt/ros/${ROS_DISTRO}/setup.bash && source /ros2_ws/install/setup.bash && jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root"]
