// Configuration step: progress of the first run job, refreshed until it
// ends (reload) or fails (error message)
import { onPage } from 'hajimari/events';

function refresh(progress, signal) {
    const delay = (parseFloat(progress.dataset.refreshAfter) || 6) * 1000;
    const timer = setTimeout(() => {
        fetch(progress.dataset.url, { headers: { Accept: 'text/html', 'X-Requested-With': 'XMLHttpRequest' }, credentials: 'same-origin', signal })
            .then((response) => (response.ok ? response.text() : Promise.reject(response)))
            .then((html) => {
                const container = document.createElement('div');
                container.innerHTML = html;
                const error = container.querySelector('#configuration-error');
                if (error) {
                    const running = document.getElementById('conf-running');
                    if (running) running.replaceWith(error);
                    return;
                }
                const newProgress = container.querySelector('#running-progress');
                if (!newProgress) return;
                if (parseFloat(newProgress.dataset.value) >= 100) {
                    window.location.reload();
                    return;
                }
                progress.replaceWith(newProgress);
                refresh(newProgress, signal);
            })
            .catch(() => {
                if (!signal.aborted) refresh(progress, signal);
            });
    }, delay);
    signal.addEventListener('abort', () => clearTimeout(timer));
}

onPage((signal) => {
    const progress = document.querySelector('#running-progress[data-refresh-after]');
    if (progress) refresh(progress, signal);
});
