import bpy
from bpy_extras.io_utils import ExportHelper
from rna_prop_ui import PropertyPanel

class GreasePencilExporterOperator(bpy.types.Operator):
    pass

class GreasePencilExporterPanel(bpy.types.Panel):
    bl_idname = "OBJECT_PT_grease_pencil_exporter"
    bl_label = "Grease Pencil Exporter"
    bl_space_type = 'PROPERTIES'
    bl_region_type = 'WINDOW'
    bl_context = "collection"    


    def init(self, context) -> None:        
        pass


    @classmethod
    def poll(cls, context):
        return context.collection != context.scene.collection
    
    def draw(self, context):
        assert self.layout is not None
        collection: bpy.types.Collection | None = context.collection 
        assert collection is not None
        row = self.layout.row()
        row.prop(collection, "grease_pencil_export_filepath")        

def register():
    bpy.types.Collection.grease_pencil_export_filepath = bpy.props.StringProperty( # type: ignore
        name="File Path",
        description="Path to Greasy file",
        default="~/Untitled.greasy",
        subtype="FILE_PATH",
        options={"OUTPUT_PATH"}
    )
    pass    

def unregister():
    pass
