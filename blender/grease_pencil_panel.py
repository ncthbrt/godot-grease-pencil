import bpy
from bpy.types import Context
from bpy_extras.io_utils import ExportHelper
from rna_prop_ui import PropertyPanel
from .greasy_file_format import GreasyFileFormat


class GreasePencilExporterOperator(bpy.types.Operator):
    bl_idname = "greasepencilexporter.export_operator"
    bl_label = "Export"

    @classmethod
    def poll(cls, context):
        return context.collection != context.scene.collection

    def execute(self, context: Context):
        """Execute the operator

        :param context: (never None)
        :return: result
        """
        return {"FINISHED"}


class GreasePencilExporterPanel(bpy.types.Panel):
    bl_idname = "greasepencilexporter.COLLECTION_PT_grease_pencil_exporter_panel"
    bl_label = "Grease Pencil Exporter"
    bl_space_type = "PROPERTIES"
    bl_region_type = "WINDOW"
    bl_context = "collection"

    @classmethod
    def poll(cls, context):
        return context.collection != context.scene.collection

    def draw(self, context):
        assert self.layout is not None
        collection: bpy.types.Collection | None = context.collection
        assert collection is not None
        row = self.layout.row()
        row.prop(collection, "grease_pencil_export_filepath")
        row = self.layout.row()
        row.enabled = collection.grease_pencil_export_filepath != ""  # type: ignore
        row.operator(GreasePencilExporterOperator.bl_idname)


def register():
    bpy.types.Collection.grease_pencil_export_filepath = bpy.props.StringProperty(  # type: ignore
        name="File Path",
        description="Path to Greasy file",
        default="~/Untitled.greasy",
        subtype="FILE_PATH",
        options={"OUTPUT_PATH"},
    )
    pass


def unregister():
    pass
