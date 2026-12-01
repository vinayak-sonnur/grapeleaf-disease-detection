\# Grape Leaf Disease Detection



\## Contributors



\*\*Vinayak Sukhadev Sonnur\*\*



\## Project Overview



Grape Leaf Disease Detection is a Deep Learning-based mobile application designed to identify diseases in grape leaves using image processing and object detection techniques.



The project uses YOLOv8 for grape leaf disease detection and a Flutter-based Android application to provide a mobile interface for users to detect diseases from leaf images.



\## Objectives



\- Detect diseases in grape leaves using deep learning.

\- Train an object detection model using a labelled image dataset.

\- Integrate the trained model into an Android mobile application.

\- Provide users with a simple interface for image-based disease detection.



\## Technologies Used



\*\*Deep Learning and Model Training\*\*

\- Python

\- YOLOv8

\- Ultralytics

\- Google Colab

\- OpenCV



\*\*Mobile Application\*\*

\- Flutter

\- Dart

\- Android



\## Project Structure



```text

grapeleaf\_disease\_detection/

│

├── datasets/

│   ├── images/

│   ├── labels/

│   └── data.yaml

│

├── training/

│   ├── grapeleaf.ipynb

│   ├── train3/

│   └── train4/

│

├── android\_app/

│   ├── lib/

│   ├── android/

│   ├── assets/

│   ├── test/

│   ├── pubspec.yaml

│   └── pubspec.lock

│

├── README.md

└── .gitignore

```



\## Methodology



1\. \*\*Dataset Collection:\*\* Collect grape leaf images for disease detection.

2\. \*\*Data Annotation:\*\* Prepare labelled images in YOLO format.

3\. \*\*Data Preprocessing:\*\* Organize and prepare the dataset for model training.

4\. \*\*Model Training:\*\* Train the YOLOv8 model using Google Colab.

5\. \*\*Model Evaluation:\*\* Evaluate the trained model using validation results and performance metrics.

6\. \*\*Mobile Application Development:\*\* Develop an Android application using Flutter.

7\. \*\*Model Integration:\*\* Integrate the trained detection model into the mobile application.

8\. \*\*Disease Detection:\*\* Allow users to provide leaf images and obtain detection results.



\## Application Features



\- Mobile-based grape leaf disease detection.

\- Image-based disease identification.

\- Deep Learning model integration.

\- Flutter-based Android user interface.



\## Installation and Execution



\### 1. Clone the Repository



```bash

git clone YOUR\_GITHUB\_REPOSITORY\_URL

```



\### 2. Navigate to the Android Application



```bash

cd android\_app

```



\### 3. Install Flutter Dependencies



```bash

flutter pub get

```



\### 4. Run the Application



Connect an Android device or start an emulator and execute:



```bash

flutter run

```



\## Model Training



The model training notebook is available in the `training/` directory.



Open the notebook using Google Colab to explore the training implementation.



\## Dataset



The dataset contains grape leaf images and corresponding YOLO-format annotations.



Refer to the `datasets/` directory for the dataset and configuration.



\## Contributors



Add the names of the project contributors here.



\## License



Add the applicable project and dataset licensing information before public distribution.



