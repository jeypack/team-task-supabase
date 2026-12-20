"use client";

import {useEffect, useState} from "react";
import {
  Combobox,
  ComboboxButton,
  ComboboxInput,
  ComboboxOption,
  ComboboxOptions,
} from "@headlessui/react";
import {
  Check,
  ChevronsUpDown,
  LoaderCircle,
  Search,
  UserRound,
} from "lucide-react";
import {searchUsersAction} from "../_lib/actions";
import type {OwnerOption} from "../_lib/actions";
import {inputClasses} from "@/app/_lib/tailwind";

export function OwnerCombobox() {
  const [selected, setSelected] = useState<OwnerOption | null>(null);
  const [query, setQuery] = useState("");
  const [users, setUsers] = useState<OwnerOption[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    let active = true;

    if (selected || query.trim().length < 2) {
      setUsers([]);
      setError("");
      setIsLoading(false);
      return;
    }

    const timeoutId = setTimeout(async () => {
      setIsLoading(true);
      setError("");

      try {
        const result = await searchUsersAction(query);

        if (!active) return;

        setUsers(result.users);
        setError(result.error ?? "");
      } catch {
        if (!active) return;

        setUsers([]);
        setError("Die Benutzersuche ist fehlgeschlagen.");
      } finally {
        if (active) {
          setIsLoading(false);
        }
      }
    }, 300);

    return () => {
      active = false;
      clearTimeout(timeoutId);
    };
  }, [query, selected]);

  function handleSelection(user: OwnerOption | null) {
    setSelected(user);
    setQuery(user?.user_email ?? "");
    setUsers([]);
    setError("");
  }

  return (
    <div className="flex flex-col gap-1.5">
      <label className="text-sm font-medium text-neutral-200">
        Owner (E-Mail-Adresse)
      </label>

      <Combobox value={selected} onChange={handleSelection}>
        <div className="relative">
          <div className="flex items-center rounded-md border border-neutral-600 bg-neutral-950 transition-colors focus-within:border-neutral-400 focus-within:ring-1 focus-within:ring-neutral-500">
            <Search size={17} className="ml-3 shrink-0 text-neutral-400" />

            <ComboboxInput
              className={inputClasses}
              placeholder="Benutzer suchen ..."
              autoComplete="off"
              displayValue={(user: OwnerOption | null) =>
                user?.user_email ?? query
              }
              onChange={(event) => {
                setQuery(event.target.value);
                setSelected(null);
              }}
            />

            {isLoading ? (
              <LoaderCircle
                size={17}
                className="mr-3 shrink-0 animate-spin text-neutral-400"
              />
            ) : (
              <ComboboxButton className="px-3 py-2.5 text-neutral-400 transition-colors hover:text-neutral-100">
                <ChevronsUpDown size={17} />
              </ComboboxButton>
            )}
          </div>

          {query.trim().length >= 2 && (
            <ComboboxOptions
              anchor="bottom"
              className="z-20 mt-1 max-h-60 w-(--input-width) overflow-auto rounded-md border border-neutral-600 bg-neutral-900 py-1 text-neutral-100 shadow-xl empty:invisible"
            >
              {users.length > 0 ? (
                users.map((user) => (
                  <ComboboxOption
                    key={user.user_id}
                    value={user}
                    className="flex cursor-pointer items-center justify-between gap-3 px-3 py-2.5 text-sm text-neutral-300 transition-colors data-focus:bg-neutral-800 data-focus:text-white"
                  >
                    {({selected: isSelected}) => (
                      <>
                        <span className="flex min-w-0 items-center gap-2">
                          <UserRound
                            size={16}
                            className="shrink-0 text-neutral-400"
                          />
                          <span className="truncate">{user.user_email}</span>
                        </span>

                        {isSelected && (
                          <Check
                            size={16}
                            className="shrink-0 text-green-400"
                          />
                        )}
                      </>
                    )}
                  </ComboboxOption>
                ))
              ) : (
                <div className="px-3 py-2.5 text-sm text-neutral-400">
                  {isLoading
                    ? "Benutzer werden gesucht ..."
                    : "Keine passenden Benutzer gefunden."}
                </div>
              )}
            </ComboboxOptions>
          )}
        </div>

        <input
          type="hidden"
          name="ownerUserId"
          value={selected?.user_id ?? ""}
        />
      </Combobox>

      {error && (
        <p role="alert" className="text-xs text-red-400">
          {error}
        </p>
      )}

      {selected && (
        <p className="text-xs text-green-400">
          <Check size={13} className="mr-1 inline" />
          Owner ausgewählt
        </p>
      )}

      {!selected && query.length > 0 && query.trim().length < 2 && (
        <p className="text-xs text-neutral-400">
          Bitte mindestens zwei Zeichen eingeben.
        </p>
      )}
    </div>
  );
}
