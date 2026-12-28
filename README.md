# Malaria parasite detection across Ghana and Uganda

Code, labels and results for our study of the Lacuna thin blood smear photos from Ghana and Uganda. We audit the released labels, rebuild the Uganda boxes, train YOLO11s in each country and test every model in both countries.

## Folders

| Folder | What is in it |
|---|---|
| `analysis_r/` | The audit and the cleaning of the labels, in R |
| `notebooks/` | Tiling, training, scoring and figures, numbered in the order they are used |
| `data/tables/` | Cleaned boxes, photo details and the scale of each photo |
| `data/splits/` | The capture sessions, the five folds and the list of tiles |
| `data/yolo_labels/` | The corrected YOLO label file of every tile |
| `configs/` | Settings of the first training runs |
| `results/` | Scores, and the settings and training log of each fold in `training_logs/` |
| `figures/` | The figures in the paper |

`notebooks/earlier/` and `results/earlier/` hold the first tests on one fold. The paper does not use them.

## Notebooks

| Notebook | What it does |
|---|---|
| `01_prepare_photos` | Resizes the photos, cuts them into tiles and writes the labels |
| `02` and `03` | Train YOLO11s on Ghana, folds 2 to 5 |
| `04` | Trains YOLO11s on the label files that came with the Uganda dataset |
| `05` | Trains RT-DETR on Uganda, fold 1 |
| `06_score_all_tests` | AP, precision, recall and count error within and between countries |
| `07` and `08` | Compare the two models on the same photos |
| `09_paper_tables` | Uganda label versions, and Ghana by phone and box size |
| `10` and `11` | Figures |

The Uganda models and Ghana fold 1 were trained on Kaggle with the same settings. Those settings are in `results/training_logs/`.

## Weights and predictions

They are too big for the repository, so they are in the [release](https://github.com/jowie1111/lacuna-malaria-cross-site/releases/latest).

| File | Contents |
|---|---|
| `yolo11s_weights.zip` | The ten YOLO11s models. `Ghana_test1.pt` was tested on fold 1, and so on |
| `rtdetr_uganda_test1.pt` | RT-DETR, tested on Uganda fold 1 |
| `Uganda_supplied_test2.pt` | YOLO11s trained on the supplied Uganda labels, tested on fold 2 |
| `*_preds*.zip` | Saved predictions |
| `uganda_supplied_labels.zip` | The supplied Uganda labels, cut to the same tiles |

## Running the scoring

1. Download the prediction zips and put them in a folder called `predictions` in this repository. Do not unzip them.
2. Install `numpy`, `pandas`, `matplotlib`, `pillow` and `jupyter`.
3. Run notebooks `06` to `11`. No GPU is needed. Drawing the example photos in `08` and `11` also needs the tiles from notebook `01`, in a folder called `tiles`.

The photos are not included. They come from the Lacuna malaria dataset on Harvard Dataverse. The training notebooks were run on Colab with Ultralytics 8.4.253 and 8.4.254.
