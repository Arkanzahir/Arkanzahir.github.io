import { useMemo, useState } from 'react';
import { useParams, Link } from 'react-router-dom';
import { useCasesStore } from '../store/cases';
import Modal from '../components/Modal';
import ProgressForm from '../components/forms/ProgressForm';
import UpdateStatusForm from '../components/forms/UpdateStatusForm';
import UpdateRujukanForm from '../components/forms/UpdateRujukanForm';
import { formatDate } from '../utils/format';

export default function CaseDetail() {
  const { id } = useParams();
  const { cases } = useCasesStore();
  const kasus = useMemo(() => cases.find((c) => c.id === id), [cases, id]);

  const [openProgress, setOpenProgress] = useState(false);
  const [openStatus, setOpenStatus] = useState(false);
  const [openRujukan, setOpenRujukan] = useState(false);

  if (!kasus) {
    return (
      <div className="space-y-4">
        <div className="text-gray-700">Kasus tidak ditemukan.</div>
        <Link to="/cases" className="text-blue-600">Kembali ke daftar kasus</Link>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <h2 className="text-xl font-semibold">{kasus.nomorLaporan}</h2>
        <div className="flex gap-2">
          <button className="px-3 py-2 rounded-md bg-blue-600 text-white" onClick={() => setOpenProgress(true)}>+ Tambah Progres</button>
          <button className="px-3 py-2 rounded-md border" onClick={() => setOpenStatus(true)}>Update Status</button>
          <button className="px-3 py-2 rounded-md border" onClick={() => setOpenRujukan(true)}>Update Rujukan</button>
        </div>
      </div>

      <div className="bg-white border rounded-lg p-4">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-3 text-sm">
          <Info label="Korban" value={kasus.namaKorban} />
          <Info label="Jenis Kelamin" value={kasus.jenisKelamin} />
          <Info label="Umur" value={String(kasus.umur)} />
          <Info label="Kategori" value={kasus.kategori} />
          <Info label="Jenis Kasus" value={kasus.jenisKasus} />
          <Info label="Pendamping" value={kasus.pendamping} />
          <Info label="Risiko" value={kasus.risiko} />
          <Info label="Status" value={kasus.statusKasus} />
          <Info label="Tanggal Masuk" value={formatDate(kasus.tanggalMasuk)} />
          <Info
            label="Rujukan"
            value={kasus.rujukan ? `${kasus.rujukan.instansi}${kasus.rujukan.tanggal ? ' • ' + formatDate(kasus.rujukan.tanggal) : ''}` : '-'}
          />
        </div>
      </div>

      <div className="bg-white border rounded-lg">
        <div className="px-4 py-3 border-b font-semibold">Progres</div>
        <ul className="divide-y">
          {kasus.progres.map((p) => (
            <li key={p.id} className="p-4 text-sm">
              <div className="font-medium">{formatDate(p.tanggal)}{p.statusSetelah ? ` • Status: ${p.statusSetelah}` : ''}</div>
              <div className="text-gray-700 whitespace-pre-wrap">{p.deskripsi}</div>
            </li>
          ))}
        </ul>
        {kasus.progres.length === 0 && <div className="p-4 text-center text-gray-600">Belum ada progres</div>}
      </div>

      <Modal title="Tambah Progres" open={openProgress} onClose={() => setOpenProgress(false)}>
        <ProgressForm caseId={kasus.id} onSubmitted={() => setOpenProgress(false)} />
      </Modal>
      <Modal title="Update Status" open={openStatus} onClose={() => setOpenStatus(false)}>
        <UpdateStatusForm caseId={kasus.id} initial={kasus.statusKasus} onSubmitted={() => setOpenStatus(false)} />
      </Modal>
      <Modal title="Update Rujukan" open={openRujukan} onClose={() => setOpenRujukan(false)}>
        <UpdateRujukanForm caseId={kasus.id} initial={kasus.rujukan ?? null} onSubmitted={() => setOpenRujukan(false)} />
      </Modal>
    </div>
  );
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <div className="text-gray-500 text-xs">{label}</div>
      <div className="font-medium">{value}</div>
    </div>
  );
}
