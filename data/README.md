# Dataset — download separately

Download the historical experiment CSV `ab_data.csv` from:
https://www.kaggle.com/datasets/zhangluyuan/ab-testing

Place your local copy in `data/raw/ab_data.csv`, but **do not upload it to GitHub without checking its redistribution license**. This repository contains code and the screenshot, not the raw third-party dataset.

Required columns: `user_id`, `timestamp`, `group`, `landing_page`, `converted`.

The notebook and Python script will read the CSV from `data/raw/ab_data.csv` after you download it.
