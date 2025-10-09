import type { Kasus, StatusKasus } from '../types'
import { useState } from 'react'

export default function UpdateStatusModal({ kasus, onClose, onSubmit }: {
  kasus?: Kasus
  onClose: () => void
  onSubmit: (status: StatusKasus) => void
}) {
  const [status, setStatus] = useState<StatusKasus>('Proses')
  if (!kasus) return null
  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <div>Update Status — {kasus.ID_Kasus}</div>
          <button className="btn" onClick={onClose}>Tutup</button>
        </div>
        <div className="modal-body space-y-3">
          <div>
            <label className="label">Status Baru</label>
            <select className="input" value={status} onChange={(e) => setStatus(e.target.value as StatusKasus)}>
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
          <button className="btn btn-primary" onClick={() => { onSubmit(status); onClose() }}>Simpan</button>
        </div>
      </div>
    </div>
  )
}
