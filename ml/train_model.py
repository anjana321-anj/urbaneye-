"""Train an UrbanEye image classifier (US-38 pothole / US-53 category).

Folder layout: <data>/<label>/*.jpg  - the folder names become the labels.
Usage:  python train_model.py --data dataset/category --out category_model.tflite
Needs:  pip install mediapipe-model-maker   (run in Google Colab with a GPU)
"""
import argparse
import os
import shutil

from mediapipe_model_maker import image_classifier


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", required=True, help="folder with one sub-folder per label")
    parser.add_argument("--out", required=True, help="output .tflite file")
    parser.add_argument("--epochs", type=int, default=15)
    args = parser.parse_args()

    data = image_classifier.Dataset.from_folder(args.data)
    train, rest = data.split(0.8)
    validation, _ = rest.split(0.5)

    options = image_classifier.ImageClassifierOptions(
        supported_model=image_classifier.SupportedModels.EFFICIENTNET_LITE0,
        hparams=image_classifier.HParams(epochs=args.epochs, export_dir="exported_model"),
    )
    model = image_classifier.ImageClassifier.create(
        train_data=train, validation_data=validation, options=options
    )
    loss, accuracy = model.evaluate(validation)
    print(f"Validation accuracy: {accuracy:.1%}")

    model.export_model()  # writes exported_model/model.tflite with label metadata
    shutil.copy(os.path.join("exported_model", "model.tflite"), args.out)
    print(f"Saved {args.out} - copy it to assets/models/")


if __name__ == "__main__":
    main()
