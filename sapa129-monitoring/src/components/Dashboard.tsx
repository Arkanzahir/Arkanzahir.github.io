import { useMemo } from 'react'
import { useKasusStore } from '../store'

export default function Dashboard() {
  const kasus = useKasusStore((s) => s.kasusList)

  const totalAktif = useMemo(() => kasus.filter(k => k.status_kasus === 'Baru' || k.status_kasus === 'Proses' || k.status_kasus === 'Rujukan').length, [kasus])
  const anak = useMemo(() => kasus.filter(k => k.kategori_penerima === 'Anak').length, [kasus])
  const perempuan = useMemo(() => kasus.filter(k => k.kategori_penerima === 'Perempuan').length, [kasus])
  const risikoTinggi = useMemo(() => kasus.filter(k => k.risk_level === 'Tinggi').length, [kasus])

  const perPendamping = useMemo(() => {
    const map = new Map<string, number>()
    kasus.forEach(k => map.set(k.pendamping, (map.get(k.pendamping) || 0) + 1))
    return Array.from(map.entries())
  }, [kasus])

  const distribusiJenis = useMemo(() => {
    const map = new Map<string, number>()
    kasus.forEach(k => map.set(k.jenis_kasus, (map.get(k.jenis_kasus) || 0) + 1))
    return Array.from(map.entries())
  }, [kasus])

  const distribusiRisk = useMemo(() => {
    const map = new Map<string, number>()
    kasus.forEach(k => map.set(k.risk_level, (map.get(k.risk_level) || 0) + 1))
    return Array.from(map.entries())
  }, [kasus])

  const Card = ({ title, value }: { title: string, value: number }) => (
    <div className="card"><div className="card-body"><div className="text-sm text-gray-500">{title}</div><div className="text-2xl font-semibold">{value}</div></div></div>
  )

  const SimpleList = ({ title, items }: { title: string, items: [string, number][] }) => (
    <div className="card">
      <div className="card-header">{title}</div>
      <div className="card-body">
        <ul className="space-y-1 text-sm">
          {items.map(([k, v]) => <li key={k} className="flex justify-between"><span>{k}</span><span className="font-medium">{v}</span></li>)}
        </ul>
      </div>
    </div>
  )

  return (
    <div className="space-y-4">
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <Card title="Total Kasus Aktif" value={totalAktif} />
        <Card title="Kasus Anak" value={anak} />
        <Card title="Kasus Perempuan" value={perempuan} />
        <Card title="Risiko Tinggi" value={risikoTinggi} />
      </div>
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <SimpleList title="Kasus per Pendamping" items={perPendamping} />
        <SimpleList title="Distribusi Jenis" items={distribusiJenis} />
        <SimpleList title="Risk Level" items={distribusiRisk} />
      </div>
    </div>
  )
}
