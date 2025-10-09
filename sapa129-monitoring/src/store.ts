import { create } from 'zustand'
import { persist } from 'zustand/middleware'
import { formatISO } from 'date-fns'
import type { Kasus, ProgresItem, StatusKasus, Rujukan, JenisKasus, KategoriPenerima, Pendamping, RiskLevel } from './types'

function generateId(prefix: string = 'KS'): string {
  const random = Math.random().toString(36).slice(2, 8).toUpperCase()
  return `${prefix}-${random}`
}

function defaultRujukan(): Rujukan {
  return {
    medis: { status: 'Belum' },
    psikolog: { status: 'Belum' },
    hukum: { status: 'Belum' },
  }
}

function validateKasus(kasus: Kasus): Kasus {
  // Validation rules per spec
  if (kasus.kategori_penerima === 'Anak') {
    if (kasus.korban.umur == null || kasus.korban.umur >= 18) {
      throw new Error('Untuk kategori Anak, umur korban wajib < 18')
    }
  }
  if (kasus.pelapor.pelapor_adalah_korban && !kasus.korban.nama) {
    kasus.korban.nama = kasus.pelapor.nama
  }
  return kasus
}

export interface KasusState {
  kasusList: Kasus[]
  upsertCase: (k: Partial<Kasus> & Pick<Kasus, 'ID_Kasus'>) => void
  addProgress: (id: string, item: ProgresItem) => void
  setStatus: (id: string, status: StatusKasus) => void
  setRujukan: (id: string, jenis: 'medis' | 'psikolog' | 'hukum', payload: Partial<Rujukan['medis']>) => void
}

const seedCases: Kasus[] = [
  {
    ID_Kasus: generateId(),
    tanggal_register: formatISO(new Date()),
    jenis_kasus: 'KDRT' as JenisKasus,
    status_kasus: 'Baru',
    kategori_penerima: 'Perempuan' as KategoriPenerima,
    pendamping: 'Juwita' as Pendamping,
    risk_level: 'Sedang' as RiskLevel,
    korban: { nama: 'Siti Aminah', jk: 'P', alamat: 'Jl. Merpati 12' },
    pelapor: { nama: 'Siti Aminah', pelapor_adalah_korban: true },
    rujukan: defaultRujukan(),
    progres: [
      { tanggal: formatISO(new Date()), tipe: 'Konseling', keterangan: 'Asesmen awal' },
    ],
  },
  {
    ID_Kasus: generateId(),
    tanggal_register: formatISO(new Date()),
    jenis_kasus: 'Kekerasan Seksual' as JenisKasus,
    status_kasus: 'Proses',
    kategori_penerima: 'Anak' as KategoriPenerima,
    pendamping: 'Claudia' as Pendamping,
    risk_level: 'Tinggi' as RiskLevel,
    korban: { nama: 'A.N.', umur: 12, jk: 'P', alamat: 'Kel. Sukamaju' },
    pelapor: { nama: 'Ibu AN', hubungan: 'Orang Tua', kontak: '0812-xxxx-xxxx' },
    rujukan: { ...defaultRujukan(), medis: { status: 'Proses', faskes: 'RSUD', jadwal: formatISO(new Date()) } },
    progres: [
      { tanggal: formatISO(new Date()), tipe: 'Rujukan', keterangan: 'Rujuk medis RSUD' },
    ],
  },
  {
    ID_Kasus: generateId(),
    tanggal_register: formatISO(new Date()),
    jenis_kasus: 'Penelantaran' as JenisKasus,
    status_kasus: 'Baru',
    kategori_penerima: 'Perempuan' as KategoriPenerima,
    pendamping: 'Linda' as Pendamping,
    risk_level: 'Rendah' as RiskLevel,
    korban: { nama: 'Rahmawati', jk: 'P' },
    pelapor: { nama: 'Ketua RT', hubungan: 'Tetangga', kontak: '0821-xxxx-xxxx' },
    rujukan: defaultRujukan(),
    progres: [],
  },
]

export const useKasusStore = create<KasusState>()(
  persist(
    (set, get) => ({
      kasusList: seedCases,
      upsertCase: (k) =>
        set((state) => {
          const existingIndex = state.kasusList.findIndex((x) => x.ID_Kasus === k.ID_Kasus)
          if (existingIndex >= 0) {
            const merged = validateKasus({ ...state.kasusList[existingIndex], ...k } as Kasus)
            const next = [...state.kasusList]
            next[existingIndex] = merged
            alert('Kasus diperbarui')
            return { kasusList: next }
          }
          const now = formatISO(new Date())
          const newKasus: Kasus = validateKasus({
            ID_Kasus: k.ID_Kasus || generateId(),
            tanggal_register: now,
            jenis_kasus: (k as Kasus).jenis_kasus || 'Lainnya',
            status_kasus: (k as Kasus).status_kasus || 'Baru',
            kategori_penerima: (k as Kasus).kategori_penerima || 'Perempuan',
            pendamping: (k as Kasus).pendamping || 'Juwita',
            risk_level: (k as Kasus).risk_level || 'Rendah',
            korban: (k as Kasus).korban || { nama: '' },
            pelapor: (k as Kasus).pelapor || { nama: '' },
            rujukan: (k as Kasus).rujukan || defaultRujukan(),
            progres: (k as Kasus).progres || [],
          })
          alert('Kasus ditambahkan')
          return { kasusList: [newKasus, ...state.kasusList] }
        }),
      addProgress: (id, item) =>
        set((state) => {
          const next = state.kasusList.map((k) => {
            if (k.ID_Kasus !== id) return k
            const withStatus = item.status_after ? { ...k, status_kasus: item.status_after } : k
            const updated: Kasus = { ...withStatus, progres: [{ ...item }, ...withStatus.progres] }
            alert('Progres ditambahkan')
            return updated
          })
          return { kasusList: next }
        }),
      setStatus: (id, status) =>
        set((state) => {
          const next = state.kasusList.map((k) => (k.ID_Kasus === id ? { ...k, status_kasus: status } : k))
          alert('Status diperbarui')
          return { kasusList: next }
        }),
      setRujukan: (id, jenis, payload) =>
        set((state) => {
          const next = state.kasusList.map((k) => {
            if (k.ID_Kasus !== id) return k
            const r = { ...k.rujukan }
            ;(r as any)[jenis] = { ...(r as any)[jenis], ...payload }
            alert('Rujukan diperbarui')
            return { ...k, rujukan: r }
          })
          return { kasusList: next }
        }),
    }),
    { name: 'sapa129-kasus' }
  )
)
