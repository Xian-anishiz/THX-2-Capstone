# Project Specification: Spatiotemporal Modeling and Optimization of Campus Wi-Fi Congestion

## Overview
This project, conducted by team **THX-2** for **CS 138: Numerical Methods II** at the University of the Philippines Diliman (Cluster C6), aims to model and analyze campus Wi-Fi congestion.

The study investigates how **DILNET** performance varies across space and time within the **Alumni Engineering Centennial Hall (AECH)** and applies numerical methods to model these variations to support better decision-making regarding network usage.

## Repository Structure
- `CS138_THX_2_Capstone.ipynb`: The main Jupyter notebook containing the full analysis, algorithm implementations (NLA and PDEs), and results.
- `poster-specs.txt`: Requirements for the capstone poster.
- `sample_poster.png`: A sample poster image.
- `THX-2_Data - ... .csv`: Data files containing network performance metrics (serials and wellness data) for different days.
- `*.pdf`: Project reports, slides, and reviews.

## Technical Stack
- **Language**: Python 3
- **Libraries**:
    - `numpy`
    - `scipy` (specifically `scipy.sparse`, `scipy.sparse.linalg`, `scipy.ndimage`)
    - `math`
    - `csv`

## Methodology
The project employs the following numerical techniques:
1.  **Numerical Linear Algebra (NLA)**:
    - Least-Squares Regression using Householder QR decomposition.
    - Truncated SVD (Singular Value Decomposition).
2.  **Partial Differential Equations (PDEs)**:
    - 2D Reaction-Diffusion PDE to model spatiotemporal congestion.

## Key Goals
- Analyze DILNET performance in AECH.
- Apply NLA and PDE techniques to model network variation.
- Create an easy-to-understand poster that includes technical details for a broad audience.
