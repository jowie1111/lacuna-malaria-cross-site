# Lacuna study: training results log

Every training run goes here, in order, with its settings and scores, so the report and the abstract can quote them.

## Setup (same for every run unless a row says otherwise)

- Kaggle notebook, 1 x Tesla T4 (15 GB), 4 CPUs, 31 GB RAM
- Ultralytics 8.4.239, Python 3.13.16, torch 2.11.0+cu130
- Data: Kaggle dataset lacuna-tiles (16,564 tiles of 640 x 640 px, white cell scaled to 64 px, 128 px overlap)
- Classes: 0 parasite, 1 wbc
- Training tiles exclude the 1,238 tiles that are over 90% black with no box (use_for_training = no)

## Splits

| Split | Tiles | Empty tiles | Parasite boxes | WBC boxes |
|---|---|---|---|---|
| Ghana train (folds 2 to 5) | 8,098 | 1,079 | 84,475 | 2,112 |
| Ghana val (fold 1) | 2,208 | 597 | 6,299 | 250 |

Fold 1 has about 2.9 parasite boxes per tile against 10.4 in folds 2 to 5 (sessions differ).

## Runs

| # | Date | Name | Model | Epochs | Other settings | P | R | mAP50 | mAP50-95 | Parasite mAP50-95 | WBC mAP50-95 | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 15 Dec 2026 | test_run | yolo11s.pt | 3 | imgsz 640, batch 16, seed 0, defaults | 0.226 | 0.489 | 0.320 | 0.108 | 0.043 | 0.174 | Pipeline test. About 116 s per epoch. Loss falling every epoch. |
| 1 | 15/16 Dec 2026 | test_run (second session) | yolo11s.pt | 50 | imgsz 640, batch 16, seed 0, defaults | 0.307 | 0.510 | 0.428 | 0.155 | 0.053 | 0.257 | Interactive session; results.csv, plots and weights lost when the kernel restarted. Scores copied from the printed summary. |
| 2 | 16 Dec 2026 | ghana_baseline | yolo11s.pt | 100 (patience 20) | imgsz 640, batch 16, seed 0, flipud 0.5 | 0.714 | 0.370 | 0.446 | 0.155 | 0.056 | 0.255 | Commit run, outputs saved in the version's Output tab. P and R are read at a different confidence than run 1, so compare mAP. At confidence near 0 the model reaches recall 0.90 (parasite) and 0.89 (wbc) at IoU 0.5. Epochs actually run: check results.csv. |
| 3 | 16 Dec 2026 | uganda_baseline | yolo11s.pt | 30 (ran all 30) | imgsz 640, batch 16, seed 0, flipud 0.5 (as in notebook), Ultralytics 8.4.240 | 0.733 | 0.776 | 0.783 | 0.456 | 0.420 | 0.492 | Uganda train folds 2-5 (3,926 tiles), val fold 1 (1,094 tiles, 3,440 parasite + 155 wbc boxes). Parasite mAP50 0.764, wbc mAP50 0.802. 0.485 h, about 55 s per epoch. Only 30 epochs, Ghana had 100: rerun at 100 for an equal recipe. mAP50-95 mostly flat from epoch 13 (0.446) to 30 (0.456). |
| 4 | 16 Dec 2026 | uganda_baseline (rerun) | yolo11s.pt | 100 asked, stopped at 33 (patience 10, best epoch 23) | imgsz 640, batch 16, seed 0, flipud 0.5, Ultralytics 8.4.240 | 0.694 | 0.803 | 0.784 | 0.458 | 0.404 | 0.513 | Parasite mAP50 0.745, wbc mAP50 0.822. 0.531 h. Same as the 30-epoch run (0.783 / 0.456), so Uganda had plateaued. Patience was 10 here; Ghana run 2 was planned with 20: check what Ghana used. best.pt is picked on fold 1, which is also the within-site test fold (small optimism, note in report). USE THIS as the Uganda model. |
| 5 | 17 Dec 2026 | ghana_baseline (rerun, patience 10) | yolo11s.pt | 100 asked, stopped at 11 (patience 10, best epoch 1) | imgsz 640, batch 16, seed 0, flipud 0.5, Ultralytics 8.4.243 | 0.842 | 0.345 | 0.411 | 0.136 | 0.044 | 0.227 | Parasite mAP50 0.161, wbc mAP50 0.662. 0.454 h. Val mAP50 jumps between 0.16 and 0.41 from epoch to epoch, so 10 epochs of patience stopped it too early. Weaker than run 2 (0.446 / 0.155). Do not use as the final Ghana model; rerun with longer patience. |

| 6 | 17 Dec 2026 | ghana_baseline (patience 30) | yolo11s.pt | 100 asked, stopped at 59 (patience 30, best epoch 29) | imgsz 640, batch 16, seed 0, flipud 0.5 | 0.710 | 0.370 | 0.447 | 0.154 | 0.056 | 0.253 | Parasite mAP50 0.183, wbc mAP50 0.711. Matches run 2 (0.446 / 0.155), so this is the Ghana ceiling with this recipe. COCO average recall at IoU 0.5 with 100 detections, averaged over parasite and wbc, is 0.869, so parasite recall is at least 0.74. The model finds most labelled parasites but ranks many unmatched detections above them (cause not yet known: poor box placement on tiny boxes or unlabelled parasites; check val_batch pred images). USE THIS as the Ghana model (kaggle_models/ghana_p30_best.pt). |

