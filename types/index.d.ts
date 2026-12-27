/** Whether this session holds the approval to use the mouse. */
export type Busy = boolean

declare module 'claude-code' {
  interface PluginState {
    loomcursor: { isBusy: Busy }
  }
}
