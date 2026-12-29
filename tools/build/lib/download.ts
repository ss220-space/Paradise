import fs from 'node:fs';
import Juke from '../juke/index.js';

const ATTEMPTS = 3;
const ATTEMPT_TIMEOUT_MS = 120_000;
const PAUSE_MS = 5_000;

/** Downloads `url` into `file`. The file is written only once the download is complete. */
export async function downloadFile(url: string, file: string): Promise<void> {
  for (let attempt = 1; ; attempt++) {
    try {
      const response = await fetch(url, {
        signal: AbortSignal.timeout(ATTEMPT_TIMEOUT_MS),
      });
      if (!response.ok) {
        throw new Error(`Status ${response.status}`);
      }
      fs.writeFileSync(file, Buffer.from(await response.arrayBuffer()));
      return;
    } catch (err) {
      const message = err instanceof Error ? err.message : String(err);
      Juke.logger.error(`Failed to download ${url}: ${message}`);
      if (attempt === ATTEMPTS) {
        throw err;
      }
      await new Promise((resolve) => setTimeout(resolve, PAUSE_MS));
    }
  }
}
