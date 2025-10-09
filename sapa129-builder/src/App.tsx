import { useEffect, useState } from 'react'

type Mode = 'assistive' | 'autonomous'

function App() {
  const [agentName, setAgentName] = useState('SAPA129 Builder')
  const [mode, setMode] = useState<Mode>('assistive')
  const [systemPrompt, setSystemPrompt] = useState('')

  useEffect(() => {
    const saved = localStorage.getItem('sapa129-config')
    if (!saved) return
    try {
      const parsed = JSON.parse(saved) as {
        agentName?: string
        mode?: Mode
        systemPrompt?: string
      }
      if (parsed.agentName) setAgentName(parsed.agentName)
      if (parsed.mode === 'assistive' || parsed.mode === 'autonomous') setMode(parsed.mode)
      if (typeof parsed.systemPrompt === 'string') setSystemPrompt(parsed.systemPrompt)
    } catch {
      // ignore invalid saved state
    }
  }, [])

  function handleSave() {
    const config = { agentName, mode, systemPrompt }
    localStorage.setItem('sapa129-config', JSON.stringify(config))
  }

  return (
    <main className="mx-auto max-w-3xl p-6">
      <header className="mb-8">
        <h1 className="text-3xl font-bold tracking-tight">{agentName}</h1>
        <p className="mt-1 text-sm text-gray-600">Configure mode and system prompt.</p>
      </header>

      <section className="mb-6">
        <label htmlFor="agentName" className="block text-sm font-medium text-gray-700">Name</label>
        <input
          id="agentName"
          type="text"
          value={agentName}
          onChange={(e) => setAgentName(e.target.value)}
          className="mt-2 w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-gray-900 shadow-sm focus:border-indigo-500 focus:outline-none focus:ring-2 focus:ring-indigo-200"
          placeholder="Agent name"
        />
      </section>

      <section className="mb-6">
        <span className="block text-sm font-medium text-gray-700">Default Behavior</span>
        <div className="mt-2 inline-flex overflow-hidden rounded-lg border border-gray-300 bg-white shadow-sm">
          <button
            type="button"
            aria-pressed={mode === 'assistive'}
            onClick={() => setMode('assistive')}
            className={`px-4 py-2 text-sm font-medium ${
              mode === 'assistive' ? 'bg-indigo-600 text-white' : 'text-gray-700 hover:bg-gray-50'
            }`}
          >
            Assistive
          </button>
          <button
            type="button"
            aria-pressed={mode === 'autonomous'}
            onClick={() => setMode('autonomous')}
            className={`px-4 py-2 text-sm font-medium ${
              mode === 'autonomous' ? 'bg-indigo-600 text-white' : 'text-gray-700 hover:bg-gray-50'
            }`}
          >
            Autonomous (with confirmations)
          </button>
        </div>
      </section>

      <section className="mb-8">
        <div className="flex items-center justify-between">
          <label htmlFor="systemPrompt" className="block text-sm font-medium text-gray-700">System Prompt</label>
          <button
            type="button"
            onClick={() => setSystemPrompt('pakai prompt siap-tempel di bagian #2')}
            className="text-xs font-medium text-indigo-600 hover:text-indigo-500"
          >
            Use template note
          </button>
        </div>
        <textarea
          id="systemPrompt"
          value={systemPrompt}
          onChange={(e) => setSystemPrompt(e.target.value)}
          rows={10}
          placeholder="Paste prompt siap-tempel dari #2 di sini"
          className="mt-2 w-full resize-y rounded-md border border-gray-300 bg-white px-3 py-2 text-gray-900 shadow-sm focus:border-indigo-500 focus:outline-none focus:ring-2 focus:ring-indigo-200"
        />
        <p className="mt-2 text-xs text-gray-500">
          Tip: Default is <span className="font-medium">Assistive</span>. Switch to
          <span className="font-medium"> Autonomous (with confirmations)</span> when ready.
        </p>
      </section>

      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={handleSave}
          className="rounded-md bg-indigo-600 px-4 py-2 text-sm font-semibold text-white shadow hover:bg-indigo-500 focus:outline-none focus:ring-2 focus:ring-indigo-300"
        >
          Save configuration
        </button>
        <span className="text-xs text-gray-500">Saved locally in your browser.</span>
      </div>
    </main>
  )
}

export default App
