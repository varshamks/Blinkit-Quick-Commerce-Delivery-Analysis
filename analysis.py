
from generate_data import build_dataset
data = build_dataset()

# Load all four datasets
clusters = data["clusters"]
dark_stores = data["dark_stores"]
categories = data["categories"]
orders = data["orders"]

# Create lookup dictionaries
cluster_lookup = {
    cluster["cluster_id"]: cluster
    for cluster in clusters
}

store_lookup = {
    store["store_id"]: store
    for store in dark_stores
}

category_lookup = {
    category["category_id"]: category
    for category in categories
}

# Create sets for unique values
unique_clusters = {order["store_id"] for order in orders}
unique_categories = {order["category_id"] for order in orders}
unique_day_parts = {order["day_part"] for order in orders}

# Display dataset information
print("BLINKIT DELIVERY ANALYSIS")
print("-------------------------")
print("Total clusters:", len(clusters))
print("Total dark stores:", len(dark_stores))
print("Total categories:", len(categories))
print("Total orders:", len(orders))

print("\nUnique stores with orders:", len(unique_clusters))
print("Unique categories with orders:", len(unique_categories))
print("Day parts:", sorted(unique_day_parts))


# Calculate delivery performance by day part
daypart_stats = {}

for day_part in unique_day_parts:
    segment_orders = [
        order for order in orders
        if order["day_part"] == day_part
    ]

    total_orders = len(segment_orders)

    successful_orders = sum(
        order["within_10_min"] for order in segment_orders
    )

    compliance = (successful_orders / total_orders) * 100

    average_delivery = sum(
        order["delivery_minutes"] for order in segment_orders
    ) / total_orders

    daypart_stats[day_part] = {
        "total_orders": total_orders,
        "successful_orders": successful_orders,
        "compliance": compliance,
        "average_delivery": average_delivery
    }

print("\nDELIVERY PERFORMANCE BY DAY PART")
print("--------------------------------")

for day_part, stats in sorted(daypart_stats.items()):
    print(f"\n{day_part}")
    print("Total orders:", stats["total_orders"])
    print("Orders within 10 minutes:", stats["successful_orders"])
    print("Compliance:", round(stats["compliance"], 2), "%")
    print("Average delivery:", round(stats["average_delivery"], 2), "minutes")



from collections import Counter
import math

def segment_stats(segment_orders):
    delivery_times = [
        order["delivery_minutes"] for order in segment_orders
    ]

    n = len(segment_orders)

    if n == 0:
        return {
            "n": 0,
            "compliance": 0,
            "mean": 0,
            "std_dev": 0,
            "mode": None
        }

    successful_orders = sum(
        order["within_10_min"] for order in segment_orders
    )

    mean = sum(delivery_times) / n

    variance = sum(
        (time - mean) ** 2 for time in delivery_times
    ) / n

    std_dev = math.sqrt(variance)

    frequency = Counter(delivery_times)
    mode = frequency.most_common(1)[0][0]

    return {
        "n": n,
        "compliance": (successful_orders / n) * 100,
        "mean": mean,
        "std_dev": std_dev,
        "mode": mode
    }


# Test the statistics function
print("\nTESTING SEGMENT STATISTICS")
print("--------------------------")

for day_part in sorted(unique_day_parts):
    segment_orders = [
        order for order in orders
        if order["day_part"] == day_part
    ]

    stats = segment_stats(segment_orders)

    print(f"\n{day_part}")
    print("n:", stats["n"])
    print("Compliance:", round(stats["compliance"], 2), "%")
    print("Mean:", round(stats["mean"], 2))
    print("Population standard deviation:", round(stats["std_dev"], 2))
    print("Mode:", stats["mode"])


# Delivery performance by hour
hourly_groups = {}

for order in orders:
    hour = order["order_hour"]
    hourly_groups.setdefault(hour, []).append(order)

print("\nDELIVERY PERFORMANCE BY HOUR")
print("-----------------------------")
print("Hour | Orders | Compliance (%) | Avg Delivery")

