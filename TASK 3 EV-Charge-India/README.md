# EV-Charge India: EV Adoption & Charging-Infrastructure Gap Analysis

Exploratory data analysis of India's electric-vehicle registrations and public charging stations, to find high-demand corridors, 2W vs 4W trends, infrastructure gaps, and the **best tier-2 cities for new charging hubs**.

**Tech stack:** Python, Pandas, NumPy, Matplotlib, Seaborn, Plotly, Jupyter / Google Colab

## Key findings
- **Two-wheelers lead**: ~65% of classified EV registrations in 2026 vs ~31% for 4W.
- **Tier-2 growth is slightly slower than metros** (median YoY ~48% vs ~54%), but from a smaller base.
- **Charging gap varies widely by state**: among states with 500+ stations, Bihar has the most EVs per station (~686) and Karnataka the fewest (~96).
- **Busiest corridor**: Delhi-Jaipur-Ahmedabad.
- **Top tier-2 hub recommendations**: **Jaipur, Bhubaneswar, Surat, Guwahati, Lucknow** (Jaipur and Bhubaneswar stay near the top under all tested weightings).

Full write-up: [docs/market_report.md](docs/market_report.md)

## Screenshots
<!-- Replace/add after taking screenshots from Colab, saved in /screenshots -->
| Outliers | 2W vs 4W trends |
|---|---|
| ![Outliers](screenshots/01_outliers.png) | ![Trends](screenshots/02_category_trends.png) |

| State charger gap | Demand map |
|---|---|
| ![Gap](screenshots/03_state_gap.png) | ![Map](screenshots/04_demand_map.png) |

| Top tier-2 cities |
|---|
| ![Top](screenshots/05_top_tier2.png) |

## What the project does
1. Loads registrations (27 cities, Jan 2020 - Nov 2026) and state-wise charging stations.
2. Handles missing values (time-aware interpolation).
3. Detects outliers with **IQR and Z-score** on rolling-median residuals.
4. EDA: category trends, 2W vs 4W, tier-1 vs tier-2, correlations, corridors.
5. Gap analysis: EVs per public charging station by state.
6. Interactive **Plotly** maps and time series.
7. Scores tier-2 cities (demand 30%, gap 30%, growth 25%, corridor 15%) with a sensitivity check.
8. Auto-generates a market-expansion report.

## Repository structure
```
EV-Charge-India/
├── notebooks/EV_Charge_India_EDA.ipynb   # main analysis (data embedded, runs as-is)
├── scripts/prepare_data.py               # rebuilds ev_registrations.csv from the public source
├── data/                                 # ev_registrations, city_master, state_infrastructure (CSV)
├── docs/                                 # methodology, data dictionary, market report
├── screenshots/
├── requirements.txt
└── README.md
```

## How to run
**Google Colab (easiest):** upload `notebooks/EV_Charge_India_EDA.ipynb`, then *Runtime → Run all*. The data is embedded, nothing else to upload.

**Locally:**
```bash
pip install -r requirements.txt
jupyter notebook notebooks/EV_Charge_India_EDA.ipynb
```

## Data sources
- EV registrations: VAHAN (MoRTH) data compiled in [Vonter/india-vehicle-stats](https://github.com/Vonter/india-vehicle-stats)
- Public charging stations by state: PIB release, Ministry of Heavy Industries / Ministry of Power, 1 Aug 2025
- Tier, coordinates and corridors: assigned manually by the author

## Limitations
- Charger counts are **state-level only**; each city inherits its state's gap.
- 2W/3W/4W split is **estimated from manufacturer names** (mixed-fuel brands go to "Other EV").
- Latest registration months are provisional; tiers/corridors are simplified.

## AI usage
AI assistants were used to help write the pandas/Plotly code and draft explanations; all results were reviewed by the author.

## Author
Pahal
