# UrbanEye AI models (US-38, US-53)

The app runs the models **on the phone** with ML Kit (`google_mlkit_image_labeling`),
so suggestions work offline and appear in under 5 seconds (US-38.2, US-53.2).
The models are not included: they must be trained on real photos from Kathmandu.
The acceptance criteria ask for **at least 80% accuracy on a test set** (US-38.4, US-53.4).
Use `evaluate_model.py` to show that number in your sprint review.

## 1. Collect photos
```
dataset/category/<label>/*.jpg     # 6 folders, ~200+ photos each
dataset/pothole/<label>/*.jpg      # 5 folders, ~200+ photos each
```
* Category labels: `illegal_parking waste street_light road water_drainage illegal_construction`
* Pothole labels: `pothole_minor pothole_major pothole_dangerous crack no_damage`
* Good sources: photos from your own reports (Firebase Storage `reports/`), your phones,
  public pothole datasets (e.g. Kaggle "pothole detection") for the road model.
* Keep **20% of the photos aside** as the test set: `testset/category/<label>/`,
  `testset/pothole/<label>/`. Never train on them.

## 2. Train (Google Colab, free GPU)
```bash
pip install mediapipe-model-maker
python train_model.py --data dataset/category --out category_model.tflite
python train_model.py --data dataset/pothole  --out pothole_model.tflite
```
The script uses MediaPipe Model Maker (EfficientNet-Lite), which writes the label
names into the `.tflite` metadata - ML Kit reads them from there.

## 3. Check accuracy (US-38.4 / US-53.4)
```bash
pip install tensorflow pillow numpy
python evaluate_model.py --model category_model.tflite --test testset/category
python evaluate_model.py --model pothole_model.tflite  --test testset/pothole
```
It prints the accuracy per label, a confusion table and **PASS** when the total is ≥ 80%.
If it is lower: add more (and more varied) photos to the weakest labels and train again.

## 4. Put them in the app
Copy both files to `assets/models/` and run the app again (`flutter run`).
The AI cards then say the suggestion comes from the trained model.
