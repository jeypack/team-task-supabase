"use client";

import {
  Listbox,
  ListboxButton,
  ListboxOption,
  ListboxOptions,
} from "@headlessui/react";
import {Check, ChevronDown} from "lucide-react";

export type ListboxOption<T extends string> = {
  value: T;
  label: string;
};

type ListboxSelectProps<T extends string> = {
  name: string;
  defaultValue: T;
  options: ListboxOption<T>[];
  ariaLabel?: string;
};

export function ListboxSelect<T extends string>({
  name,
  defaultValue,
  options,
  ariaLabel,
}: ListboxSelectProps<T>) {
  return (
    <Listbox name={name} defaultValue={defaultValue}>
      <div className="relative">
        <ListboxButton
          aria-label={ariaLabel}
          className="flex w-full cursor-pointer items-center justify-between gap-3 rounded-md border border-neutral-700 bg-neutral-950 px-3 py-2.5 text-left text-sm text-neutral-100 outline-none transition-colors hover:border-neutral-500 focus:border-neutral-500 focus:ring-1 focus:ring-neutral-400"
        >
          {({value}) => (
            <>
              <span>
                {options.find((option) => option.value === value)?.label ??
                  "Bitte auswählen"}
              </span>
              <ChevronDown size={16} className="shrink-0 text-neutral-400" />
            </>
          )}
        </ListboxButton>

        <ListboxOptions
          anchor="bottom"
          className="z-50 mt-1 max-h-60 w-(--button-width) overflow-auto rounded-md border border-neutral-700 bg-neutral-900 p-1 shadow-lg focus:outline-none"
        >
          {options.map((option) => (
            <ListboxOption
              key={option.value}
              value={option.value}
              className="group flex cursor-pointer items-center justify-between gap-3 rounded px-3 py-2 text-sm text-neutral-300 data-focus:bg-neutral-800 data-focus:text-neutral-100"
            >
              <span>{option.label}</span>
              <Check
                size={16}
                className="invisible text-neutral-100 group-data-selected:visible"
              />
            </ListboxOption>
          ))}
        </ListboxOptions>
      </div>
    </Listbox>
  );
}
