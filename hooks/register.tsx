import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { Busy } from '../types'

// A row above the prompt with a Stop button, only while this session holds an approval of job.ps1.
const idle: Busy = false
const isBusy = atom({ plugin: 'loomcursor', key: 'isBusy' } as const, idle)

let turnId: string | undefined
let asking = 0
let timer: { cancel: () => void } | undefined

const folder = async ($: EngineInterface) => `${await $.env.get('LOCALAPPDATA')}/loomcursor`

const isOurs = async ($: EngineInterface) => {
  try {
    const { session } = JSON.parse(await $.fs.read(`${await folder($)}/grant.json`))

    return !session || session === (await $.session.id())
  } catch {
    return false // no approval, or half written: the next look settles it
  }
}

// looks only from the question to the end of the job, never between jobs
const watch = ($: EngineInterface) => {
  timer ??= $.clock.every(500, async () => {
    const busy = await isOurs($)
    if (busy !== (await read($, isBusy))) await update($, isBusy, () => busy)
    if (!busy && asking === 0) {
      timer?.cancel()
      timer = undefined
    }
  })
}

const stop = async ($: EngineInterface) => {
  // without the approval hand.ps1 lets go of the mouse by itself and the glow goes off
  await $.fs.remove(`${await folder($)}/grant.json`).catch(() => {})
  await update($, isBusy, () => false)
  await $.clock.sleep(300) // time to let go of a held mouse button before the turn is cut
  if (turnId !== undefined) await $.turn.abort({ turnId }).catch(() => {})
}

export const register: Register = on => {
  on('session.start', ($, e, next) => {
    watch($) // a reload in the middle of a job

    return next(e)
  })

  on('turn.start', ($, e, next) => {
    if (e.agentId === undefined) turnId = e.turnId

    return next(e)
  })

  on('tool.call', { tool: ['PowerShell', 'Bash'] }, async ($, e, next) => {
    // hand.ps1 too: the question may have gone to the background before it was answered
    if (!/job\.ps1[\s\S]*-Ask|hand\.ps1/.test(e.command)) return next(e)
    asking += 1
    watch($)
    try {
      return await next(e)
    } finally {
      asking -= 1
    }
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (!(await read($, isBusy))) return next(e)
    const { Box, Button, Text } = $.ui.resolve(e)

    return (
      <Box gap="sm" justifyContent="space-between">
        <Text>Claude is using your mouse</Text>
        <Button key="stop" label="Stop" variant="primary" onPress={() => stop($)} />
      </Box>
    )
  })
}
