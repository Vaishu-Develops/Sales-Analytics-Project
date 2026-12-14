import os
import pandas as pd
import plotly.express as px
import streamlit as st

# Page configuration
st.set_page_config(
    page_title="Superstore Executive Sales Dashboard",
    page_icon="📊",
    layout="wide",
)

# Custom CSS for clean KPI cards
st.markdown(
    """
    <style>
    .stMetric {
        background-color: #ffffff;
        border: 1px solid #e6e9ef;
        padding: 14px 18px;
        border-radius: 10px;
        box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
    }
    </style>
    """,
    unsafe_allow_html=True,
)


@st.cache_data
def load_data() -> pd.DataFrame:
    """Load and clean the Superstore dataset."""
    data_path = "data/train.csv" if os.path.exists("data/train.csv") else "train.csv"
    df = pd.read_csv(data_path)

    # Clean string columns & missing Postal Code
    for col in df.select_dtypes(include="object").columns:
        df[col] = df[col].astype(str).str.strip()
    df["Postal Code"] = df["Postal Code"].replace({"nan": "Unknown", "None": "Unknown"}).fillna("Unknown")

    # Convert dates & engineer time features
    df["Order Date"] = pd.to_datetime(df["Order Date"], format="%d/%m/%Y")
    df["Ship Date"] = pd.to_datetime(df["Ship Date"], format="%d/%m/%Y")
    df["Order Year"] = df["Order Date"].dt.year
    df["Order Year-Month"] = df["Order Date"].dt.to_period("M").astype(str)
    df["Shipping Days"] = (df["Ship Date"] - df["Order Date"]).dt.days
    return df


df = load_data()

# --- Sidebar Slicers ---
st.sidebar.header("Dashboard Filters")

years = sorted(df["Order Year"].unique())
selected_years = st.sidebar.multiselect("Order Year", years, default=years)

regions = sorted(df["Region"].unique())
selected_regions = st.sidebar.multiselect("Region", regions, default=regions)

segments = sorted(df["Segment"].unique())
selected_segments = st.sidebar.multiselect("Segment", segments, default=segments)

categories = sorted(df["Category"].unique())
selected_categories = st.sidebar.multiselect("Category", categories, default=categories)

filtered_df = df[
    df["Order Year"].isin(selected_years)
    & df["Region"].isin(selected_regions)
    & df["Segment"].isin(selected_segments)
    & df["Category"].isin(selected_categories)
]

# --- Header ---
st.title("📊 Superstore Executive Sales Dashboard")
st.caption("Interactive analytics built from `data/train.csv` (2015–2018)")

if filtered_df.empty:
    st.warning("No data matches the selected filters. Please adjust your sidebar selections.")
    st.stop()

# --- KPI Calculations ---
total_sales = filtered_df["Sales"].sum()
total_orders = filtered_df["Order ID"].nunique()
total_customers = filtered_df["Customer ID"].nunique()
aov = filtered_df.groupby("Order ID")["Sales"].sum().mean()

# YoY Growth (latest selected year vs prior year)
yearly_sales = filtered_df.groupby("Order Year")["Sales"].sum().sort_index()
if len(yearly_sales) >= 2:
    yoy_growth = ((yearly_sales.iloc[-1] - yearly_sales.iloc[-2]) / yearly_sales.iloc[-2]) * 100
    yoy_str = f"{yoy_growth:+.2f}%"
else:
    yoy_str = "N/A"

# --- Row 1: KPI Cards ---
k1, k2, k3, k4, k5 = st.columns(5)
k1.metric("Total Sales", f"${total_sales:,.2f}")
k2.metric("Total Orders", f"{total_orders:,}")
k3.metric("Total Customers", f"{total_customers:,}")
k4.metric("Avg Order Value (AOV)", f"${aov:,.2f}")
k5.metric("Latest YoY Growth", yoy_str)

st.divider()

# --- Row 2: Monthly Trend & Region Share ---
c1, c2 = st.columns((2, 1))

with c1:
    monthly = filtered_df.groupby("Order Year-Month", as_index=False)["Sales"].sum()
    fig_trend = px.line(
        monthly,
        x="Order Year-Month",
        y="Sales",
        title="Monthly Sales Trend",
        markers=True,
        color_discrete_sequence=["#1B365D"],
    )
    fig_trend.update_layout(xaxis_title="", yaxis_title="Sales ($)", hovermode="x unified")
    st.plotly_chart(fig_trend, use_container_width=True)

with c2:
    reg_sales = filtered_df.groupby("Region", as_index=False)["Sales"].sum()
    fig_reg = px.pie(
        reg_sales,
        names="Region",
        values="Sales",
        title="Sales by Region",
        hole=0.45,
        color_discrete_sequence=px.colors.qualitative.Set2,
    )
    st.plotly_chart(fig_reg, use_container_width=True)

# --- Row 3: Category, Sub-Category & Segment ---
c3, c4 = st.columns(2)

with c3:
    subcat = (
        filtered_df.groupby("Sub-Category", as_index=False)["Sales"]
        .sum()
        .sort_values("Sales", ascending=True)
    )
    fig_subcat = px.bar(
        subcat,
        x="Sales",
        y="Sub-Category",
        orientation="h",
        title="Sales by Sub-Category",
        color="Sales",
        color_continuous_scale="Blues",
    )
    fig_subcat.update_layout(coloraxis_showscale=False, yaxis_title="")
    st.plotly_chart(fig_subcat, use_container_width=True)

with c4:
    seg_cat = filtered_df.groupby(["Segment", "Category"], as_index=False)["Sales"].sum()
    fig_seg = px.bar(
        seg_cat,
        x="Segment",
        y="Sales",
        color="Category",
        title="Segment Analysis by Category",
        barmode="stack",
        color_discrete_sequence=["#1B365D", "#00875A", "#FF991F"],
    )
    st.plotly_chart(fig_seg, use_container_width=True)

# --- Row 4: Top 10 Products & Top 10 Customers ---
c5, c6 = st.columns(2)

with c5:
    top_prod = (
        filtered_df.groupby("Product Name", as_index=False)["Sales"]
        .sum()
        .nlargest(10, "Sales")
        .sort_values("Sales", ascending=True)
    )
    fig_prod = px.bar(
        top_prod,
        x="Sales",
        y="Product Name",
        orientation="h",
        title="Top 10 Products by Sales",
        color_discrete_sequence=["#0065FF"],
    )
    fig_prod.update_layout(yaxis_title="")
    st.plotly_chart(fig_prod, use_container_width=True)

with c6:
    top_cust = (
        filtered_df.groupby("Customer Name", as_index=False)["Sales"]
        .sum()
        .nlargest(10, "Sales")
        .sort_values("Sales", ascending=True)
    )
    fig_cust = px.bar(
        top_cust,
        x="Sales",
        y="Customer Name",
        orientation="h",
        title="Top 10 Customers by Sales",
        color_discrete_sequence=["#6554C0"],
    )
    fig_cust.update_layout(yaxis_title="")
    st.plotly_chart(fig_cust, use_container_width=True)

# --- Row 5: State-Level Sales Table ---
st.subheader("Top States by Sales")
state_sales = (
    filtered_df.groupby("State", as_index=False)
    .agg(Total_Sales=("Sales", "sum"), Total_Orders=("Order ID", "nunique"))
    .sort_values("Total_Sales", ascending=False)
    .head(15)
)
st.dataframe(
    state_sales.style.format({"Total_Sales": "${:,.2f}", "Total_Orders": "{:,}"}),
    use_container_width=True,
    hide_index=True,
)

