"use client";

import { type Schemas, unwrap } from "@crispai/api-client";
import Link from "next/link";
import { useEffect, useState } from "react";
import { useFormatter, useNow, useTranslations } from "next-intl";

import { useConfirm } from "@/components/confirm";
import { EmptyState } from "@/components/empty-state";
import { browserApi } from "@/lib/api/browser";

import { ReportButton } from "./report-dialog";
import { Reactions } from "./reactions";
import { useSignIn } from "./use-sign-in";
import { PinIcon } from "@/components/icons";
import { UserAvatar } from "@/components/user-avatar";
import { Textarea } from "@/components/ui/textarea";
import { Button } from "@/components/ui/button";
import { badgeOf, VerifiedBadge } from "@/features/verification/verified-badge";

type Comment = Schemas["CommentOut"];

export function Comments({
  recipeId,
  count,
  signedIn,
  isAuthor,
}: {
  recipeId: string;
  count: number;
  signedIn: boolean;
  isAuthor: boolean;
}) {
  const t = useTranslations("comments");
  const [items, setItems] = useState<Comment[] | null>(null);
  const [cursor, setCursor] = useState<string | null>(null);
  const [total, setTotal] = useState(count);

  useEffect(() => {
    let alive = true;
    browserApi
      .GET("/v1/recipes/{recipe_id}/comments", { params: { path: { recipe_id: recipeId } } })
      .then(unwrap)
      .then((page) => {
        if (!alive) return;
        setItems(page.items);
        setCursor(page.next_cursor);
      })
      .catch(() => alive && setItems([]));
    return () => {
      alive = false;
    };
  }, [recipeId]);

  async function more() {
    if (!cursor) return;
    const page = unwrap(
      await browserApi.GET("/v1/recipes/{recipe_id}/comments", {
        params: { path: { recipe_id: recipeId }, query: { cursor } },
      }),
    );
    setItems((prev) => [...(prev ?? []), ...page.items]);
    setCursor(page.next_cursor);
  }

  function added(comment: Comment) {
    setTotal((n) => n + 1);
    setItems((prev) => {
      const list = prev ?? [];
      if (!comment.parent_id) return [...list, comment];
      return list.map((c) =>
        c.id === comment.parent_id ? { ...c, replies: [...(c.replies ?? []), comment] } : c,
      );
    });
  }

  function changed(comment: Comment) {
    setItems((prev) =>
      (prev ?? []).map((c) => {
        if (comment.is_pinned && c.id !== comment.id && !comment.parent_id)
          c = { ...c, is_pinned: false };
        if (c.id === comment.id) return { ...comment, replies: c.replies ?? [] };
        return { ...c, replies: (c.replies ?? []).map((r) => (r.id === comment.id ? comment : r)) };
      }),
    );
  }

  function removed(comment: Comment) {
    setTotal((n) => Math.max(n - 1 - (comment.replies?.length ?? 0), 0));
    setItems((prev) =>
      (prev ?? [])
        .filter((c) => c.id !== comment.id)
        .map((c) => ({ ...c, replies: (c.replies ?? []).filter((r) => r.id !== comment.id) })),
    );
  }

  return (
    <section aria-labelledby="comments-title" className="flex flex-col gap-4" dir="rtl" lang="he">
      <h2 id="comments-title" className="text-2xl font-medium">
        {t("title")} <span className="text-base font-normal text-ink-muted">({total})</span>
      </h2>
      {signedIn ? <CommentForm recipeId={recipeId} onDone={added} /> : <SignInPrompt />}
      {items === null ? (
        <p aria-busy="true" className="text-ink-muted">
          …
        </p>
      ) : items.length === 0 ? (
        <EmptyState compact art="comments" title={t("emptyTitle")} body={t("emptyBody")} />
      ) : (
        <ol className="flex flex-col gap-4">
          {items.map((c) => (
            <li key={c.id}>
              <CommentItem
                comment={c}
                recipeId={recipeId}
                signedIn={signedIn}
                isAuthor={isAuthor}
                onAdded={added}
                onChanged={changed}
                onRemoved={removed}
              />
            </li>
          ))}
        </ol>
      )}
      {cursor && (
        <Button type="button" onClick={more} variant="outline" size="sm" className="self-start">
          {t("loadMore")}
        </Button>
      )}
    </section>
  );
}

