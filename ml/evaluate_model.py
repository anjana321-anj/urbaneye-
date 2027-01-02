"""Accuracy of an UrbanEye .tflite model on a test set (US-38.4 / US-53.4).

Folder layout: <test>/<label>/*.jpg  (photos NOT used for training)
Usage:  python evaluate_model.py --model category_model.tflite --test testset/category
Needs:  pip install tensorflow pillow numpy
Prints accuracy per label, a confusion table and PASS when >= 80%.
"""
import argparse
import os
import time
import zipfile

import numpy as np
import tensorflow as tf
from PIL import Image


def read_labels(model_path):
    """Model Maker stores the labels in a file inside the .tflite (zip metadata)."""
    try:
        with zipfile.ZipFile(model_path) as z:
            for name in z.namelist():
                if name.endswith(".txt"):
                    return [l.strip() for l in z.read(name).decode().splitlines() if l.strip()]
    except zipfile.BadZipFile:
        pass
    return None


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", required=True)
    parser.add_argument("--test", required=True)
    parser.add_argument("--target", type=float, default=0.80)
    args = parser.parse_args()

    interpreter = tf.lite.Interpreter(model_path=args.model)
    interpreter.allocate_tensors()
    inp = interpreter.get_input_details()[0]
    out = interpreter.get_output_details()[0]
    height, width = inp["shape"][1], inp["shape"][2]

    labels = read_labels(args.model) or sorted(os.listdir(args.test))
    folders = sorted(d for d in os.listdir(args.test) if os.path.isdir(os.path.join(args.test, d)))

    confusion = {t: {p: 0 for p in labels} for t in folders}
    correct = total = 0
    slowest = 0.0
    for truth in folders:
        for name in os.listdir(os.path.join(args.test, truth)):
            path = os.path.join(args.test, truth, name)
            try:
                img = Image.open(path).convert("RGB").resize((width, height))
            except OSError:
                continue
            x = np.asarray(img)
            if inp["dtype"] == np.float32:
                x = x.astype(np.float32) / 255.0
            else:
                x = x.astype(inp["dtype"])
            start = time.time()
            interpreter.set_tensor(inp["index"], x[np.newaxis, ...])
            interpreter.invoke()
            slowest = max(slowest, time.time() - start)
            scores = interpreter.get_tensor(out["index"])[0]
            predicted = labels[int(np.argmax(scores))]
            confusion[truth][predicted] += 1
            total += 1
            correct += int(predicted == truth)

    if total == 0:
        print("No test images found")
        return
    print(f"\nTest images: {total}")
    for truth in folders:
        n = sum(confusion[truth].values())
        ok = confusion[truth].get(truth, 0)
        print(f"  {truth:22s} {ok}/{n}  {ok / max(n, 1):.1%}")
    print("\nConfusion (rows = true label):")
    print(" " * 24 + " ".join(f"{p[:8]:>8s}" for p in labels))
    for truth in folders:
        print(f"  {truth:22s}" + " ".join(f"{confusion[truth][p]:8d}" for p in labels))
    accuracy = correct / total
    print(f"\nAccuracy: {accuracy:.1%}  (target {args.target:.0%})  slowest image: {slowest * 1000:.0f} ms")
    print("PASS" if accuracy >= args.target else "NOT YET - add more photos and train again")


if __name__ == "__main__":
    main()
