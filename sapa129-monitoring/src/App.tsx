import { useMemo, useState } from 'react'
import CaseTable from './components/CaseTable'
import CaseDetail from './components/CaseDetail'
import AddProgressModal from './components/AddProgressModal'
import UpdateStatusModal from './components/UpdateStatusModal'
import UpdateRujukanModal from './components/UpdateRujukanModal'
import Dashboard from './components/Dashboard'
import { useKasusStore } from './store'
import type { Kasus, ProgresItem, StatusKasus } from './types'

function App() {
  const [selected, setSelected] = useState<Kasus | undefined>(undefined)
  const [showProgress, setShowProgress] = useState(false)
  const [showStatus, setShowStatus] = useState(false)
  const [showRujukan, setShowRujukan] = useState(false)
  const addProgress = useKasusStore((s) => s.addProgress)
  const setStatus = useKasusStore((s) => s.setStatus)
  const setRujukan = useKasusStore((s) => s.setRujukan)

  const title = useMemo(() => 'Monitoring Kasus SAPA 129 – UPTD PPA', [])

  return (
    <div className="min-h-screen">
      <header className="bg-white border-b">
        <div className="container-default py-4 flex items-center justify-between">
          <h1 className="text-lg font-semibold">{title}</h1>
        </div>
      </header>
      <main className="container-default py-6 space-y-6">
        <Dashboard />
        <CaseTable
          onDetail={(k) => setSelected(k)}
          onOpenProgress={(k) => { setSelected(k); setShowProgress(true) }}
          onOpenRujukan={(k) => { setSelected(k); setShowRujukan(true) }}
          onOpenStatus={(k) => { setSelected(k); setShowStatus(true) }}
        />
        <CaseDetail kasus={selected} />
      </main>

      {showProgress && (
        <AddProgressModal
          kasus={selected}
          onClose={() => setShowProgress(false)}
          onSubmit={(item: ProgresItem) => {
            if (!selected) return alert('Tidak ada kasus terpilih')
            addProgress(selected.ID_Kasus, item)
          }}
        />
      )}
      {showStatus && (
        <UpdateStatusModal
          kasus={selected}
          onClose={() => setShowStatus(false)}
          onSubmit={(status: StatusKasus) => {
            if (!selected) return alert('Tidak ada kasus terpilih')
            setStatus(selected.ID_Kasus, status)
          }}
        />
      )}
      {showRujukan && (
        <UpdateRujukanModal
          kasus={selected}
          onClose={() => setShowRujukan(false)}
          onSubmit={(jenis, payload) => {
            if (!selected) return alert('Tidak ada kasus terpilih')
            setRujukan(selected.ID_Kasus, jenis, payload)
          }}
        />
      )}
    </div>
  )
}

export default App
