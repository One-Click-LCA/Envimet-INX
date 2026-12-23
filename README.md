# Envimet-inx
A plugin for Sketchup to write *.inx files for ENVI_MET.

![image](https://github.com/One-Click-LCA/Envimet-INX/blob/main/envimet-inx.PNG)

# Docs
Please, see [WiKi](https://github.com/One-Click-LCA/Envimet-INX/wiki)

# SKP Versions
* SKP 2024
* SKP 2023
* SKP 2022
* SKP 2021

## Setup:
Install *rbz from [Sketchup Extension Warehouse](https://extensions.sketchup.com/extension/e99e6c45-22c1-4c43-9c2e-d6d326925763/envimet-inx).

## Tutorial
[Video](https://www.youtube.com/watch?v=E5tdyUqDNp0&list=PLVk71QLjaA6MABWgAIh_VJJ53PREOXKBX&ab_channel=AntonelloDiNunzio)

## Features:
- Create envimet objects: building, plant2D, plant3D, soil, terrain, receptor, source
- Delete envimet objects
- Read geo-location of Sketchup, incl. the UTM zone
- Surrounding area; indoor climate and use of the buildings
- Export INX model
- Standalone system library
- Convert automatically to meters other units of measure

## Limits:
- 2.5D Modeling only
- Project library based on free-form input

## Update the material lists:
`python tools/update_materials.py <ENVI-met>/sys.basedata/database.edb <ENVI-met version>`
