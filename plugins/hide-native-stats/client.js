/**
 * Hide the built-in composer statistics pills.
 *
 * ui-chat registers one `conversation.composer.dock` entry per pill, and each
 * pill's outer span carries `data-composer-stat="activity"` or `"usage"`.
 * No chat setting turns them off (`performanceUsage` only offers `compact` and
 * `detailed`), so this module adds one scoped stylesheet rule instead of
 * touching the host's React tree.
 */
window.__ModuleLoader__.load({
  id: '@local/hide-native-stats',
  factory(require) {
    const CSS_TEXT = [
      '[data-composer-stat="activity"],',
      '[data-composer-stat="usage"] { display: none !important; }',
      '',
    ].join('\n');

    return {
      apply(ctx) {
        ctx.effect(() => {
          const style = document.createElement('style');
          style.setAttribute('data-hide-native-stats', '');
          style.textContent = CSS_TEXT;
          document.head.append(style);
          return () => {
            style.remove();
          };
        });
      },
    };
  },
});
