"""Downloads CC0 materials and props from Poly Haven. usage: fetch_polyhaven.py OUTDIR"""
import json, os, sys, urllib.request, concurrent.futures as cf
OUT = sys.argv[1]
TEX = """medieval_wall_02 stone_brick_wall_001 monastery_stone_floor seaworn_stone_tiles mossy_stone_wall old_mosaic_floor
medieval_blocks_02 dirt_floor rock_wall_10 decrepit_wallpaper worn_plaster_wall dark_paneled_wood wood_floor_worn dirty_carpet
dirty_tiles old_linoleum_flooring_01 damaged_plaster long_white_tiles rock_wall_16 coast_land_rocks_01 dark_rock_02 slate_floor
volcanic_herringbone_01 volcanic_rock_tiles large_sandstone_blocks burned_ground_01 marble_cliff_05 slab_tiles dark_rock
rusty_metal_04 metal_plate_02 rusty_metal_05 metal_plate rusted_shutter medieval_wood dark_wooden_planks brown_leather
velour_velvet hessian_230""".split()
MDL = """gothic_statue large_castle_door large_iron_gate marble_bust_01 lion_head bull_head old_gas_mask service_pistol bolt_action_rifle_7_62
brass_candleholders wooden_candlestick lantern_chandelier_01 Chandelier_03 wooden_lantern_01 Lantern_01 vintage_oil_lamp GothicBed_01
GothicCabinet_01 GothicCommode_01 gothic_coffee_table WoodenChair_01 dining_table painted_wooden_chair_01 Rockingchair_01 Television_01
vintage_grandfather_clock_01 vintage_telephone_wall_clock vintage_radio_transceiver cassette_player old_bed_frame wheelchair_01
painted_wooden_bench wooden_crate_01 wooden_barrels_01 wine_barrel_01 treasure_chest ornate_war_hammer ornate_medieval_mace antique_estoc
ornate_medieval_dagger kite_shield sledgehammer_01 rusted_hacksaw ornate_mirror_01 fancy_picture_frame_01 standing_picture_frame_01
book_encyclopedia_set_01 decorative_book_set_01 boulder_01 namaqualand_boulder_02 rock_moss_set_01 moon_rock_01 coast_rocks_01
dead_tree_trunk root_cluster_01 modular_industrial_pipes_01 metal_tool_chest bench_vice_01 drill_press_01 vintage_microscope chemistry_set
medical_box wooden_bucket_01 lifebuoy ship_pinnace rubber_duck_toy carved_wooden_elephant Sofa_01 electric_stove street_rat
wooden_bookshelf_worn vintage_suitcase ammo_box stick_grenade caged_hanging_light cannon_01 brass_goblets mantel_clock_01 old_military_compressor""".split()
def get(url, path):
    if os.path.exists(path) and os.path.getsize(path) > 0: return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    for i in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "asset-fetch/1.0"})
            d = urllib.request.urlopen(req, timeout=60).read()
            open(path, "wb").write(d); return
        except Exception as e:
            err = e
    print("FAIL", url, err)
def files(a):
    req = urllib.request.Request(f"https://api.polyhaven.com/files/{a}", headers={"User-Agent": "asset-fetch/1.0"})
    try: return a, json.load(urllib.request.urlopen(req, timeout=60))
    except Exception as e: print("NOFILES", a, e); return a, None
jobs = []
with cf.ThreadPoolExecutor(24) as ex:
    for a, f in ex.map(files, TEX):
        if not f: continue
        for k, res, tag in (("Diffuse", "2k", "diff"), ("nor_gl", "2k", "nor"), ("arm", "2k", "arm")):
            e = f.get(k) or f.get(k.lower())
            if not e: print("missing", a, k, list(f)); continue
            jobs.append((e[res]["jpg"]["url"], f"{OUT}/tex/{a}_{tag}.jpg"))
    for a, f in ex.map(files, MDL):
        if not f: continue
        if "gltf" not in f: print("no gltf", a); continue
        g = f["gltf"].get("1k") or list(f["gltf"].values())[0]
        g = g["gltf"]
        jobs.append((g["url"], f"{OUT}/mdl/{a}/{a}.gltf"))
        for rel, inc in g["include"].items(): jobs.append((inc["url"], f"{OUT}/mdl/{a}/{rel}"))
    list(ex.map(lambda j: get(*j), jobs))
print(len(jobs), "files")
