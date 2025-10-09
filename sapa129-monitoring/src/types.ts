export type JenisKasus =
  | 'KDRT'
  | 'Kekerasan Seksual'
  | 'Penelantaran'
  | 'Bullying'
  | 'Lainnya';

export type StatusKasus =
  | 'Baru'
  | 'Proses'
  | 'Rujukan'
  | 'Selesai'
  | 'Ditutup';

export type KategoriPenerima = 'Anak' | 'Perempuan';
export type Pendamping = 'Juwita' | 'Claudia' | 'Linda';
export type RiskLevel = 'Rendah' | 'Sedang' | 'Tinggi';

export interface IdentitasOrang {
  nama: string;
  umur?: number; // required if kategori penerima Anak
  jk?: 'L' | 'P';
  alamat?: string;
}

export interface Pelapor {
  nama: string;
  kontak?: string;
  hubungan?: string;
  alamat?: string;
  pelapor_adalah_korban?: boolean;
}

export type RujukanStatus = 'Belum' | 'Proses' | 'Selesai';

export interface RujukanMedis {
  status: RujukanStatus;
  faskes?: string;
  kontak?: string;
  jadwal?: string; // ISO datetime or free text
}

export interface RujukanPsikolog {
  status: RujukanStatus;
  instansi?: string;
  kontak?: string;
  jadwal?: string;
}

export interface RujukanHukum {
  status: RujukanStatus;
  lembaga?: string;
  kontak?: string;
  nomor_lp_sp2hp?: string;
  jadwal?: string;
}

export interface Rujukan {
  medis: RujukanMedis;
  psikolog: RujukanPsikolog;
  hukum: RujukanHukum;
}

export type ProgresTipe =
  | 'Rujukan'
  | 'Konseling'
  | 'Hukum'
  | 'Mediasi'
  | 'Home-Visit'
  | 'Lainnya';

export interface ProgresItem {
  tanggal: string; // ISO
  tipe: ProgresTipe;
  keterangan: string;
  agenda?: string;
  status_after?: StatusKasus;
}

export interface Kasus {
  ID_Kasus: string;
  tanggal_register: string; // ISO
  jenis_kasus: JenisKasus;
  status_kasus: StatusKasus;
  kategori_penerima: KategoriPenerima;
  pendamping: Pendamping;
  risk_level: RiskLevel;
  korban: IdentitasOrang;
  pelapor: Pelapor;
  rujukan: Rujukan;
  progres: ProgresItem[];
}
