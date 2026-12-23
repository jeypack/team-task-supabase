"use client";

import {useActionState} from "react";
import Link from "next/link";
import {Save} from "lucide-react";
import {
  updateOrganizationAction,
  type UpdateOrganizationState,
} from "../_lib/actions";
import {buttonClasses, inputClasses} from "@/app/_lib/tailwind";
import {ListboxSelect} from "@/app/_components/listbox-select";
import type {ListboxOption} from "@/app/_components/listbox-select";
import type {
  Organization,
  OrganizationStatus,
} from "@/app/admin/_components/organization-table";

type EditOrganizationFormProps = {
  organization: Organization;
};

const initialState: UpdateOrganizationState = {};

const statusOptions: ListboxOption<OrganizationStatus>[] = [
  {value: "active", label: "Aktiv"},
  {value: "suspended", label: "Gesperrt"},
  {value: "archived", label: "Archiviert"},
];

export function EditOrganizationForm({
  organization,
}: EditOrganizationFormProps) {
  const [state, formAction, isPending] = useActionState(
    updateOrganizationAction,
    initialState,
  );

  return (
    <form
      action={formAction}
      className="flex flex-col gap-5 rounded-lg border border-neutral-700 bg-neutral-950 p-4 sm:p-5"
    >
      <input
        type="hidden"
        name="organizationId"
        value={organization.organization_id}
      />

      <div>
        <h2 className="text-lg font-semibold text-neutral-100">
          Organisation bearbeiten
        </h2>
        <p className="mt-1 text-sm text-neutral-400">
          Ändere den Namen oder den Status der Kundenorganisation.
        </p>
      </div>

      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium text-neutral-200">Organisationsname</span>
        <input
          type="text"
          name="name"
          defaultValue={organization.organization_name}
          required
          minLength={2}
          maxLength={100}
          className={`${inputClasses} rounded-md border border-neutral-700 focus:border-neutral-500 focus:ring-1 focus:ring-neutral-400`}
        />
      </label>

      <div className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium text-neutral-200">Status</span>
        <ListboxSelect
          key={`${organization.organization_id}-${organization.organization_status}`}
          name="status"
          defaultValue={organization.organization_status}
          options={statusOptions}
          ariaLabel="Organisationsstatus auswählen"
        />
      </div>

      <div className="grid gap-2 border-t border-neutral-800 pt-4 text-sm text-neutral-400 sm:grid-cols-2">
        <p>
          Owner:{" "}
          <span className="text-neutral-200">
            {organization.owner_email ?? "Kein Owner"}
          </span>
        </p>
        <p>
          Erstellt am:{" "}
          <span className="text-neutral-200">
            {new Date(organization.created_at).toLocaleDateString("de-DE")}
          </span>
        </p>
      </div>

      {state.error && (
        <p role="alert" className="text-sm text-red-400">
          {state.error}
        </p>
      )}

      {state.success && (
        <p role="status" className="text-sm text-green-400">
          {state.success}
        </p>
      )}

      <div className="flex flex-col-reverse gap-3 sm:flex-row sm:items-center">
        <Link
          href="/admin/organizations"
          className="rounded-md border border-neutral-700 px-3 py-2 text-center text-sm text-neutral-300 transition-colors hover:bg-neutral-800"
        >
          Abbrechen
        </Link>

        <button
          type="submit"
          disabled={isPending}
          className={`${buttonClasses} inline-flex items-center justify-center gap-2`}
        >
          <Save size={16} />
          {isPending ? "Wird gespeichert ..." : "Änderungen speichern"}
        </button>
      </div>
    </form>
  );
}
