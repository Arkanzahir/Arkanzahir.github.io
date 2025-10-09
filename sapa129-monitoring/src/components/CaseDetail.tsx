import { format } from 'date-fns'
import type { Kasus } from '../types'

export default function CaseDetail({ kasus }: { kasus: Kasus | undefined }) {
  if (!kasus) return (
    <div className="card"><div className="card-body">Pilih kasus untuk melihat detail.</div></div>
  )

  return (
    <div className="card">
      <div className="card-header">Detail Kasus {kasus.ID_Kasus}</div>
      <div className="card-body space-y-4">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <div className="text-sm text-gray-500">Tanggal Register</div>
            <div>{format(new Date(kasus.tanggal_register), 'dd MMM yyyy HH:mm')}</div>
          </div>
          <div>
            <div className="text-sm text-gray-500">Jenis Kasus</div>
            <div>{kasus.jenis_kasus}</div>
          </div>
          <div>
            <div className="text-sm text-gray-500">Status</div>
            <div>{kasus.status_kasus}</div>
          </div>
          <div>
            <div className="text-sm text-gray-500">Kategori</div>
            <div>{kasus.kategori_penerima}</div>
          </div>
          <div>
            <div className="text-sm text-gray-500">Pendamping</div>
            <div>{kasus.pendamping}</div>
          </div>
          <div>
            <div className="text-sm text-gray-500">Risiko</div>
            <div>{kasus.risk_level}</div>
          </div>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <div className="font-semibold mb-2">Korban</div>
            <div className="space-y-1 text-sm">
              <div>Nama: {kasus.korban.nama || '-'}</div>
              <div>Umur: {kasus.korban.umur ?? '-'}</div>
              <div>JK: {kasus.korban.jk ?? '-'}</div>
              <div>Alamat: {kasus.korban.alamat ?? '-'}</div>
            </div>
          </div>
          <div>
            <div className="font-semibold mb-2">Pelapor</div>
            <div className="space-y-1 text-sm">
              <div>Nama: {kasus.pelapor.nama || '-'}</div>
              <div>Kontak: {kasus.pelapor.kontak ?? '-'}</div>
              <div>Hubungan: {kasus.pelapor.hubungan ?? '-'}</div>
              <div>Alamat: {kasus.pelapor.alamat ?? '-'}</div>
              <div>Pelapor adalah korban: {kasus.pelapor.pelapor_adalah_korban ? 'Ya' : 'Tidak'}</div>
            </div>
          </div>
        </div>
        <div>
          <div className="font-semibold mb-2">Rujukan</div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-2 text-sm">
            <div className="card">
              <div className="card-header">Medis</div>
              <div className="card-body space-y-1">
                <div>Status: {kasus.rujukan.medis.status}</div>
                <div>Faskes: {kasus.rujukan.medis.faskes ?? '-'}</div>
                <div>Kontak: {kasus.rujukan.medis.kontak ?? '-'}</div>
                <div>Jadwal: {kasus.rujukan.medis.jadwal ?? '-'}</div>
              </div>
            </div>
            <div className="card">
              <div className="card-header">Psikolog</div>
              <div className="card-body space-y-1">
                <div>Status: {kasus.rujukan.psikolog.status}</div>
                <div>Instansi: {kasus.rujukan.psikolog.instansi ?? '-'}</div>
                <div>Kontak: {kasus.rujukan.psikolog.kontak ?? '-'}</div>
                <div>Jadwal: {kasus.rujukan.psikolog.jadwal ?? '-'}</div>
              </div>
            </div>
            <div className="card">
              <div className="card-header">Hukum</div>
              <div className="card-body space-y-1">
                <div>Status: {kasus.rujukan.hukum.status}</div>
                <div>Lembaga: {kasus.rujukan.hukum.lembaga ?? '-'}</div>
                <div>Kontak: {kasus.rujukan.hukum.kontak ?? '-'}</div>
                <div>No LP/SP2HP: {kasus.rujukan.hukum.nomor_lp_sp2hp ?? '-'}</div>
                <div>Jadwal: {kasus.rujukan.hukum.jadwal ?? '-'}</div>
              </div>
            </div>
          </div>
        </div>
        <div>
          <div className="font-semibold mb-2">Timeline Progres</div>
          <ul className="space-y-2 text-sm">
            {kasus.progres.map((p, idx) => (
              <li key={idx} className="card">
                <div className="card-body">
                  <div className="flex items-center justify-between">
                    <div className="font-medium">{p.tipe}</div>
                    <div className="text-gray-500">{format(new Date(p.tanggal), 'dd MMM yyyy HH:mm')}</div>
                  </div>
                  <div className="mt-1">{p.keterangan}</div>
                  {p.agenda ? <div className="text-gray-500">Agenda: {p.agenda}</div> : null}
                  {p.status_after ? <div className="text-gray-500">Status → {p.status_after}</div> : null}
                </div>
              </li>
            ))}
          </ul>
        </div>
      </div>
    </div>
  )
}
