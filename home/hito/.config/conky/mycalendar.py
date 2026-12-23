import calendar, datetime
now = datetime.datetime.now()
circled = "①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳㉑㉒㉓㉔㉕㉖㉗㉘㉙㉚㉛"
print(f"      {now.month}月 {now.year}")
print("日 月 火 水 木 金 土")
for week in calendar.monthcalendar(now.year, now.month):
    cells = []
    for day in week:
        if day == 0:
            cells.append("  ")
        elif day == now.day:
            cells.append(f"${{color yellow}}{day:2d}${{color}}")
        else:
            cells.append(f"{day:2d}")
    print(" ".join(cells))
