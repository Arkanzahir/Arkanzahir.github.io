import { useState } from 'react';
import { useCasesStore } from '../../store/cases';
import type { StatusKasus } from '../../types';

export default function UpdateStatusForm({ caseId, initial, onSubmitted }: { caseId: string; initial: StatusKasus; onSubmitted: () => void }) {
  const updateStatus = useCasesStore((s) => s.updateStatus);
  const [status, setStatus] = useState<StatusKasus>(initial);

  function submit(e: React.FormEvent) {
    e.preventDefault();
    updateStatus(caseId, status);
    onSubmitted();
  }

  return (
    <form className="space-y-4" onSubmit={submit}>
      <div>
        <label className="block text-sm font-medium mb-1">Status Kasus</label>
        <select value={status} onChange={(e) => setStatus(e.target.value as StatusKasus)} className="w-full border rounded-md px-3 py-2">
          <option value="Baru">Baru</option>
          <option value="Proses">Proses</option>
          <option value="Selesai">Selesai</option>
        </select>
      </div>
      <div className="flex justify-end">
        <button type="submit" className="bg-blue-600 text-white px-4 py-2 rounded-md">Simpan</button>
      </div>
    </form>
  );
}