for hour in sorted(hourly_groups):
    stats = segment_stats(hourly_groups[hour])

    print(
        hour,
        "|", stats["n"],
        "|", round(stats["compliance"], 2),
        "|", round(stats["mean"], 2)
    )



# Delivery performance by cluster
cluster_groups = {}

for order in orders:
    store = store_lookup[order["store_id"]]
    cluster_id = store["cluster_id"]

    cluster_groups.setdefault(cluster_id, []).append(order)

print("\nDELIVERY PERFORMANCE BY CLUSTER")
print("--------------------------------")
print("Cluster | City | Orders | Compliance (%) | Avg Delivery")

for cluster_id in sorted(cluster_groups):
    stats = segment_stats(cluster_groups[cluster_id])
    cluster = cluster_lookup[cluster_id]

    print(
        cluster["cluster_name"],
        "|", cluster["city"],
        "|", stats["n"],
        "|", round(stats["compliance"], 2),
        "|", round(stats["mean"], 2)
    )



# Delivery performance by category
category_groups = {}

for order in orders:
    category_id = order["category_id"]

    category_groups.setdefault(category_id, []).append(order)

print("\nDELIVERY PERFORMANCE BY CATEGORY")
print("---------------------------------")
print("Category | Orders | Compliance (%) | Avg Delivery")

for category_id in sorted(category_groups):
    stats = segment_stats(category_groups[category_id])
    category = category_lookup[category_id]

    print(
        category["category_name"],
        "|", stats["n"],
        "|", round(stats["compliance"], 2),
        "|", round(stats["mean"], 2)
    )



# Identify the three worst cluster/day-part combinations
cluster_daypart_groups = {}

for order in orders:
    store = store_lookup[order["store_id"]]
    cluster_id = store["cluster_id"]
    day_part = order["day_part"]

    key = (cluster_id, day_part)

    cluster_daypart_groups.setdefault(key, []).append(order)

qualifying_segments = []

for (cluster_id, day_part), segment_orders in cluster_daypart_groups.items():
    if len(segment_orders) >= 100:
        stats = segment_stats(segment_orders)

        qualifying_segments.append({
            "cluster": cluster_lookup[cluster_id]["cluster_name"],
            "day_part": day_part,
            "orders": stats["n"],
            "compliance": stats["compliance"],
            "average_delivery": stats["mean"]
        })

worst_segments = sorted(
    qualifying_segments,
    key=lambda x: x["compliance"]
)[:3]

print("\nTHREE WORST CLUSTER/DAY-PART COMBINATIONS")
print("-----------------------------------------")

for rank, segment in enumerate(worst_segments, start=1):
    print(f"\nRank: {rank}")
    print("Cluster:", segment["cluster"])
    print("Day part:", segment["day_part"])
    print("Orders:", segment["orders"])
    print("Compliance:", round(segment["compliance"], 2), "%")
    print("Average delivery:", round(segment["average_delivery"], 2), "minutes")



# Weekly delivery performance
weekly_groups = {}

for order in orders:
    week = order["order_week"]

    weekly_groups.setdefault(week, []).append(order)

print("\nWEEKLY DELIVERY PERFORMANCE")
print("----------------------------")
print("Week | Orders | Compliance (%) | Avg Delivery")

for week in sorted(weekly_groups):
    stats = segment_stats(weekly_groups[week])

    print(
        week,
        "|", stats["n"],
        "|", round(stats["compliance"], 2),
        "|", round(stats["mean"], 2)
    )



# Reconcile Python totals with MySQL totals
print("\nPYTHON DATA RECONCILIATION")
print("--------------------------")

print("Total clusters:", len(clusters))
print("Total dark stores:", len(dark_stores))
print("Total categories:", len(categories))
print("Total orders:", len(orders))

print(
    "Total delivery minutes:",
    sum(order["delivery_minutes"] for order in orders)
)

print(
    "Total order value:",
    sum(order["order_value_inr"] for order in orders)
)
