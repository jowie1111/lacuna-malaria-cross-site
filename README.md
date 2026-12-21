# Lacuna malaria thin smears: Ghana vs Uganda

Code and split files for a cross-site study of malaria parasite detection on the Lacuna thin blood smear datasets from Ghana (1,011 phone photos) and Uganda (1,003 phone photos). We audit how the two sites labelled their data, rebuild the labels into a shared format, train one YOLO11s model per country, and test each model on both countries.

The images are not stored here. The 640 x 640 tiles used for training are in the Kaggle dataset `lacuna-tiles`; ask the repository owner for access. The original photos and annotations come from the Lacuna Fund malaria datasets for Ghana and Uganda. Please cite those datasets if you use anything from this repository.

## Folders

`analysis_r/` has the R Markdown files for the audit and cleaning: reading the original annotations, fixing the label formats, the photo and phone tables, and the session groups used for the folds.

`notebooks/prepare_photos.ipynb` resizes every photo so the median white blood cell is 64 px wide, cuts it into 640 x 640 tiles with 128 px overlap, and writes the YOLO label files.

`notebooks/centre_in_box_scoring.ipynb` rescores the saved predictions with three matching rules (IoU at 0.5, prediction centre inside the true box, true centre inside the predicted box) and splits the scores by phone.

`configs/` has the Ultralytics training settings (`args.yaml`) of the Ghana and Uganda baseline runs. Training was done on Kaggle with one Tesla T4.

`data/splits/` has the fold of every photo and every tile.

- `photo_folds.csv`: site, image, phone, capture session (`group`) and fold.
- `tiles_manifest.csv`: one row per tile, with its photo, session, fold, position in the photo (`tx`, `ty`), number of parasite and WBC boxes, and the share of black pixels.

`data/tables/` has the cleaned box table (`boxes_final.csv`), the class mapping from each site's original classes to the shared ones (`class_map.csv`), and the photo size, phone and scale tables.

`data/yolo_labels/` has one YOLO label file per tile (16,564 files, same names as the tiles). Each line is `class xc yc w h`, scaled 0 to 1. Class 0 is parasite (all stages) and class 1 is white blood cell. Artefact boxes are left out.

`results/` has the results log of every training run and the centre-in-box scores.

## Splits

The datasets have no slide or patient IDs, so photos are grouped into capture sessions by phone and capture time: a new session starts after a gap of more than 10 minutes between photos. Whole sessions are assigned to one of five folds, so a session never appears in both training and testing. Ghana has 32 sessions and Uganda has 40.

| Site | Fold 1 | Fold 2 | Fold 3 | Fold 4 | Fold 5 |
|---|---|---|---|---|---|
| Ghana | 203 | 202 | 202 | 202 | 202 |
| Uganda | 201 | 201 | 201 | 200 | 200 |

The baseline models were trained on folds 2 to 5 and tested on fold 1. Tiles that are over 90% black and have no boxes are left out of training and testing.

## Running the code

The R files and notebooks use full Windows paths set near the top of each file. Change them to where the data sits on your machine before running anything. The R code needs tidyverse and magick. The notebooks need Python 3 with pandas, numpy, Pillow and matplotlib, and training needs ultralytics.
