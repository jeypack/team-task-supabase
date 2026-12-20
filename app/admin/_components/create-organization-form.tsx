"use client";

import {useActionState} from "react";
import {Building2, Plus} from "lucide-react";
import {createOrganizationAction} from "../_lib/actions";
import type {CreateOrganizationState} from "../_lib/actions";
import {buttonClasses} from "@/app/_lib/tailwind";
import {OwnerCombobox} from "./owner-combobox";
import {inputClasses} from "@/app/_lib/tailwind";

const initialState: CreateOrganizationState = {};

export function CreateOrganizationForm() {
  const [state, formAction, isPending] = useActionState(
    createOrganizationAction,
    initialState,
  );

  return (
    <form
      action={formAction}
      className="flex flex-col gap-4 rounded-lg border border-neutral-400 p-4 sm:p-5"
    >
      <div>
        <h2 className="flex items-center gap-2 text-lg font-semibold">
          <Building2 size={20} />
          Organisation anlegen
        </h2>

        <p className="mt-1 text-sm text-neutral-500">
          Lege eine neue Kundenorganisation mit einem bestehenden Benutzer als
          Owner an.
        </p>
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <label className="flex flex-col gap-1.5 text-sm">
          <span className="font-medium">Organisationsname</span>

          <input
            type="text"
            name="name"
            placeholder="z. B. Muster GmbH"
            required
            minLength={2}
            maxLength={100}
            className={inputClasses + " rounded-md border border-neutral-600 outline-none focus:border-neutral-500 focus:ring-1 focus:ring-neutral-400"}
          />
        </label>

        <OwnerCombobox />
      </div>

      {state.error && (
        <p role="alert" className="text-sm text-red-600">
          {state.error}
        </p>
      )}

      {state.success && (
        <p role="status" className="text-sm text-green-700">
          {state.success}
        </p>
      )}

      <div>
        <button
          type="submit"
          disabled={isPending}
          className={`${buttonClasses} inline-flex items-center justify-center gap-2`}
        >
          <Plus size={16} />
          {isPending ? "Wird angelegt ..." : "Organisation anlegen"}
        </button>
      </div>
    </form>
  );
}
