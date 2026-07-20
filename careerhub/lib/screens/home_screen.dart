class _FilterChipRow extends ConsumerWidget {
  final List<String> filters;

  const _FilterChipRow({required this.filters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch here because this widget's own build() needs to know the
    // current selection to decide which chip renders as selected.
    final selectedFilter = ref.watch(filterNotifierProvider);

    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            for (int i = 0; i < filters.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              FilterChip(
                label: Text(filters[i]),
                selected: filters[i] == selectedFilter,
                onSelected: (_) {
                  // ref.read here, not ref.watch — this callback runs
                  // once per tap to trigger a state change; it doesn't
                  // need a subscription. See README, Assignment-1.3,
                  // Question 1.
                  ref.read(filterNotifierProvider.notifier).select(filters[i]);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}