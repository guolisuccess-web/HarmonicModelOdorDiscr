
# User Guide of a MATLAB Program for Electronic Noses Employing Harmonic Model Feature Extraction Algorithms

## Overview

This repository implements a **harmonic model**​ for extracting discriminative features from temperature-modulated metal oxide semiconductor (MOS) gas sensors in electronic nose systems. The proposed method demonstrates superior performance in volatile organic compound (VOC) discrimination compared to traditional FFT and wavelet transform algorithms.

## Quick Start

### Prerequisites

1.  **Download the dataset**​ from [IEEE DataPort](https://ieee-dataport.org/documents/odor-discrimination-temperature-modulated-mos-gas-sensors)and place it in the same directory as the `.m`files
    
2.  **Install libsvm-weights-3.3**​ from: [https://www.csie.ntu.edu.tw/~cjlin/libsvmtools/weights/oldfiles/](https://www.csie.ntu.edu.tw/~cjlin/libsvmtools/weights/oldfiles/)
    

## Workflow Overview

The signal processing pipeline consists of three sequential stages:

1.  **Feature Extraction**​ - Transform raw sensor signals into feature representations
    
2.  **Feature Labeling**​ - Annotate features according to specific task requirements
    
3.  **Odor Analysis**​ - Perform detection and identification tasks using labeled features
    

## Data Structure

The original waveform data (available at [IEEE DataPort](
https://github.com/guolisuccess-web/HarmonicModelOdorDiscr)) is located in:

`RawDataOdorDiscr\GitDataHarmonicModel`

### Dataset Organization under the 'feature' folder

-   **Dataset-I**: Odor Detection Task
    
-   **Dataset-II**: Odor Identification Task
    

### Available Feature Sets

#### Dataset-I Features


| Feature File | Dimensions | Algorithm | Phase Processing |
|:-------------|:----------:|:----------|:----------------|
| `feature_fft` | 136 | FFT | With unwrapping |
| `feature_fft_wrap_phase` | 136 | FFT | Without unwrapping |
| `feature_harmonic` | 136 | Harmonic Model | With unwrapping |
| `feature_harmonic_wrap_phase` | 136 | Harmonic Model | Without unwrapping |
| `feature_wavelet` | 20 | Discrete Wavelet Transform | N/A |

#### Dataset-II Features

These files share the same configuration as Dataset-I but exclusively use 0.002 Hz data from TGS2618 sensors across multiple acquisitions:

-   `feature_fft_wrap_phase_1st_2nd`
    
-   `feature_harmonic_1st_2nd`
    
-   `feature_wavelet_1st_2nd`
    

## Feature Vector Structure

The 136-dimensional feature vector follows this organization:

-   **Elements 1-34**: Magnitude components
    
-   **Elements 35-68**: Phase components
    
-   **Elements 69-102**: Real amplitude components
    
-   **Elements 103-136**: Imaginary amplitude components
    

_Note:_Feature types with fewer than 34 elements are zero-padded to maintain consistent 34-element segments.

## Core Functions

### Feature Extraction Utilities


| File | Purpose |
|------|---------|
| `SelectFilesByMatchStr.m` | Pattern matching in filenames |
| `SelectFilesByRegExp.m` | Pattern matching with sorting |
| `read_smell_data.m` | Data I/O (.txt → .mat conversion) |
| `phaseUnwrapping_sin500.m` | Phase unwrapping implementation |
| `feature_frequency.m` | Frequency-domain feature organization |

### Feature Processing Scripts


| File | Task | Output |
|------|------|--------|
| `save_randomSample_1VOC.m` | Odor detection labeling | `four_scenes_mat/`, `generate_pdf_mat/` |
| `save_randomSample_6VOC.m` | Multi-VOC identification labeling | `confusion_mat/` |

## Experimental Scripts

### Odor Detection Experiments


| Script | Corresponding Paper Experiment | Description |
|--------|-------------------------------|-------------|
| `ButanolDetectBase.m` | Exp-Base | Baseline detection |
| `ButanolDetectBase_Cons.m` | Exp-Concentration | Concentration variation |
| `ButanolDetectSensor.m` | Exp-Sensor | Sensor type variation |
| `ButanolDetectFreq.m` | Exp-Frequency | Frequency modulation |

### Odor Identification

-   `ConfusionMatrix6VOC.m`- Generates the four confusion matrices presented in the paper
    

### Supplementary Analysis

-   `GeneratePdf_OptimalFreqSensor.m`- Produces probability density functions for any of the six VOCs at 0.002 Hz using TGS2618 sensors
    
-   `InitRandomSample.m`/ `RandomSample.m`- Randomized sample splitting utilities
    
-   `plotroc.m`- AUC calculation for ROC curve analysis
    

## Usage Example

Run the main feature extraction script:

```
FeatureExtraction  % Extracts and saves features to the 'feature' directory
```

## Citation

If you use this code in your research, please cite our paper [Harmonic Model-Based Feature Representation for Temperature-Modulated Electronic Noses].


## Contact

[Lihua Guo] - [guolihua@mail.nwpu.edu.cn]

Project Link: [GitHub Repository URL]