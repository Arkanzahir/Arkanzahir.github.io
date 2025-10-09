import { useMemo, useState } from 'react'
import { useKasusStore } from '../store'
import type { Kasus, KategoriPenerima, Pendamping, RiskLevel, StatusKasus } from '../types'
import { format } from 'date-fns'

export default function CaseTable({ onDetail, onOpenProgress, onOpenRujukan, onOpenStatus }: {
  onDetail: (k: Kasus) => void
  onOpenProgress: (k: Kasus) => void
  onOpenRujukan: (k: Kasus) => void
  onOpenStatus: (k: Kasus) => void
}) {
  const kasusList = useKasusStore((s) => s.kasusList)
  const [query, setQuery] = useState('')
  const [filterPendamping, setFilterPendamping] = useState<'' | Pendamping>('')
  const [filterStatus, setFilterStatus] = useState<'' | StatusKasus>('')
  const [filterRisk, setFilterRisk] = useState<'' | RiskLevel>('')
  const [filterKategori, setFilterKategori] = useState<'' | KategoriPenerima>('')

  const filtered = useMemo(() => {
    return kasusList.filter((k) => {
      const q = query.toLowerCase().trim()
      const matchQuery = !q || [k.ID_Kasus, k.korban.nama, k.pendamping, k.jenis_kasus, k.status_kasus]
        .join(' ').toLowerCase().includes(q)
      const matchPendamping = !filterPendamping || k.pendamping === filterPendamping
      const matchStatus = !filterStatus || k.status_kasus === filterStatus
      const matchRisk = !filterRisk || k.risk_level === filterRisk
      const matchKategori = !filterKategori || k.kategori_penerima === filterKategori
      return matchQuery && matchPendamping && matchStatus && matchRisk && matchKategori
    })
  }, [kasusList, query, filterPendamping, filterStatus, filterRisk, filterKategori])

  return (
    <div className="card">
      <div className="card-header">Daftar Kasus</div>
      <div className="card-body space-y-3">
        <div className="grid grid-cols-1 md:grid-cols-5 gap-2">
          <input className="input" placeholder="Cari..." value={query} onChange={(e) => setQuery(e.target.value)} />
          <select className="input" value={filterPendamping} onChange={(e) => setFilterPendamping(e.target.value as any)}>
            <option value="">Pendamping</option>
            <option>Juwita</option>
            <option>Claudia</option>
            <option>Linda</option>
          </select>
          <select className="input" value={filterStatus} onChange={(e) => setFilterStatus(e.target.value as any)}>
            <option value="">Status</option>
            <option>Baru</option>
            <option>Proses</option>
            <option>Rujukan</option>
            <option>Selesai</option>
            <option>Ditutup</option>
          </select>
          <select className="input" value={filterRisk} onChange={(e) => setFilterRisk(e.target.value as any)}>
            <option value="">Risiko</option>
            <option>Rendah</option>
            <option>Sedang</option>
            <option>Tinggi</option>
          </select>
          <select className="input" value={filterKategori} onChange={(e) => setFilterKategori(e.target.value as any)}>
            <option value="">Kategori</option>
            <option>Anak</option>
            <option>Perempuan</option>
          </select>
        </div>
        <div className="overflow-auto">
          <table className="table">
            <thead>
              <tr className="bg-gray-50">
                <th>ID</th>
                <th>Tanggal</th>
                <th>Jenis</th>
                <th>Korban</th>
                <th>Pendamping</th>
                <th>Status</th>
                <th>Risiko</th>
                <th>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((k) => (
                <tr key={k.ID_Kasus} className="hover:bg-gray-50">
                  <td className="font-mono">{k.ID_Kasus}</td>
                  <td>{format(new Date(k.tanggal_register), 'dd MMM yyyy')}</td>
                  <td>{k.jenis_kasus}</td>
                  <td>{k.korban.nama || '-'}</td>
                  <td>{k.pendamping}</td>
                  <td>
                    <span className={`badge ${k.status_kasus === 'Baru' ? 'badge-yellow' : k.status_kasus === 'Proses' ? 'badge-green' : 'badge'}`}>{k.status_kasus}</span>
                  </td>
                  <td>
                    <span className={`badge ${k.risk_level === 'Tinggi' ? 'badge-red' : k.risk_level === 'Sedang' ? 'badge-yellow' : 'badge-green'}`}>{k.risk_level}</span>
                  </td>
                  <td>
                    <div className="flex gap-2">
                      <button className="btn" onClick={(e) => { e.stopPropagation(); onDetail(k) }}>Detail</button>
                      <button className="btn" onClick={(e) => { e.stopPropagation(); onOpenProgress(k) }}>Progres</button>
                      <button className="btn" onClick={(e) => { e.stopPropagation(); onOpenRujukan(k) }}>Rujukan</button>
                      <button className="btn" onClick={(e) => { e.stopPropagation(); onOpenStatus(k) }}>Status</button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  )
}
