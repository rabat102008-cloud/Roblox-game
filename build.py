"""Build the importable Roblox XML model. Run with Python 3.9 or newer."""
from pathlib import Path
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
tree = ET.Element("roblox", version="4")
for value in ("null", "nil"):
    ET.SubElement(tree, "External").text = value

def add(parent, kind, name, source=None, context=None):
    item = ET.SubElement(parent, "Item", {"class": kind, "referent": "RBX" + name})
    props = ET.SubElement(item, "Properties")
    ET.SubElement(props, "string", name="Name").text = name
    if context is not None:
        ET.SubElement(props, "token", name="RunContext").text = str(context)
        ET.SubElement(props, "bool", name="Disabled").text = "false"
    if source:
        ET.SubElement(props, "ProtectedString", name="Source").text = (
            HERE / "src" / source).read_text(encoding="utf-8")
    return item

root = add(tree, "Folder", "PocketPace")
add(root, "RemoteEvent", "Request")
add(root, "ModuleScript", "Pace", "Pace.lua")
add(root, "Script", "Controller", "Controller.server.lua", 1)
add(root, "Script", "Panel", "Panel.client.lua", 2)
ET.indent(tree)
output = HERE / "PocketPace.rbxmx"
output.write_bytes(ET.tostring(tree, encoding="utf-8", xml_declaration=True))
print(output.name)
