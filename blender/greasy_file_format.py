import bpy
import collections.abc
from bpy.types import (
    GreasePencilLayer,
    GreasePencilv3Layers,
    IDMaterials,
    Collection,
    Depsgraph,
    Material,
    Object,
    GreasePencil,
)


class GreasyGreasePencilLayerDefinition:
    def __init__(self, name: str, layer: GreasePencilLayer) -> None:
        self.name = name
        self.blend_mode = layer.blend_mode
        self.opacity = layer.opacity
        self.translation = [
            layer.translation.x,
            layer.translation.y,
            layer.translation.z,
        ]
        self.rotation = [layer.rotation.x, layer.rotation.y, layer.rotation.z]
        self.scale = [layer.scale.x, layer.scale.y, layer.scale.z]
        self.tint_color = [layer.tint_color.r, layer.tint_color.g, layer.tint_color.b]
        self.tint_factor = layer.tint_factor
        self.radius_offset = layer.radius_offset
        self.use_lights = layer.use_lights
        self.use_masks = layer.use_masks
        self.mask_layers = []
        if self.use_masks:
            for mask_layer in layer.mask_layers:
                if mask_layer.hide:
                    continue
                self.mask_layers.append([mask_layer.name, mask_layer.invert])


class GreasyGreasePencilObjectDefinition:
    def __init__(
        self, name: str, materials: IDMaterials, layers: GreasePencilv3Layers
    ) -> None:
        self.name = name
        self.layers = []
        self.materials = []
        for material in materials:
            if material is not None:
                self.materials.append(material.name)
            else:
                self.materials.append(None)
        for layer in layers:
            self.layers.append(GreasyGreasePencilLayerDefinition(layer.name, layer))


class GreasyGreasePencilMaterialDefinition:
    def __init__(self, material: Material) -> None:
        self.name = material.name
        assert material.grease_pencil is not None
        grease_pencil_material = material.grease_pencil
        self.fill_style = 0
        if grease_pencil_material.fill_style == "GRADIENT":
            self.fill_style = 1
        elif grease_pencil_material.fill_style == "TEXTURE":
            self.fill_style = 2
            self.fill_texture = grease_pencil_material.fill_image


class GreasyGreasePencilFrame:
    def __init__(self, index: int) -> None:
        self.frame_index = index


class GreasyFileFormat:
    def __init__(
        self, collection: Collection, frame_range: collections.abc.Sequence[int]
    ):
        self.collection = collection
        self.grease_pencil_objects: list[GreasyGreasePencilObjectDefinition] = []
        self.grease_pencil_materials: dict[
            str, GreasyGreasePencilMaterialDefinition
        ] = {}
        grease_pencil_frames: dict[int, GreasyGreasePencilFrame] = {}
        for obj in self.collection.all_objects:
            assert obj is not None
            if obj.type != "GREASEPENCIL":
                continue
            assert isinstance(obj.data, GreasePencil)
            grease_pencil_data: GreasePencil = obj.data
            greasy_object = GreasyGreasePencilObjectDefinition(
                obj.name, grease_pencil_data.materials, grease_pencil_data.layers
            )
            self.grease_pencil_objects.append(greasy_object)
            for material_slot in obj.material_slots:
                if material_slot.material is None:
                    continue
                mat = material_slot.material
                if mat.name not in self.grease_pencil_materials:
                    self.grease_pencil_materials[mat.name] = (
                        GreasyGreasePencilMaterialDefinition(mat)
                    )

        def get_frame_key(item: GreasyGreasePencilFrame):
            return item.frame_index

        self.frames = sorted(grease_pencil_data.values(), key=get_frame_key)

    def add_frame(self, dependency_graph: Depsgraph):
        current_frame = bpy.context.scene.frame_current
        for obj in self.collection.all_objects:
            bobj: Object = obj
            if bobj.type != "GREASEPENCIL":
                continue
            assert isinstance(bobj.data, GreasePencil)
            grease_pencil_data: GreasePencil = bobj.data
            grease_pencil_data.animation_data

    def encode_data(self):
        return []
