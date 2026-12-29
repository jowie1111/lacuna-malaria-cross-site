# Malaria parasite detection across Ghana and Uganda

Can a malaria detector trained on blood smear photos from one country find parasites in photos from another?

We tested this on the thin blood smear photos in the Lacuna malaria dataset: 1,011 from Ghana and 1,003 from Uganda. This repository has the code, the cleaned labels, the trained models and the results.

## What we did

1. Checked the labels. Ghana boxed the parasite. Uganda boxed the whole infected cell.
2. Rebuilt the Uganda labels. The YOLO files that came with the dataset had their boxes in the wrong place, so we made new ones from the CSV file.
3. Made the photos comparable. Every phone zooms differently, so we resized the photos until a typical white blood cell is 64 pixels wide, then cut them into 640 x 640 tiles.
4. Split the photos into five folds. Photos taken in the same session always stay in the same fold.
5. Trained YOLO11s five times in each country, and tested every model in both countries.
6. Scored the models in more than one way, because the two countries draw their boxes differently.

## What we found

Average precision (AP) for parasites. Higher is better, and 1 is perfect.

| Trained on | Tested on | Boxes must overlap by half | Centres at most 28 pixels apart |
|---|---|---|---|
| Uganda | Uganda | 0.823 | 0.844 |
| Ghana | Ghana | 0.130 | 0.414 |
| Uganda | Ghana | 0.025 | 0.326 |
| Ghana | Uganda | 0.007 | 0.215 |

- When boxes must overlap, the models look as if they fail in the other country. Part of that comes from the different box styles.
- When only the position counts, the scores go up, but the model from the same country is still better.
- A model trained on the Uganda label files as supplied scores 0.000. With the rebuilt labels it scores 0.823.

These models are for research. They are not ready for use on patients.

## Folders

| Folder | What is in it |
|---|---|
| `analysis_r/` | R code that checks and cleans the labels |
| `notebooks/` | Python notebooks for tiling, training, scoring and figures |
| `data/tables/` | The cleaned boxes, the photo details and the scale of each photo |
| `data/splits/` | The sessions, the five folds and the list of tiles |
| `data/yolo_labels/` | One corrected label file for each tile |
| `results/` | The scores, and the settings and training log of each main model |
| `figures/` | Figures from the paper |

The two folders called `earlier/` hold our first tests. The final results do not use them.

## Notebooks, in order

| Notebook | What it does | GPU |
|---|---|---|
| `01_prepare_photos` | Resizes the photos, cuts the tiles and writes the labels | No |
| `02_train_yolo_ghana_folds_2_3` | Trains YOLO11s on Ghana | Yes |
| `03_train_yolo_ghana_folds_4_5` | Trains YOLO11s on Ghana | Yes |
| `04_train_yolo_uganda_supplied_labels` | Trains YOLO11s on the Uganda labels as supplied | Yes |
| `05_train_rtdetr_uganda_fold_1` | Trains a second model, RT-DETR, on Uganda | Yes |
| `06_score_all_tests` | Scores every model within and between the countries | No |
| `07_compare_models_on_ghana` | Compares both models on the Ghana photos | No |
| `08_distance_rule_both_countries` | Scores by the distance between box centres | No |
| `09_paper_tables` | Supplied against rebuilt labels, and Ghana by phone and box size | No |
| `10_model_heatmap` | Draws the heatmap | No |
| `11_paper_figures` | Draws the figures in the paper | No |

The Uganda models and Ghana fold 1 were trained on Kaggle with the same settings. Those settings are in `results/training_logs/`.

## Models and predictions

They are too big for this page, so they are in the [release](https://github.com/jowie1111/lacuna-malaria-cross-site/releases/latest).

| File | What is in it |
|---|---|
| `yolo11s_weights.zip` | The ten main YOLO11s models. `Ghana_test1.pt` was tested on fold 1, and so on |
| `rtdetr_uganda_test1.pt` | The RT-DETR model |
| `Uganda_supplied_test2.pt` | One of the five models trained on the supplied Uganda labels (fold 2) |
| `*_preds*.zip` | The saved predictions |
| `uganda_supplied_labels.zip` | The supplied Uganda labels, cut to the same tiles |

## How to get the scores yourself

You do not need a GPU or the photos for this.

1. Download this repository.
2. Download the prediction zips from the release. Put them in a folder called `predictions` inside the repository, and do not unzip them.
3. Install the packages:

   ```
   pip install -r requirements.txt
   ```

4. Open the `notebooks` folder in Jupyter and run notebooks `06` to `11`.

Two notebooks, `08` and `11`, also draw example photos. For those you need the tiles from notebook `01` in a folder called `tiles`.

## How to train the models again

1. Get the thin smear photos from [Harvard Dataverse](https://doi.org/10.7910/DVN/VEADSE). They are not in this repository.
2. Run notebook `01` to make the tiles. Change the folder paths at the top to match your computer. The R files have paths to change too.
3. Run notebooks `02` to `05` on Colab or Kaggle with a GPU. We used Ultralytics 8.4.253 and 8.4.254.

## Good to know

- The number of patients is not given in the dataset, so we split by session instead of by patient.
- Each model was trained once, with one random seed.
- RT-DETR was trained on one Uganda fold only.
- The two countries still use different box styles. A full comparison needs both sets labelled again with one rule.

## The data

Photos and original labels: Lacuna Malaria Datasets, Harvard Dataverse, [doi:10.7910/DVN/VEADSE](https://doi.org/10.7910/DVN/VEADSE), version 5, CC BY 4.0. We changed the labels as described above.
