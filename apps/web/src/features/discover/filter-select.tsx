"use client";

import { useId, useState } from "react";

import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

/** Radix does not allow an empty item value, so "any" stands for "no filter" inside the list. */
const ANY = "__any";

/**
 * A search filter in a plain GET form: the Select picks, and a hidden input carries the value so
 * the form submits exactly as a native <select> would (an empty value for "any").
 */
export function FilterSelect({
  name,
  label,
  defaultValue,
  options,
  anyLabel,
}: {
  name: string;
  label: string;
  defaultValue: string;
  options: readonly { value: string; label: string }[];
  /** The "no filter" choice. Leave it out when the field always has a value. */
  anyLabel?: string;
}) {
  const id = useId();
  const [value, setValue] = useState(defaultValue || (anyLabel ? ANY : (options[0]?.value ?? "")));
  return (
    <div className="flex min-w-0 flex-col gap-1">
      <Label htmlFor={id} className="text-sm">
        {label}
      </Label>
      <input type="hidden" name={name} value={value === ANY ? "" : value} />
      <Select value={value} onValueChange={setValue}>
        <SelectTrigger id={id}>
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {anyLabel ? <SelectItem value={ANY}>{anyLabel}</SelectItem> : null}
          {options.map((o) => (
            <SelectItem key={o.value} value={o.value}>
              {o.label}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );
}
