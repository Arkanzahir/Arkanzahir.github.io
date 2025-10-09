import { useState, useEffect } from 'react'
import type { Kasus, ProgresItem, ProgresTipe, StatusKasus } from '../types'

export default function AddProgressModal({ kasus, onClose, onSubmit }: {
  kasus?: Kasus
  onClose: () => void
  onSubmit: (item: ProgresItem) => void
}) {
  const [tanggal, setTanggal] = useState<string>(new Date().toISOString())
  const [tipe, setTipe] = useState<ProgresTipe>('Rujukan')
  const [keterangan, setKeterangan] = useState('')
  const [agenda, setAgenda] = useState('')
  const [statusAfter, setStatusAfter] = useState<'' | StatusKasus>('')

  useEffect(() => {
    if (!kasus) return
  }, [kasus])

  if (!kasus) return null

  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <div>Tambah Progres — {kasus.ID_Kasus}</div>
          <button className="btn" onClick={onClose}>Tutup</button>
        </div>
        <div className="modal-body space-y-3">
          <div>
            <label className="label">Tanggal</label>
            <input type="datetime-local" className="input" value={tanggal.slice(0,16)} onChange={(e) => setTanggal(new Date(e.target.value).toISOString())} />
          </div>
          <div>
            <label className="label">Tipe</label>
            <select className="input" value={tipe} onChange={(e) => setTipe(e.target.value as ProgresTipe)}>
              <option>Rujukan</option>
              <option>Konseling</option>
              <option>Hukum</option>
              <option>Mediasi</option>
              <option>Home-Visit</option>
              <option>Lainnya</option>
            </select>
          </div>
          <div>
            <label className="label">Keterangan</label>
            <textarea className="input" rows={3} value={keterangan} onChange={(e) => setKeterangan(e.target.value)} />
          </div>
          <div>
            <label className="label">Agenda (Opsional)</label>
            <input className="input" value={agenda} onChange={(e) => setAgenda(e.target.value)} />
          </div>
          <div>
            <label className="label">Update Status Setelah (Opsional)</label>
            <select className="input" value={statusAfter} onChange={(e) => setStatusAfter(e.target.value as any)}>
              <option value="">-</option>
              <option>Baru</option>
              <option>Proses</option>
              <option>Rujukan</option>
              <option>Selesai</option>
              <option>Ditutup</option>
            </select>
          </div>
        </div>
        <div className="modal-footer">
          <button className="btn" onClick={onClose}>Batal</button>
          <button className="btn btn-primary" onClick={() => {
            if (!keterangan.trim()) { alert('Keterangan wajib diisi'); return }
            const item: ProgresItem = { tanggal, tipe, keterangan, agenda: agenda || undefined, status_after: (statusAfter || undefined) as StatusKasus | undefined }
            onSubmit(item)
            onClose()
          }}>Simpan</button>
        </div>
      </div>
    </div>
  )
}
