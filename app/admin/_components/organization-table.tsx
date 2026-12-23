import Link from "next/link";
import {
  Archive,
  Building2,
  CheckCircle2,
  PauseCircle,
  Pencil,
  Trash2,
} from "lucide-react";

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
    className: "text-green-400 bg-green-950",
  },
  suspended: {
    label: "Gesperrt",
    icon: PauseCircle,
    className: "text-amber-400 bg-amber-950",
  },
  archived: {
    label: "Archiviert",
    icon: Archive,
    className: "text-neutral-400 bg-neutral-800",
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

function OrganizationActions({organizationId}: {organizationId: string}) {
  return (
    <div className="flex items-center gap-3">
      <Link
        href={`/admin/organizations/${organizationId}`}
        title="Organisation bearbeiten"
        aria-label="Organisation bearbeiten"
        className="text-neutral-400 transition-colors hover:text-neutral-100"
      >
        <Pencil size={17} />
      </Link>

      <Link
        href={`/admin/organizations/delete/${organizationId}`}
        title="Organisation löschen"
        aria-label="Organisation löschen"
        className="text-neutral-400 transition-colors hover:text-red-400"
      >
        <Trash2 size={17} />
      </Link>
    </div>
  );
}

export function OrganizationTable({organizations}: OrganizationTableProps) {
  if (organizations.length === 0) {
    return (
      <div className="rounded-lg border border-neutral-700 bg-neutral-950 p-6 text-center w-full">
        <Building2 className="mx-auto mb-2 text-neutral-500" size={28} />
        <p className="font-medium text-neutral-300">
          Noch keine Organisationen vorhanden.
        </p>
      </div>
    );
  }

  return (
    <>
      {/* Mobile: Organisationskarten */}
      <div className="grid gap-3 md:hidden">
        {organizations.map((organization, index) => (
          <article
            key={organization.organization_id}
            className={`rounded-lg border border-neutral-800 p-4 ${
              index % 2 === 0 ? "bg-neutral-950" : "bg-neutral-900"
            }`}
          >
            <div className="mb-3 flex items-start justify-between gap-3">
              <h3 className="font-semibold text-neutral-100">
                {organization.organization_name}
              </h3>

              <StatusBadge status={organization.organization_status} />
            </div>

            <div className="space-y-1 text-sm text-neutral-400">
              <p>Owner: {organization.owner_email ?? "Kein Owner"}</p>
              <p>Erstellt am: {formatDate(organization.created_at)}</p>
            </div>

            <div className="mt-4 flex justify-end border-t border-neutral-800 pt-3">
              <OrganizationActions
                organizationId={organization.organization_id}
              />
            </div>
          </article>
        ))}
      </div>

      {/* Tablet/Desktop: Tabelle */}
      <div className="hidden overflow-x-auto md:block w-full">
        <table className="w-full border-collapse text-left text-sm text-neutral-200">
          <thead>
            <tr className="border-b border-neutral-700 bg-neutral-950">
              <th className="px-3 py-3">Organisation</th>
              <th className="px-3 py-3">Owner</th>
              <th className="px-3 py-3">Status</th>
              <th className="px-3 py-3">Erstellt am</th>
              <th className="px-3 py-3 text-right">Aktionen</th>
            </tr>
          </thead>

          <tbody>
            {organizations.map((organization, index) => (
              <tr
                key={organization.organization_id}
                className={`border-b border-neutral-800 text-neutral-400 hover:border-neutral-600 ${
                  index % 2 === 0 ? "bg-neutral-950" : "bg-neutral-900"
                }`}
              >
                <td className="px-3 py-3 font-medium text-neutral-200">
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
                <td className="px-3 py-3">
                  <div className="flex justify-end">
                    <OrganizationActions
                      organizationId={organization.organization_id}
                    />
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
