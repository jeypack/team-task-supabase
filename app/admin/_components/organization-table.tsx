import {Archive, Building2, CheckCircle2, PauseCircle} from "lucide-react";

export type OrganizationStatus = "active" | "suspended" | "archived";

export type Organization = {
  organization_id: string;
  organization_name: string;
  organization_status: OrganizationStatus;
  created_at: string;
  owner_user_id: string | null;
  owner_display_name: string | null;
  owner_email: string | null;
};

type OrganizationTableProps = {
  organizations: Organization[];
};

const statusConfig = {
  active: {
    label: "Aktiv",
    icon: CheckCircle2,
    className: "text-green-700 bg-green-50",
  },
  suspended: {
    label: "Gesperrt",
    icon: PauseCircle,
    className: "text-amber-700 bg-amber-50",
  },
  archived: {
    label: "Archiviert",
    icon: Archive,
    className: "text-gray-600 bg-gray-100",
  },
};

function StatusBadge({status}: {status: OrganizationStatus}) {
  const config = statusConfig[status];
  const Icon = config.icon;

  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-medium ${config.className}`}
    >
      <Icon size={14} />
      {config.label}
    </span>
  );
}

function formatDate(date: string) {
  return new Date(date).toLocaleDateString("de-DE");
}

export function OrganizationTable({organizations}: OrganizationTableProps) {
  if (organizations.length === 0) {
    return (
      <div className="rounded-lg border border-gray-200 p-6 text-center">
        <Building2 className="mx-auto mb-2 text-gray-400" size={28} />
        <p className="font-medium">Noch keine Organisationen vorhanden.</p>
      </div>
    );
  }

  return (
    <>
      {/* Mobile: Organisationskarten */}
      <div className="grid gap-3 md:hidden">
        {organizations.map((organization) => (
          <article
            key={organization.organization_id}
            className="rounded-lg border border-gray-200 p-4"
          >
            <div className="mb-3 flex items-start justify-between gap-3">
              <h3 className="font-semibold">
                {organization.organization_name}
              </h3>

              <StatusBadge status={organization.organization_status} />
            </div>

            <div className="space-y-1 text-sm text-gray-600">
              <p>Owner: {organization.owner_email ?? "Kein Owner"}</p>
              <p>Erstellt am: {formatDate(organization.created_at)}</p>
            </div>
          </article>
        ))}
      </div>

      {/* Tablet/Desktop: Tabelle */}
      <div className="hidden overflow-x-auto md:block">
        <table className="w-full border-collapse text-left text-sm">
          <thead>
            <tr className="border-b border-gray-300">
              <th className="px-3 py-3">Organisation</th>
              <th className="px-3 py-3">Owner</th>
              <th className="px-3 py-3">Status</th>
              <th className="px-3 py-3">Erstellt am</th>
            </tr>
          </thead>

          <tbody>
            {organizations.map((organization) => (
              <tr
                key={organization.organization_id}
                className="border-b border-gray-200"
              >
                <td className="px-3 py-3 font-medium">
                  {organization.organization_name}
                </td>
                <td className="px-3 py-3">
                  {organization.owner_email ?? "Kein Owner"}
                </td>
                <td className="px-3 py-3">
                  <StatusBadge status={organization.organization_status} />
                </td>
                <td className="px-3 py-3">
                  {formatDate(organization.created_at)}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