function SignInPrompt() {
  const t = useTranslations("comments");
  const signIn = useSignIn();
  return (
    <Button type="button" onClick={signIn} variant="outline" size="sm" className="self-start">
      {t("signIn")}
    </Button>
  );
}

function CommentForm({
  recipeId,
  parentId,
  onDone,
  onCancel,
}: {
  recipeId: string;
  parentId?: string;
  onDone: (c: Comment) => void;
  onCancel?: () => void;
}) {
  const t = useTranslations("comments");
  const ts = useTranslations("social");
  const [body, setBody] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    const text = body.trim();
    if (!text) return;
    setBusy(true);
    setError(null);
    try {
      const comment = unwrap(
        await browserApi.POST("/v1/recipes/{recipe_id}/comments", {
          params: { path: { recipe_id: recipeId } },
          body: { body: text, ...(parentId ? { parent_id: parentId } : {}) },
        }),
      );
      setBody("");
      onDone(comment);
    } catch (e) {
      setError(e instanceof Error && e.message ? e.message : ts("error"));
    } finally {
      setBusy(false);
    }
  }

  return (
    <form onSubmit={submit} className="flex flex-col gap-2">
      <label className="sr-only" htmlFor={`comment-${parentId ?? "new"}`}>
        {parentId ? t("replyPlaceholder") : t("placeholder")}
      </label>
      <Textarea
        id={`comment-${parentId ?? "new"}`}
        value={body}
        onChange={(e) => setBody(e.target.value)}
        maxLength={2000}
        rows={parentId ? 2 : 3}
        dir="auto"
        placeholder={parentId ? t("replyPlaceholder") : t("placeholder")}
        className="p-3 text-base"
      />
      {error && (
        <p role="alert" className="text-sm text-danger">
          {error}
        </p>
      )}
      <div className="flex gap-2">
        <Button type="submit" disabled={busy || !body.trim()}>
          {t("submit")}
        </Button>
        {onCancel && (
          <Button type="button" onClick={onCancel} variant="ghost" size="sm">
            {t("cancel")}
          </Button>
        )}
      </div>
    </form>
  );
}

