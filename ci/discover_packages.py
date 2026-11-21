#!/usr/bin/env python3
"""Discover packages and compute build order for GitHub Actions matrix."""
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

# Build adjacency list
graph = defaultdict(list)
indegree = defaultdict(int)
name_to_recipe = {}

for r in recipes:
    name = r['name']
    name_to_recipe[name] = r
    indegree[name] = 0

recipe_names = set(name_to_recipe.keys())

# Only use 'depends' (runtime package deps) for the build graph.
# 'makedepends' are system build tools (gcc, meson, etc.) installed from the host.
# Only count deps that are actual recipes we build — missing deps are assumed
# to be available from the host system.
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
    print("ERROR: Circular dependency detected", file=sys.stderr)
    sys.exit(1)

# Group by level (packages that can build in parallel)
levels = []
name_to_level = {}
for name in order:
    deps = set(name_to_recipe[name].get('depends', []))
    level = max([name_to_level.get(d, -1) for d in deps], default=-1) + 1
    name_to_level[name] = level
    while len(levels) <= level:
        levels.append([])
    levels[level].append(name)

# Output matrix for GitHub Actions
matrix = {'include': []}
for level, pkgs in enumerate(levels):
    for pkg_name in pkgs:
        r = name_to_recipe[pkg_name]
        arches = r.get('arch', ['x86_64', 'aarch64'])
        for arch in arches:
            matrix['include'].append({
                'package': pkg_name,
                'path': r['_dir'],
                'arch': arch,
                'level': level
            })

print(json.dumps(matrix, separators=(',', ':')))