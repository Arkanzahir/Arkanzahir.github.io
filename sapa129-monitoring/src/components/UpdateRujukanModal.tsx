import { useState } from 'react'
import type { Kasus, RujukanStatus } from '../types'

export default function UpdateRujukanModal({ kasus, onClose, onSubmit }: {
  kasus?: Kasus
  onClose: () => void
  onSubmit: (jenis: 'medis' | 'psikolog' | 'hukum', payload: any) => void
}) {
  const [jenis, setJenis] = useState<'medis' | 'psikolog' | 'hukum'>('medis')
  const [status, setStatus] = useState<RujukanStatus>('Proses')
  const [target1, setTarget1] = useState('')
  const [kontak, setKontak] = useState('')
  const [jadwal, setJadwal] = useState('')

  if (!kasus) return null

  const labelFor = {
    medis: 'Faskes',
    psikolog: 'Instansi',
    hukum: 'Lembaga',
  }[jenis]

  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <div>Update Rujukan — {kasus.ID_Kasus}</div>
          <button className="btn" onClick={onClose}>Tutup</button>
        </div>
        <div className="modal-body space-y-3">
          <div>
            <label className="label">Jenis</label>
            <select className="input" value={jenis} onChange={(e) => setJenis(e.target.value as any)}>
              <option value="medis">Medis</option>
              <option value="psikolog">Psikolog</option>
              <option value="hukum">Hukum</option>
            </select>
          </div>
          <div>
            <label className="label">Status</label>
            <select className="input" value={status} onChange={(e) => setStatus(e.target.value as any)}>
              <option>Belum</option>
              <option>Proses</option>
              <option>Selesai</option>
            </select>
          </div>
          <div>
            <label className="label">{labelFor}</label>
            <input className="input" value={target1} onChange={(e) => setTarget1(e.target.value)} />
          </div>
          <div>
            <label className="label">Kontak</label>
            <input className="input" value={kontak} onChange={(e) => setKontak(e.target.value)} />
          </div>
          <div>
            <label className="label">Jadwal</label>
            <input className="input" type="datetime-local" value={jadwal} onChange={(e) => setJadwal(e.target.value)} />
          </div>
        </div>
        <div className="modal-footer">
          <button className="btn" onClick={onClose}>Batal</button>
          <button className="btn btn-primary" onClick={() => {
            const payload: any = { status }
            if (jenis === 'medis') payload.faskes = target1
            if (jenis === 'psikolog') payload.instansi = target1
            if (jenis === 'hukum') payload.lembaga = target1
            if (kontak) payload.kontak = kontak
            if (jadwal) payload.jadwal = jadwal
            onSubmit(jenis, payload)
            onClose()
          }}>Simpan</button>
        </div>
      </div>
    </div>
  )
}
