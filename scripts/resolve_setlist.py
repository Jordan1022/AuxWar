#!/usr/bin/env python3
import sys, json, urllib.parse, urllib.request

# Edit this list. Format: "query terms | Category". Keep ~5 per category.
SEED = [
    # Current Hits
    ("Espresso Sabrina Carpenter", "Current Hits"),
    ("Not Like Us Kendrick Lamar", "Current Hits"),
    ("Beautiful Things Benson Boone", "Current Hits"),
    ("A Bar Song Tipsy Shaboozey", "Current Hits"),
    ("Birds of a Feather Billie Eilish", "Current Hits"),
    ("Ordinary Alex Warren", "Current Hits"),
    # 2010s Rap
    ("Sicko Mode Travis Scott", "2010s Rap"),
    ("HUMBLE Kendrick Lamar", "2010s Rap"),
    ("God's Plan Drake", "2010s Rap"),
    ("Mask Off Future", "2010s Rap"),
    ("Congratulations Post Malone", "2010s Rap"),
    ("Old Town Road Lil Nas X", "2010s Rap"),
    # Classic Rock
    ("Mr. Brightside The Killers", "Classic Rock"),
    ("Sweet Child O Mine Guns N Roses", "Classic Rock"),
    ("Don't Stop Believin Journey", "Classic Rock"),
    ("Back In Black AC/DC", "Classic Rock"),
    ("Bohemian Rhapsody Queen", "Classic Rock"),
    ("Livin' on a Prayer Bon Jovi", "Classic Rock"),
    # One-Hit Wonders
    ("Take On Me a-ha", "One-Hit Wonders"),
    ("Come On Eileen Dexys Midnight Runners", "One-Hit Wonders"),
    ("Somebody That I Used to Know Gotye", "One-Hit Wonders"),
    ("Gangnam Style PSY", "One-Hit Wonders"),
    ("Ice Ice Baby Vanilla Ice", "One-Hit Wonders"),
    # Movie/TV Themes
    ("Ghostbusters Ray Parker Jr", "Movie/TV Themes"),
    ("Eye of the Tiger Survivor", "Movie/TV Themes"),
    ("Footloose Kenny Loggins", "Movie/TV Themes"),
    ("I'll Be There for You The Rembrandts", "Movie/TV Themes"),
    ("The Office Theme", "Movie/TV Themes"),
    # Surf & Summer (final round, double points)
    ("Surfin USA The Beach Boys", "Surf & Summer"),
    ("Wipe Out The Surfaris", "Surf & Summer"),
    ("Island in the Sun Weezer", "Surf & Summer"),
    ("Santeria Sublime", "Surf & Summer"),
    ("Walking on Sunshine Katrina and the Waves", "Surf & Summer"),
]

def lookup(query):
    url = "https://itunes.apple.com/search?" + urllib.parse.urlencode(
        {"term": query, "entity": "song", "limit": 1})
    with urllib.request.urlopen(url) as r:
        data = json.load(r)
    if not data["results"]:
        return None
    x = data["results"][0]
    if not x.get("previewUrl"):
        return None
    return x

def main():
    print("// paste into SongCatalog.all")
    for query, category in SEED:
        x = lookup(query)
        if not x:
            print(f"// NO MATCH: {query}")
            continue
        year = int((x.get("releaseDate") or "0000")[:4])
        title = x["trackName"].replace('"', '\\"')
        artist = x["artistName"].replace('"', '\\"')
        print(f'    Song(id: {x["trackId"]}, title: "{title}", artist: "{artist}", '
              f'year: {year}, category: "{category}"),  // {query}')

if __name__ == "__main__":
    main()
