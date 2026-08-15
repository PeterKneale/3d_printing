#!/usr/bin/env bash
# render_preview.sh -- parameterised OpenSCAD camera render

model="main.scad"
out="preview.png"

# image
img_w=800
img_h=600

# camera target: the point the camera looks at (model coordinates, mm)
look_x=0
look_y=-60
look_z=-40

# camera orientation: rotations around each axis, degrees
#   rot_x: pitch. 0 = top-down view, 90 = side-on at horizon level, 60 = looking down at 30 degrees
#   rot_y: roll. Almost always 0
#   rot_z: yaw. Spin around the vertical axis, 0 = looking from -Y, 45 = three-quarter view
rot_x=60
rot_y=0
rot_z=45

# camera distance from the target, mm. Bigger = zoomed out
dist=950

openscad -o "$out" \
  --imgsize="${img_w},${img_h}" \
  --camera="${look_x},${look_y},${look_z},${rot_x},${rot_y},${rot_z},${dist}" \
  "$model"
