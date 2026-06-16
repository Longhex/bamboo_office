import zipfile
import re
import os

src_zip = "/Applications/LibreOffice.app/Contents/Resources/config/images_colibre_svg.zip"
dest_zip = "/Users/classfunc/Documents/Office/bamboo-office/src/themes/images_bamboo_svg.zip"

os.makedirs(os.path.dirname(dest_zip), exist_ok=True)

# Color mappings
color_map = {
    "#0063b1": "#4a7c59",  # dark blue -> bamboo green
    "#1e8bcd": "#5c8a67",  # medium blue -> medium bamboo green
    "#83beec": "#99c2a2",  # light blue -> light bamboo green
    "#ed8733": "#b8d8be",  # orange -> pale green
    "#f8db8f": "#d3ecd9",  # yellow/orange -> very pale green
    "#3a3a38": "#2f3e35",  # dark grey outline -> dark green-grey outline
    "#fafafa": "#f5f8f6",  # white fill -> green-tinted white fill
}

# Create a regex to match any of the source colors (case insensitive)
pattern = re.compile("|".join(re.escape(k) for k in color_map.keys()), re.IGNORECASE)

def replacer(match):
    color = match.group(0).lower()
    return color_map.get(color, match.group(0))

print(f"Reading from: {src_zip}")
print(f"Writing to: {dest_zip}")

count = 0
with zipfile.ZipFile(src_zip, 'r') as z_in:
    with zipfile.ZipFile(dest_zip, 'w', zipfile.ZIP_DEFLATED) as z_out:
        for item in z_in.infolist():
            data = z_in.read(item.filename)
            if item.filename.endswith('.svg'):
                content = data.decode('utf-8', errors='ignore')
                new_content = pattern.sub(replacer, content)
                new_data = new_content.encode('utf-8')
                z_out.writestr(item, new_data)
                count += 1
            else:
                z_out.writestr(item, data)

print(f"Successfully processed {count} SVG files into {dest_zip}")
