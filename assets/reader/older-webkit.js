// What foliate uses and WebKit has only since iOS 17.4.
const grouped = (items, keyOf) => {
    const groups = new Map()
    for (const item of items) {
        const key = keyOf(item)
        if (!groups.has(key)) groups.set(key, [])
        groups.get(key).push(item)
    }
    return groups
}
Map.groupBy ??= grouped
Object.groupBy ??= (items, keyOf) => Object.fromEntries(grouped(items, keyOf))
