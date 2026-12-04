/** Removes everything a call to `install()` added. */
export type Uninstall = () => void;

/**
 * Installs the polyfill in the current document and returns a function that undoes it.
 *
 * The polyfill has no behaviour yet, so installing changes nothing and there is nothing to undo.
 */
export function install(): Uninstall {
  return () => {};
}
