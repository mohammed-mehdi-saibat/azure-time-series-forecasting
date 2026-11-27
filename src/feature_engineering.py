import pandas as pd


def azureml_main(dataframe1=None, dataframe2=None):

    df = dataframe1.copy()

    # Convert timestamps to datetime
    df["Datetime"] = pd.to_datetime(
        df["Datetime"], errors="raise"
    )

    # Sort observations chronologically
    df = df.sort_values(
        "Datetime", kind="mergesort"
    ).reset_index(drop=True)

    # Feature engineering
    df["Hour"] = df["Datetime"].dt.hour
    df["Daysofweek"] = df["Datetime"].dt.dayofweek
    df["Month"] = df["Datetime"].dt.month
    df["Quarter"] = df["Datetime"].dt.quarter
    df["Year"] = df["Datetime"].dt.year
    df["Dayofyear"] = df["Datetime"].dt.dayofyear

    # Verification
    print("Dataset shape:", df.shape)
    print("Remaining repeated timestamps:",
          df["Datetime"].duplicated().sum())
    print(df.head())

    return df,