## Cross-site test (M1, IoU 0.5 scoring, fold 1 of each country, 17 Dec 2026, Ultralytics 8.4.244)

| Model | Tested on | mAP50 | mAP50-95 | Parasite mAP50 | WBC mAP50 |
|---|---|---|---|---|---|
| Ghana (run 6) | Ghana | 0.447 | 0.154 | 0.183 | 0.711 |
| Ghana (run 6) | Uganda | 0.368 | 0.182 | 0.012 | 0.724 |
| Uganda (run 4) | Ghana | 0.168 | 0.055 | 0.006 | 0.329 |
| Uganda (run 4) | Uganda | 0.784 | 0.458 | 0.744 | 0.823 |

Saved as /kaggle/working/cross_test.csv, predictions.json in runs/detect/<model>_on_<site>/ (needed for centre-in-box scoring).
Reading: parasite transfer collapses both ways under IoU scoring, as expected from the box-style difference (an 18 px box inside a 55 px box has IoU about 0.1). WBC boxes follow the same convention at both sites: Ghana model keeps its WBC score on Uganda (0.711 to 0.724), Uganda model drops on Ghana (0.823 to 0.329). So the Uganda to Ghana WBC drop is an image shift, and the parasite collapse is at least partly a labelling effect. Centre-in-box scoring will measure how much.

Run 0 per-epoch log (val = Ghana fold 1):

| Epoch | train box loss | train cls loss | val box loss | mAP50 |
|---|---|---|---|---|
| 1 | 2.793 | 2.635 | 2.516 | 0.236 |
| 2 | 2.707 | 2.152 | 2.411 | 0.292 |
| 3 | 2.641 | 2.086 | 2.365 | 0.317 |

## Planned after the baseline (one change per run, tuned on Ghana fold 1 only)

1. imgsz 960 (every competition team used 768 to 2,048 px; our parasites are 15 to 28 px)
2. yolo11m instead of yolo11s (Team Epoch found 11m best; bigger models overfit)

## Model benchmark (later, same data, split and recipe for every model)

Other studies used different detectors, so the model itself is a variable to report:

| Model | Who used it |
|---|---|
| YOLO11m | Team Epoch (Zindi 1st), MICADEE |
| YOLO11s | us |
| YOLOv12s / YOLOv12 | Adeniji 2026, Issah 2026 |
| YOLO26s | Daka 2026 |
| YOLOv8 (x, n-seg) | MICADEE, Bitew 2026 |
| YOLOv5x, YOLOv5l6u | MICADEE |
| DDQ-DETR (Swin-L, transformer) | kiminya-raphael (Zindi 3rd) |

Candidates that Ultralytics can train with the same code: yolov8s, yolo11s, yolo11m, yolo12s, yolo26s, and rtdetr-l as a transformer reference. The benchmark is not one of the supervisor's three aims, so it comes after the Ghana to Uganda results.

## Centre-in-box scoring (21 Dec 2026)

Same predictions as the IoU table (conf 0.001, max 300 per tile), AP at 101 recall points, one-to-one matching in score order. Rules: iou = IoU >= 0.5; centre = predicted centre inside true box; reverse = true centre inside predicted box. Our IoU column reproduces Ultralytics within 0.01. Saved in centre_in_box_results.csv.

| Model | Test | Class | IoU AP50 | Centre | Reverse | Max recall IoU / centre / reverse |
|---|---|---|---|---|---|---|
| Ghana | Ghana | parasite | 0.181 | 0.346 | 0.336 | 0.896 / 0.983 / 0.984 |
| Ghana | Uganda | parasite | 0.013 | 0.225 | 0.100 | 0.853 / 0.995 / 0.993 |
| Uganda | Ghana | parasite | 0.016 | 0.093 | 0.224 | 0.188 / 0.461 / 0.656 |
| Uganda | Uganda | parasite | 0.748 | 0.776 | 0.782 | 0.986 / 0.996 / 0.996 |
| Ghana | Ghana | WBC | 0.713 | 0.816 | 0.811 | 0.888 / 0.904 / 0.908 |
| Ghana | Uganda | WBC | 0.726 | 0.731 | 0.753 | 0.948 / 0.961 / 0.987 |
| Uganda | Ghana | WBC | 0.326 | 0.418 | 0.403 | 0.752 / 0.840 / 0.848 |
| Uganda | Uganda | WBC | 0.827 | 0.828 | 0.835 | 0.948 / 0.948 / 0.948 |

Fitting rule per direction: centre for Ghana to Uganda (small box inside big true box), reverse for Uganda to Ghana (big box around small true box). Cross-site parasite AP rises from about 0.01 to about 0.22 in both directions but stays far below the within-site scores, so box style explains only part of the drop. Caveat: one-to-one matching counts a second Ghana-style parasite inside one Uganda cell as a false positive (and the reverse for recall), so these are still slightly pessimistic.
