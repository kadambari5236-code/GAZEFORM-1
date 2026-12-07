# GazeFormer-MOE: Context-Aware Gaze Estimation via CLIP and Mixture-of-Experts Transformer

Final-year engineering project. Reference paper: Zhao, Chen, Chaddad, *GazeFormer-MoE*, arXiv:2601.12316 (used as a reference; its reported errors of 2.49 / 3.22 / 10.16 / 1.44 deg on MPIIFaceGaze / EYEDIAP / Gaze360 / ETH-XGaze are **not reproduced** here).

## What is inside
| Part | Location |
|---|---|
| Full CLIP + CNN + MoE Transformer (PyTorch, **implemented, not trained here**) | `ai_engine/clip, cnn, feature_fusion, moe, transformer, gaze_estimation/gazeformer_moe.py`, `training/train.py` |
| **Deployed lite model** (169,560 params, NumPy autograd, **trained on simulated GazeSim data**) | `ai_engine/gaze_estimation/gazeformer_lite.py`, `training/train_lite.py`, `checkpoints/gazeformer_lite.npz` |
| Real-time pipeline: face/eye/iris/pupil, head pose, 9 directions, calibration, smoothing, confidence, FPS | `ai_engine/eye_detection, head_pose, features, inference` |
| FastAPI backend + SQLite (PostgreSQL-compatible) + migrations + PDF reports | `backend/` |
| Website (React/TS/Vite/Tailwind), 13 pages + Profile, Users, FI-1, FI-2 | `frontend/` (pre-built in `frontend/dist`) |
| Future module 1: personalised adaptive gaze (continual learning, drift) | `future_implementations/personalized_adaptive_gaze` |
| Future module 2: edge AI (ONNX fp32/int8) + gaze-controlled assistive navigation | `future_implementations/edge_ai_assistive_interaction` |
| 17 Mermaid diagrams (+ SVG) | `diagrams/` |
| Report (32 chapters), manuals, viva Q&A, testing report, slides | `docs/`, `presentation/` |

## Run (Windows 10/11, Python 3.10)
Double-click **run_project.bat**, then open http://localhost:8000 and register (first user = admin). Details: `docs/INSTALLATION.md`. Live gaze needs the MediaPipe model (`python scripts\download_models.py`, done by the bat file) and a webcam.

## Honest status
* Trained, evaluated and integrated: the **lite** model on **simulated** subjects (subject-disjoint 80/10/10). Metrics: `checkpoints/eval_lite.json`, `checkpoints/training_log_lite.json|csv`, Evaluation page. These are not real-benchmark numbers.
* Not trained: the full CLIP model (needs GPU + licensed datasets). Commands:
  ```
  pip install -r requirements-train.txt
  python -m training.train --dataset mpiifacegaze --root D:\data\MPIIFaceGaze_gazehub --config paper --epochs 100 --batch-size 128 --name gazeformer_moe_mpiifacegaze
  python -m training.evaluate --checkpoint checkpoints\gazeformer_moe_mpiifacegaze.pt --dataset mpiifacegaze --root D:\data\MPIIFaceGaze_gazehub
  ```
* Not verifiable in the build sandbox (no camera, no MediaPipe model file): the live MediaPipe webcam path. The engine is tested end-to-end on simulated landmarks; please verify the webcam on your PC (`docs/DEMO_GUIDE.md`).
* Tests used a Starlette-based stand-in for FastAPI in the sandbox; on your PC the real FastAPI from `requirements.txt` is used. Run `run_tests.bat`.
* Datasets MPIIFaceGaze, EYEDIAP, Gaze360, ETH-XGaze are licence-restricted and are not included.

## Retrain / re-evaluate the lite model
`train_model.bat` (or `python -m training.train_lite --subjects 100 --per-subject 750 --epochs 8 --resume`, then `python -m training.evaluate_lite`). Training is resumable (`--resume`, `--steps-this-run N`).

## Privacy
Webcam frames are decoded in memory and never stored; only derived gaze measurements are saved, and users can delete them.
