import array

import msgpack
import bpy
from bpy.types import GreasePencilv3Layers, IDMaterials, GeometrySet, Collection, Depsgraph, Object, GreasePencil, MaterialSlot
from io import BytesIO

class GreasyObjectDefinition:
    def __init__(self, name: str, materials: IDMaterials, layers: GreasePencilv3Layers) -> None:
        self.name = name

class GreasyMaterialDefinition:
    def __init__(self) -> None:
        pass

class GreasyFileFormat:    
    def __init__(self, collection: Collection):
        self.collection = collection
        self.objects: list[GreasyObjectDefinition] = []
        self.materials: list[GreasyMaterialDefinition] = []
        self.frames = []
        for obj in self.collection.all_objects:
            bobj: Object = obj            
            if bobj.type != 'GREASEPENCIL':
                continue
            assert isinstance(bobj.data, GreasePencil)
            grease_pencil_data: GreasePencil = bobj.data
            self.objects.append(GreasyObjectDefinition(bobj.name, grease_pencil_data.materials, grease_pencil_data.layers))        

    def add_frame(self, dependency_graph: Depsgraph):
        current_frame = bpy.context.scene.frame_current
        for obj in self.collection.all_objects:
            bobj: Object = obj            
            if bobj.type != 'GREASEPENCIL':
                continue
            assert isinstance(bobj.data, GreasePencil)
            grease_pencil_data: GreasePencil = bobj.data
            grease_pencil_data.animation_data
            
            

    def encode_to_msgpack(self, stream):
        result = msgpack.pack([], stream)
        return result
