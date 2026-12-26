"""Rebuild data/ev_registrations.csv from the public VAHAN-derived dataset
(github.com/Vonter/india-vehicle-stats). Needs ~3 GB disk and several minutes.
Usage: python scripts/prepare_data.py
"""
import io, os, urllib.request, zipfile
import numpy as np, pandas as pd

URL = "https://github.com/Vonter/india-vehicle-stats/releases/latest/download/vehicle-statistics.csv.zip"
ZIP, CSV = "vehicle-statistics.csv.zip", "vehicle-statistics.csv"

# city: (state code, RTO-name keyword regex). Full city list incl. tier/lat/lon is in data/city_master.csv
CITY_RTO = {"Mumbai":("MH","MUMBAI"),"Delhi":("DL",""),"Bengaluru":("KA","BANGALORE|BENGALURU"),"Chennai":("TN","CHENNAI"),
 "Hyderabad":("TG","HYDERABAD|RANGAREDDY|MEDCHAL|UPPAL"),"Pune":("MH","PUNE"),"Kolkata":("WB","KOLKATA"),"Ahmedabad":("GJ","AHMEDABAD"),
 "Surat":("GJ","SURAT"),"Jaipur":("RJ","JAIPUR"),"Lucknow":("UP","LUCKNOW"),"Nagpur":("MH","NAGPUR"),"Indore":("MP","INDORE"),
 "Bhopal":("MP","BHOPAL"),"Coimbatore":("TN","COIMBATORE"),"Kochi":("KL","ERNAKULAM|KOCHI"),"Chandigarh":("CH",""),
 "Nashik":("MH","NASHIK"),"Vadodara":("GJ","VADODARA"),"Patna":("BR","PATNA"),"Guwahati":("AS","GUWAHATI|KAMRUP"),
 "Mysuru":("KA","MYSORE|MYSURU"),"Rajkot":("GJ","RAJKOT"),"Thiruvananthapuram":("KL","TRIVANDRUM|THIRUVANANTHAPURAM"),
 "Bhubaneswar":("OR","BHUBANESWAR"),"Dehradun":("UK","DEHRADUN"),"Ranchi":("JH","RANCHI")}
EV_FUEL = ["ELECTRIC(BOV)", "PURE EV"]
W2 = "OLA ELECTRIC|ATHER ENERGY|GREAVES ELECTRIC|AMPERE|HERO ELECTRIC|OKINAWA|REVOLT|PUR ENERGY|BOUNCE ELECTRIC|SIMPLEENERGY|BENLING|KINETIC GREEN|QUANTUM ENERGY|OBEN ELECTRIC|THUKRAL"
W3 = "YC ELECTRIC|SAERA ELECTRIC|DILLI ELECTRIC|MINI METRO EV|UNIQUE INTERNATIONAL EV|ENERGY ELECTRIC VEHICLES|SATHI MOTORS|JITENDRA NEW EV|TWO FRIENDS AUTO"
W4 = "TATA PASSENGER ELECTRIC|MAHINDRA ELECTRIC|BYD INDIA"

def tag(df):
    df = df.copy(); df["city"] = None
    for c, (s, k) in CITY_RTO.items():
        mk = (df.State == s) & (df["RTO Name"].str.contains(k, case=False, na=False) if k else True)
        df.loc[mk, "city"] = c
    return df[df.city.notna()]

if not os.path.exists(CSV):
    urllib.request.urlretrieve(URL, ZIP)
    zipfile.ZipFile(ZIP).extract(CSV)

fuel, mfr = [], []
for ch in pd.read_csv(CSV, chunksize=2_000_000, dtype={"State":"string","RTO Name":"string","Metric":"string","Name":"string"}):
    fuel.append(ch[(ch.Metric == "Registration Fuel") & ch.Name.isin(EV_FUEL)])
    mfr.append(ch[(ch.Metric == "Registration Manufacturer") & ch.Name.str.contains(f"{W2}|{W3}|{W4}", case=False, na=False)])
fuel, mfr = tag(pd.concat(fuel)), tag(pd.concat(mfr))

tot = fuel.groupby(["Year","Month","city"]).Count.sum().rename("total").reset_index()
mfr["category"] = np.where(mfr.Name.str.contains(W2, case=False), "2W", np.where(mfr.Name.str.contains(W3, case=False), "3W", "4W"))
piv = mfr.pivot_table(index=["Year","Month","city"], columns="category", values="Count", aggfunc="sum", fill_value=0).reset_index()
d = tot.merge(piv, on=["Year","Month","city"], how="left").fillna(0)
for c in ["2W","3W","4W"]: d[c] = d.get(c, 0)
d["Other EV"] = (d.total - d["2W"] - d["3W"] - d["4W"]).clip(lower=0)

out = d.melt(id_vars=["Year","Month","city"], value_vars=["2W","3W","4W","Other EV"], var_name="category", value_name="registrations")
out["date"] = pd.to_datetime(dict(year=out.Year, month=out.Month, day=1))
out["state"] = out.city.map(lambda c: CITY_RTO[c][0])
out = out[["date","city","state","category","registrations"]].sort_values(["city","category","date"])
os.makedirs("data", exist_ok=True); out.to_csv("data/ev_registrations.csv", index=False)
print("Saved data/ev_registrations.csv", out.shape, "| drop the latest (partial) month before analysis")
