import React, { useState, useCallback } from 'react';
import { useStore } from '../store/useStore';
import { useTranslation } from '../i18n/useTranslation';
import { 
  ClipboardList, Filter, Plus, Download, FileText, X, Printer, 
  ShieldAlert 
} from 'lucide-react';
import clsx from 'clsx';

export function Reports() {
  const { reports, toggleReportModal } = useStore();
  const { t } = useTranslation();
  const [filterType, setFilterType] = useState('All');
  const [filterRegion, setFilterRegion] = useState('All India');
  const [isBriefModalOpen, setIsBriefModalOpen] = useState(false);
  const [briefGeneratedTime, setBriefGeneratedTime] = useState('');

  const filteredReports = reports.filter(r => {
    const matchType = filterType === 'All' || r.type === filterType || r.severity === filterType;
    const matchRegion = filterRegion === 'All India' || r.region === filterRegion;
    return matchType && matchRegion;
  });

  const filterPills = ['All', 'Landslide', 'Road Blockage', 'Slope Crack', 'Rockfall', 'Flood', 'Critical'];

  // CSV Export
  const handleExportCSV = useCallback(() => {
    const headers = ['Report ID', 'Location', 'Region', 'State', 'Hazard Type', 'Severity', 'Reporter', 'Time', 'NDRF Status', 'GPS Coordinates'];
    const rows = filteredReports.map(r => [
      `"${r.id}"`,
      `"${r.location}"`,
      `"${r.region || 'All India'}"`,
      `"${r.state || ''}"`,
      `"${r.type}"`,
      `"${r.severity}"`,
      `"${r.reportedBy}"`,
      `"${r.time}"`,
      `"${r.status}"`,
      `"${r.coordinates || ''}"`
    ]);

    const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(e => e.join(','))].join('\n');
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    const dateStamp = new Date().toISOString().slice(0, 10);
    link.setAttribute('download', `BHARAT_LENS_Incident_Reports_${dateStamp}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  }, [filteredReports]);

  const criticalCount = filteredReports.filter(r => r.severity === 'Critical').length;
  const verifiedCount = filteredReports.filter(r => r.status === 'Verified').length;
  const pendingCount = filteredReports.filter(r => r.status === 'Pending').length;

  return (
    <div className="flex flex-col gap-5 pb-8 select-none">
      
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="bg-blue-50 text-ner-blue px-2.5 py-0.5 rounded-full text-xs font-bold uppercase tracking-wider">
              {t('rep.badge', 'Crowdsourced & Tactical Verification')}
            </span>
          </div>
          <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2">
            <ClipboardList className="text-ner-blue w-6 h-6" />
            {t('rep.title', 'Pan-India Field Incident Reports')}
          </h1>
          <p className="text-slate-500 text-sm mt-0.5">
            {t('rep.desc', 'Geotagged slope movement, road cuts, and debris avalanches submitted by field officers & citizens.')}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {/* Export CSV button */}
          <button
            onClick={handleExportCSV}
            className="bg-white hover:bg-slate-50 text-slate-700 border border-slate-300 px-3.5 py-2 rounded-xl text-xs font-semibold shadow-xs transition-all flex items-center gap-1.5 cursor-pointer"
            title="Download CSV table of filtered incident records"
          >
            <Download className="w-3.5 h-3.5 text-slate-500" />
            <span>{t('rep.export_csv', 'Export Reports (CSV)')}</span>
          </button>

          {/* Generate NDMA Situation Brief button */}
          <button
            onClick={() => {
              setBriefGeneratedTime(new Date().toLocaleString([], { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' }));
              setIsBriefModalOpen(true);
            }}
            className="bg-emerald-600 hover:bg-emerald-700 text-white px-3.5 py-2 rounded-xl text-xs font-semibold shadow-sm transition-all flex items-center gap-1.5 cursor-pointer"
            title="Generate executive NDMA situation summary"
          >
            <FileText className="w-3.5 h-3.5 text-emerald-100" />
            <span>{t('rep.situation_brief', 'Generate NDMA Brief')}</span>
          </button>

          {/* File New Report */}
          <button
            onClick={() => toggleReportModal(true)}
            className="bg-ner-blue hover:bg-blue-700 text-white px-4 py-2 rounded-xl text-xs font-semibold shadow-sm transition-all flex items-center gap-1.5 cursor-pointer"
          >
            <Plus className="w-4 h-4" />
            <span>{t('rep.file_new', 'File New Field Report')}</span>
          </button>
        </div>
      </div>

      {/* Reports Table Card */}
      <div className="bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden">
        
        {/* Filters bar */}
        <div className="p-3.5 border-b border-slate-200 flex flex-wrap gap-2 items-center justify-between bg-slate-50">
          
          <div className="flex flex-wrap items-center gap-1.5">
            <Filter className="w-4 h-4 text-slate-400 mr-1" />
            {filterPills.map(f => (
              <button
                key={f}
                onClick={() => setFilterType(f)}
                className={clsx(
                  "px-3 py-1 rounded-lg text-xs font-semibold transition-all border cursor-pointer",
                  filterType === f 
                    ? "bg-ner-navy text-white border-ner-navy shadow-sm" 
                    : "bg-white text-slate-600 border-slate-200 hover:bg-slate-100"
                )}
              >
                {f === 'All' ? t('risk.all', 'All') :
                 f === 'Critical' ? t('risk.critical', 'Critical') :
                 f === 'Landslide' ? t('rep.filter.landslide', 'Landslide') :
                 f === 'Road Blockage' ? t('rep.filter.road_blockage', 'Road Blockage') :
                 f === 'Slope Crack' ? t('rep.filter.slope_crack', 'Slope Crack') :
                 f === 'Rockfall' ? t('rep.filter.rockfall', 'Rockfall') :
                 f === 'Flood' ? t('rep.filter.flood', 'Flood') : f}
              </button>
            ))}
          </div>

          <div className="flex items-center gap-2">
            <span className="text-xs text-slate-400 font-medium">{t('rep.region_label', 'Region')}:</span>
            <select
              value={filterRegion}
              onChange={(e) => setFilterRegion(e.target.value)}
              className="text-xs font-semibold text-slate-700 bg-white border border-slate-200 rounded-lg px-2.5 py-1 outline-none shadow-sm cursor-pointer"
            >
              <option value="All India">🇮🇳 {t('region.all_india', 'All India')}</option>
              <option value="Western Himalayas">🏔️ {t('region.himalayas', 'Western Himalayas')}</option>
              <option value="Western Ghats">🌊 {t('region.ghats', 'Western Ghats')}</option>
              <option value="North-East">🌲 {t('region.northeast', 'North-East')}</option>
            </select>
          </div>

        </div>

        {/* Table */}
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse min-w-[850px]">
            <thead>
              <tr className="bg-white border-b border-slate-200 text-[11px] uppercase tracking-wider text-slate-400 font-bold">
                <th className="p-4 font-bold">{t('rep.col_id', 'Report ID')}</th>
                <th className="p-4 font-bold">{t('rep.col_loc', 'Location & Sector')}</th>
                <th className="p-4 font-bold">{t('rep.col_region', 'Region & State')}</th>
                <th className="p-4 font-bold">{t('rep.col_type', 'Hazard Type')}</th>
                <th className="p-4 font-bold">{t('rep.col_severity', 'Severity')}</th>
                <th className="p-4 font-bold">{t('rep.col_reporter', 'Reporter')}</th>
                <th className="p-4 font-bold">{t('rep.col_time', 'Time')}</th>
                <th className="p-4 font-bold">{t('rep.col_status', 'NDRF Status')}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 text-xs text-slate-800">
              {filteredReports.map(report => (
                <tr key={report.id} className="hover:bg-slate-50 transition-colors">
                  <td className="p-4 font-mono font-bold text-ner-blue">{report.id}</td>
                  <td className="p-4">
                    <div className="font-semibold text-slate-900">{report.location}</div>
                    {report.coordinates && (
                      <div className="text-[10px] text-slate-400 font-mono mt-0.5">GPS: {report.coordinates}</div>
                    )}
                  </td>
                  <td className="p-4">
                    <span className="font-medium text-slate-700">{report.region || 'India'}</span>
                    <span className="block text-[10px] text-slate-400">{report.state || ''}</span>
                  </td>
                  <td className="p-4 font-semibold">{report.type}</td>
                  <td className="p-4">
                    <span className={clsx(
                      "px-2.5 py-0.5 rounded-full text-[10px] font-bold uppercase",
                      report.severity === 'Critical' ? "bg-red-100 text-red-700" :
                      report.severity === 'High' ? "bg-orange-100 text-orange-700" :
                      report.severity === 'Medium' ? "bg-yellow-100 text-yellow-700" :
                      "bg-emerald-100 text-emerald-700"
                    )}>
                      {report.severity}
                    </span>
                  </td>
                  <td className="p-4 text-slate-600">{report.reportedBy}</td>
                  <td className="p-4 text-slate-400">{report.time}</td>
                  <td className="p-4">
                    <span className={clsx(
                      "inline-flex items-center gap-1.5 text-xs font-semibold px-2.5 py-0.5 rounded-full",
                      report.status === 'Verified' ? "text-emerald-700 bg-emerald-50 border border-emerald-200" :
                      report.status === 'Pending' ? "text-amber-700 bg-amber-50 border border-amber-200" : "text-blue-700 bg-blue-50 border border-blue-200"
                    )}>
                      <span className={clsx(
                        "w-1.5 h-1.5 rounded-full",
                        report.status === 'Verified' ? "bg-emerald-500" :
                        report.status === 'Pending' ? "bg-amber-500" : "bg-blue-500"
                      )}></span>
                      {report.status === 'Verified' ? t('status.verified', 'Verified') : t('status.pending', 'Pending Review')}
                    </span>
                  </td>
                </tr>
              ))}
              {filteredReports.length === 0 && (
                <tr>
                  <td colSpan={8} className="p-12 text-center text-slate-400">
                    {t('rep.no_reports', 'No field reports match the chosen filter.')}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>

      </div>

      {/* NDMA Situation Brief Modal */}
      {isBriefModalOpen && (
        <div className="fixed inset-0 bg-slate-950/70 backdrop-blur-sm z-[600] flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl shadow-2xl w-full max-w-2xl overflow-hidden flex flex-col max-h-[90vh]">
            
            {/* Modal Header */}
            <div className="flex justify-between items-center p-5 border-b border-slate-200 bg-slate-50">
              <div className="flex items-center gap-2.5">
                <div className="w-8 h-8 rounded-xl bg-ner-navy text-white flex items-center justify-center font-bold text-sm">
                  🇮🇳
                </div>
                <div>
                  <h3 className="text-base font-bold text-slate-900">
                    {t('rep.ndma_title', 'National Disaster Management Authority (NDMA)')}
                  </h3>
                  <p className="text-xs text-slate-500">
                    {t('rep.ndma_brief_sub', 'Situation Assessment Brief • GSI Integrated Command')}
                  </p>
                </div>
              </div>

              <div className="flex items-center gap-2">
                <button
                  onClick={() => window.print()}
                  className="px-3 py-1.5 bg-blue-600 text-white rounded-xl text-xs font-semibold flex items-center gap-1.5 hover:bg-blue-700 transition-colors cursor-pointer"
                >
                  <Printer className="w-3.5 h-3.5" />
                  <span>{t('btn.print', 'Print / Save PDF')}</span>
                </button>
                <button
                  onClick={() => setIsBriefModalOpen(false)}
                  className="p-1.5 text-slate-400 hover:text-slate-600 rounded-full hover:bg-slate-200 transition-colors"
                >
                  <X className="w-5 h-5" />
                </button>
              </div>
            </div>

            {/* Modal Body */}
            <div className="p-6 overflow-y-auto space-y-4 text-xs text-slate-800">
              
              <div className="bg-red-50 border border-red-200 rounded-2xl p-4 text-red-950">
                <div className="flex items-center gap-2 font-bold text-sm text-red-700 mb-1">
                  <ShieldAlert className="w-4 h-4" />
                  <span>{t('rep.sitrep_banner', 'OPERATIONAL SITUATION REPORT: LEVEL-3 HAZARD ADVISORY')}</span>
                </div>
                <p className="text-xs text-red-800">
                  {t('rep.generated_at', 'Generated at')} {briefGeneratedTime || '14 Oct 2026, 12:00'} {t('rep.across_region', 'across')} {filterRegion}. {t('rep.alert_notice', 'Field teams and SDRF battalions are alerted along primary national highway corridors.')}
                </p>
              </div>

              {/* Statistics Overview */}
              <div className="grid grid-cols-3 gap-3">
                <div className="bg-slate-50 p-3 rounded-xl border border-slate-200">
                  <div className="text-[10px] uppercase font-bold text-slate-400">{t('rep.total_reports', 'Total Filtered Reports')}</div>
                  <div className="text-xl font-black text-slate-900">{filteredReports.length}</div>
                </div>
                <div className="bg-red-50 p-3 rounded-xl border border-red-200">
                  <div className="text-[10px] uppercase font-bold text-red-500">{t('rep.critical_incidents', 'Critical Incidents')}</div>
                  <div className="text-xl font-black text-red-700">{criticalCount}</div>
                </div>
                <div className="bg-emerald-50 p-3 rounded-xl border border-emerald-200">
                  <div className="text-[10px] uppercase font-bold text-emerald-600">{t('rep.ndrf_verified', 'NDRF Verified')}</div>
                  <div className="text-xl font-black text-emerald-700">{verifiedCount} <span className="text-xs font-normal text-slate-500">({pendingCount} pending)</span></div>
                </div>
              </div>

              {/* High Priority Critical Items */}
              <div>
                <h4 className="font-bold text-slate-900 mb-2 text-xs uppercase tracking-wider text-slate-500">
                  {t('rep.active_interventions', 'Active Critical Field Interventions:')}
                </h4>
                <div className="space-y-2">
                  {filteredReports.filter(r => r.severity === 'Critical').slice(0, 4).map(r => (
                    <div key={r.id} className="p-3 bg-slate-50 rounded-xl border border-slate-200 flex justify-between items-center">
                      <div>
                        <div className="font-bold text-slate-900">{r.location} ({r.state})</div>
                        <div className="text-[11px] text-slate-500 font-mono">ID: {r.id} &bull; Type: {r.type} &bull; Time: {r.time}</div>
                      </div>
                      <span className="bg-red-100 text-red-700 px-2 py-0.5 rounded-full text-[10px] font-black uppercase">
                        {t('risk.critical', 'CRITICAL')}
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              {/* Signature / Authority Notice */}
              <div className="pt-4 border-t border-slate-200 flex justify-between items-center text-[11px] text-slate-400">
                <span>{t('rep.verified_gsi', 'Verified by GSI Geospatial Risk Control Center • New Delhi')}</span>
                <span className="font-mono text-slate-500">DOC-REF: NDMA-BL-2026</span>
              </div>

            </div>

          </div>
        </div>
      )}

    </div>
  );
}
