// The Stop button above the prompt. Run: claude plugin test .
import { expect, mock, test } from 'claude-code/testing'

const BAND = { plugin: 'loomcursor', component: 'AbovePrompt', surface: 'vscode', props: { hasSurvey: false, isCollapsed: false, isWorking: true, maxRows: 10, bodyColumns: 80, scroll: { offset: 0, bodyRows: 10 }, view: {} } } as const

test('Stop shows only during our own job, takes the approval away, then cuts the turn', async ($, on) => {
  const clock = mock.clock(on)
  let grant: string | undefined
  const did: string[] = []
  on('env.get', () => ({ value: 'C:/x' }))
  on('session.id', () => ({ value: 'mine' }))
  on('fs.read', () => (grant === undefined ? { deny: 'ENOENT' } : { value: grant }))
  on('fs.remove', (_, e) => {
    did.push(`remove ${e.path.replaceAll('\\', '/')}`)
    grant = undefined
    return { value: undefined }
  })
  on('turn.abort', (_, e) => {
    did.push(`abort ${e.turnId}`)
    return { value: undefined }
  })
  on('turn.start', (_, e) => ({ turnId: e.turnId }))
  on('tool.call', () => ({ result: {} }))
  on('ui.render', ($, e) => {
    const { Text } = $.ui.resolve(e)
    return <Text>engine</Text>
  })
  const ask = () => $.tool.call({ tool: 'PowerShell', command: '& "x/job.ps1" -Ask -App "notepad"' })

  await $.turn.start({ turnId: 't1', text: '' })
  const ui = await $.ui.mount(BAND)
  expect(await ui.find({ key: 'stop' })).toBeUndefined()

  grant = JSON.stringify({ session: 'other' })
  await ask()
  await clock.advance(600)
  expect(await ui.find({ key: 'stop' })).toBeUndefined()

  grant = JSON.stringify({ session: 'mine' })
  await ask()
  await clock.advance(600)
  expect(await ui.find({ key: 'stop' })).toBeDefined()

  const press = ui.press({ key: 'stop' })
  await clock.advance(400)
  await press
  expect(did).toEqual(['remove C:/x/loomcursor/grant.json', 'abort t1'])
  expect(await ui.find({ key: 'stop' })).toBeUndefined()
})
