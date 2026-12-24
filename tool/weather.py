import json
import os
import re
import sys
import time
import urllib.request
from datetime import datetime, timezone

HOURS = 36
URL = "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat={:.2f}&lon={:.2f}"


def kind(symbol):
    if "thunder" in symbol:
        return "t"
    if "snow" in symbol or "sleet" in symbol:
        return "s"
    if "rain" in symbol:
        return "r"
    if symbol.startswith("fog"):
        return "f"
    if symbol.startswith(("clearsky", "fair")):
        return "c"
    return "o"


def hours_of(forecast, start):
    kinds, degrees = [None] * HOURS, [None] * HOURS
    for step in forecast["properties"]["timeseries"]:
        at = datetime.fromisoformat(step["time"].replace("Z", "+00:00"))
        first = round((at - start).total_seconds() / 3600)
        data = step["data"]
        for name, length in (("next_1_hours", 1), ("next_6_hours", 6)):
            if name in data:
                for hour in range(first, first + length):
                    if 0 <= hour < HOURS and kinds[hour] is None:
                        kinds[hour] = kind(data[name]["summary"]["symbol_code"])
                        degrees[hour] = round(data["instant"]["details"]["air_temperature"])
                break
    if None in kinds:
        raise ValueError("forecast has a gap")
    return ["".join(kinds), degrees]


def cities(dart):
    return [(n, float(a), float(b)) for n, a, b in
            re.findall(r"City\('([^']+)', (-?[\d.]+), (-?[\d.]+)", dart)]


def main(out):
    contact = os.environ["WEATHER_CONTACT"]
    start = datetime.now(timezone.utc).replace(minute=0, second=0, microsecond=0)
    found = {}
    places = cities(open("lib/src/features/chart/cities.dart", encoding="utf-8").read())
    for name, latitude, longitude in places:
        request = urllib.request.Request(
            URL.format(latitude, longitude), headers={"User-Agent": f"PiloWeather/1.0 {contact}"})
        try:
            with urllib.request.urlopen(request, timeout=20) as answer:
                found[name] = hours_of(json.load(answer), start)
        except (OSError, ValueError, KeyError) as error:
            print(name, type(error).__name__, file=sys.stderr)
        time.sleep(0.2)
    if len(found) < len(places) * 0.8:
        sys.exit("too few cities answered")
    with open(out, "w", encoding="utf-8") as file:
        json.dump({"from": start.strftime("%Y-%m-%dT%H:%M:%SZ"), "cities": found},
                  file, ensure_ascii=False, separators=(",", ":"))


if __name__ == "__main__":
    main(sys.argv[1])