function CommentItem({
  comment,
  recipeId,
  signedIn,
  isAuthor,
  onAdded,
  onChanged,
  onRemoved,
}: {
  comment: Comment;
  recipeId: string;
  signedIn: boolean;
  isAuthor: boolean;
  onAdded: (c: Comment) => void;
  onChanged: (c: Comment) => void;
  onRemoved: (c: Comment) => void;
}) {
  const t = useTranslations("comments");
  const tu = useTranslations("ui");
  const confirm = useConfirm();
  const format = useFormatter();
  const now = useNow({ updateInterval: 60_000 });
  const [replying, setReplying] = useState(false);
  const [editing, setEditing] = useState(false);
  const [draft, setDraft] = useState(comment.body);
  const path = { params: { path: { comment_id: comment.id } } };

  async function save() {
    const updated = unwrap(
      await browserApi.PATCH("/v1/comments/{comment_id}", {
        ...path,
        body: { body: draft.trim() },
      }),
    );
    onChanged(updated);
    setEditing(false);
  }

  async function remove() {
    if (
      !(await confirm({ title: t("deleteConfirm"), confirmLabel: tu("delete"), destructive: true }))
    )
      return;
    unwrap(await browserApi.DELETE("/v1/comments/{comment_id}", path));
    onRemoved(comment);
  }

  async function pin() {
    const updated = unwrap(
      await browserApi.POST("/v1/comments/{comment_id}/pin", {
        ...path,
        body: { pinned: !comment.is_pinned },
      }),
    );
    onChanged(updated);
  }

  return (
    <article className="flex flex-col gap-2 rounded-card border border-line bg-surface p-4">
      <header className="flex flex-wrap items-center gap-2 text-sm">
        <Link
          href={`/@${comment.author.handle}`}
          className="inline-flex items-center gap-2 font-medium hover:text-accent"
        >
          <UserAvatar user={comment.author} face="small" className="size-8" />
          {comment.author.display_name}
          <VerifiedBadge kind={badgeOf(comment.author)} size={16} />
        </Link>
        {comment.is_recipe_author && (
          <span className="rounded-full bg-accent-soft px-2 py-0.5 text-xs font-medium">
            {t("author")}
          </span>
        )}
        {comment.is_pinned && (
          <span className="inline-flex items-center gap-1 rounded-full bg-fresh-soft px-2 py-0.5 text-xs font-medium text-fresh">
            <PinIcon size={14} /> {t("pinned")}
          </span>
        )}
        <time dateTime={comment.created_at} className="text-ink-muted">
          {format.relativeTime(new Date(comment.created_at), now)}
        </time>
        {comment.edited_at && <span className="text-ink-muted">· {t("edited")}</span>}
      </header>
      {editing ? (
        <div className="flex flex-col gap-2">
          <Textarea
            aria-label={t("edit")}
            value={draft}
            onChange={(e) => setDraft(e.target.value)}
            maxLength={2000}
            dir="auto"
            className="p-3 text-base"
          />
          <div className="flex gap-2">
            <Button type="button" onClick={save} size="sm">
              {t("save")}
            </Button>
            <Button type="button" onClick={() => setEditing(false)} variant="ghost" size="sm">
              {t("cancel")}
            </Button>
          </div>
        </div>
      ) : (
        <p className="whitespace-pre-line" dir="auto">
          {comment.body}
        </p>
      )}
      <Reactions
        targetType="comment"
        targetId={comment.id}
        initial={comment.reactions}
        signedIn={signedIn}
        className="-mx-1"
      />
      <div className="flex flex-wrap gap-1">
        {signedIn && !comment.parent_id && (
          <Button type="button" onClick={() => setReplying((v) => !v)} variant="ghost" size="sm">
            {t("reply")}
          </Button>
        )}
        {comment.can_edit && !editing && (
          <Button type="button" onClick={() => setEditing(true)} variant="ghost" size="sm">
            {t("edit")}
          </Button>
        )}
        {isAuthor && !comment.parent_id && (
          <Button type="button" onClick={pin} variant="ghost" size="sm">
            {comment.is_pinned ? t("unpin") : t("pin")}
          </Button>
        )}
        {comment.can_delete && (
          <Button type="button" onClick={remove} variant="ghost" size="sm" className="text-danger">
            {t("delete")}
          </Button>
        )}
        {!comment.can_edit && !comment.can_delete && (
          <ReportButton targetType="comment" targetId={comment.id} signedIn={signedIn} />
        )}
      </div>
      {replying && (
        <CommentForm
          recipeId={recipeId}
          parentId={comment.id}
          onDone={(c) => {
            onAdded(c);
            setReplying(false);
          }}
          onCancel={() => setReplying(false)}
        />
      )}
      {(comment.replies?.length ?? 0) > 0 && (
        <ol className="ms-4 flex flex-col gap-3 border-s-2 border-line ps-4">
          {comment.replies?.map((r) => (
            <li key={r.id}>
              <CommentItem
                comment={r}
                recipeId={recipeId}
                signedIn={signedIn}
                isAuthor={isAuthor}
                onAdded={onAdded}
                onChanged={onChanged}
                onRemoved={onRemoved}
              />
            </li>
          ))}
        </ol>
      )}
    </article>
  );
}
