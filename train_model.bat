@echo off
REM Train + evaluate the deployed lite model on GazeSim (CPU), then export the edge models.
cd /d "%~dp0"
call ".venv\Scripts\activate.bat"
python -m training.train_lite --subjects 100 --per-subject 750 --epochs 8 --resume
python -m training.evaluate_lite
python -m future_implementations.personalized_adaptive_gaze.experiment
python -m future_implementations.edge_ai_assistive_interaction.onnx_export --precision fp32
python -m future_implementations.edge_ai_assistive_interaction.onnx_export --precision int8
pause
