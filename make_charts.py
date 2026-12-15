"""Draw the README charts from the KPI results in outputs/ (run the SQL files first)."""
import pandas as pd
import matplotlib.pyplot as plt

BLUE, ORANGE, GREY, TEXT = '#257de0', '#f47230', '#9c9c9c', '#191919'

def tidy(ax):
    ax.spines[['top', 'right']].set_visible(False)

# 1. Monthly late rate
monthly = pd.read_csv('outputs/03_kpis_2.csv')
overall = pd.read_csv('outputs/03_kpis_1.csv')['late_pct'][0]
fig, ax = plt.subplots(figsize=(8, 4))
ax.plot(monthly['purchase_month'], monthly['late_pct'], color=BLUE, linewidth=2, marker='o', markersize=4)
ax.axhline(overall, color=GREY, linestyle='--', linewidth=1)
ax.text(0, overall + 0.6, f'Average {overall}%', color=TEXT, fontsize=9)
for month, label in [('2017-11', 'Nov 2017\n(Black Friday month)'), ('2018-03', 'Mar 2018')]:
    row = monthly[monthly['purchase_month'] == month].iloc[0]
    ax.annotate(f"{label}: {row['late_pct']}%", (month, row['late_pct']), textcoords='offset points',
                xytext=(-10, 8), ha='right', fontsize=9, color=TEXT)
ax.set_ylabel('Orders delivered late (%)')
ax.set_title('Late deliveries spike in peak months (orders purchased Jan 2017 - Aug 2018)', loc='left', fontsize=11)
ax.set_xticks(monthly['purchase_month'][::3])
ax.set_ylim(0, 22)
tidy(ax)
plt.tight_layout()
plt.savefig('images/late_rate_by_month.png', dpi=150)

# 2. Review score by lateness
reviews = pd.read_csv('outputs/03_kpis_3.csv')
labels = [l.split('. ')[1] for l in reviews['lateness']]
fig, ax = plt.subplots(figsize=(7, 4))
bars = ax.bar(labels, reviews['avg_review'], color=BLUE, width=0.6)
for bar, score, n in zip(bars, reviews['avg_review'], reviews['orders']):
    ax.text(bar.get_x() + bar.get_width() / 2, score + 0.08, f'{score:.2f}\n({n:,} orders)', ha='center', fontsize=9, color=TEXT)
ax.set_ylabel('Average review score (1-5)')
ax.set_ylim(0, 5.3)
ax.set_title('The later the order, the worse the review', loc='left', fontsize=11)
tidy(ax)
plt.tight_layout()
plt.savefig('images/review_by_lateness.png', dpi=150)

# 3. Share of orders vs share of late orders, top 5 states
states = pd.read_csv('outputs/03_kpis_7.csv')
fig, ax = plt.subplots(figsize=(7, 4))
x = range(len(states))
w = 0.38
b1 = ax.bar([i - w / 2 for i in x], states['share_of_orders_pct'], width=w, color=GREY, label='Share of all orders')
b2 = ax.bar([i + w / 2 for i in x], states['share_of_late_pct'], width=w, color=ORANGE, label='Share of late orders')
for bars in (b1, b2):
    for bar in bars:
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 0.8, f'{bar.get_height():.0f}%', ha='center', fontsize=9, color=TEXT)
ax.set_xticks(list(x))
ax.set_xticklabels(states['customer_state'])
ax.set_xlabel('Customer state (SP = Sao Paulo, RJ = Rio de Janeiro)')
ax.set_ylabel('% of total')
ax.set_ylim(0, 50)
ax.legend(frameon=False)
ax.set_title('Rio de Janeiro gets 13% of orders but 23% of late deliveries', loc='left', fontsize=11)
tidy(ax)
plt.tight_layout()
plt.savefig('images/late_share_by_state.png', dpi=150)
print('Charts saved in images/')
