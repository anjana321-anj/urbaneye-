# Put the trained models here

| File | Story | Labels (must match exactly) |
|---|---|---|
| `category_model.tflite` | US-53 AI auto-categorization | `illegal_parking`, `waste`, `street_light`, `road`, `water_drainage`, `illegal_construction` |
| `pothole_model.tflite` | US-38 AI pothole detection | `pothole_minor`, `pothole_major`, `pothole_dangerous`, `crack`, `no_damage` |

Train them with `ml/train_model.py` (see `ml/README.md`). Until the files are here,
the app uses ML Kit's built-in labels (works, but less accurate, and says so).
