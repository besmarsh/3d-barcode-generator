# 3D Barcode Generator

This repository contains an OpenSCAD library for generating 3D models of barcodes.

The library supports generating a barcode and a basic card, e.g. an access card in which the barcode is embedded.

## Installation

Install OpenSCAD. This library requires the Development snapshot of OpenSCAD.

https://openscad.org/downloads.html#snapshots

## Generation

To generate a barcode, open the library in OpenSCAD and use the Customizer to enter a barcode code. Select Render, and your barcode will be generated.

The Customizer allows tuning the size of the barcode, the size of the card, and the offset of the barcode within the card. The card can also be disabled.

The generated model may look odd when using Preview. This occurs when the barcode and card are flush, as the top surfaces are in exactly the same plane. This can be avoided by adjusting the barcode offset so that the barcode is offset slightly above the card in the Z dimension. However, this will result in the top surface not being flush. Alternatively, generate the model with Render rather than Preview, where the model will look correct.

### Setting Parameters for 3D Printing

The default parameters are set to optimal values for FDM 3D printers that are capable of printing in at least two colours, using a standard 0.2mm layer height. Barcodes generated using the default parameters will feature bars (dark stripes) 3 layers thick (0.6mm), where the top surface of the card is flush.

To generate a barcode and card for printing on a single-colour 3D printer, the barcode thickness can be set to the thickness of a single layer (e.g. 0.2mm) and the third barcode offset value (thickness/Z dimension) set to the card thickness minus the barcode thickness. During printing a single manual colour change can be performed on the final layer.

As the bars (dark stripes) will be only a single layer thick, the quality may not be as good as with multiple layers, but this strategy avoids the need for multiple manual colour changes. Using a much darker colour for the bars than the card/spaces (e.g. black and white) is likely to lead to better results.

## Export

### Single File

To export the whole model as one file simply enable "Render Bars", "Render Spaces", and "Generate Card", select Render, and Export.

### Two Files for Dual-Colour Printing

For 3D printing in multicolour it is often useful to have separate files for the separately coloured parts of the print, so that colours can be easily assigned to parts in the slicer without the need for colour painting. To do this:

1. Enable "Render Spaces and "Generate Card" but disable "Render Bars", select Render, and Export as one file
2. Enable "Render Bars" but disable "Render Spaces" and "Generate Card", select Render, and Export as a second file
3. Import both files into the slicer together, selecting to import the files as a single object with multiple parts if the option is presented
