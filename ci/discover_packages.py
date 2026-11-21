#!/usr/bin/env python3
"""Discover packages and compute build order. Saves to ci/build-order.txt."""
import yaml, json, sys, os
from collections import defaultdict, deque

recipes = []
for root, dirs, files in os.walk('packages'):
    if 'recipe.yml' in files:
        path = os.path.join(root, 'recipe.yml')
        with open(path) as f:
            recipe = yaml.safe_load(f)
            recipe['_path'] = path
            recipe['_dir'] = root
            recipes.append(recipe)

recipe_names = set(r['name'] for r in recipes)

# Build adjacency list using only 'depends' that are actual recipes
graph = defaultdict(list)
indegree = defaultdict(int)
name_to_recipe = {}

for r in recipes:
    name = r['name']
    name_to_recipe[name] = r
    indegree[name] = 0

for r in recipes:
    name = r['name']
    for dep in r.get('depends', []):
        if dep in recipe_names:
            graph[dep].append(name)
            indegree[name] += 1

# Topological sort (Kahn's algorithm)
queue = deque([n for n in indegree if indegree[n] == 0])
order = []
while queue:
    n = queue.popleft()
    order.append(n)
    for m in graph[n]:
        indegree[m] -= 1
        if indegree[m] == 0:
            queue.append(m)

if len(order) != len(recipes):
    print(f"ERROR: Circular dependency detected. Built {len(order)}/{len(recipes)}", file=sys.stderr)
    sys.exit(1)

# Group by level (packages that can build in parallel)
levels = []
name_to_level = {}
for name in order:
    deps = set(name_to_recipe[name].get('depends', []))
    deps = deps & recipe_names  # only recipe deps
    level = max([name_to_level.get(d, -1) for d in deps], default=-1) + 1
    name_to_level[name] = level
    while len(levels) <= level:
        levels.append([])
    levels[level].append(name)

# Output: write build order file (name|path|arch per line)
output_file = sys.argv[1] if len(sys.argv) > 1 else 'ci/build-order.txt'
os.makedirs(os.path.dirname(output_file), exist_ok=True)

with open(output_file, 'w') as out:
    for level, pkgs in enumerate(levels):
        for pkg_name in pkgs:
            r = name_to_recipe[pkg_name]
            arches = r.get('arch', ['x86_64', 'aarch64'])
            for arch in arches:
                out.write(f"{pkg_name}|{r['_dir']}|{arch}\n")

print(f"Discovered {len(recipes)} packages, {sum(len(p) for p in levels)} build jobs across {len(levels)} levels")