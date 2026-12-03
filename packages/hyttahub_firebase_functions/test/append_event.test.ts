import {
  ALREADY_EXISTS,
  APPEND_EVENT_ATTEMPTS,
  appendEventAtLatest,
} from "../src/shared/append_event";

jest.mock("firebase-functions/logger", () => ({
  warn: jest.fn(),
  error: jest.fn(),
  info: jest.fn(),
}));

type Doc = { p: string; v: number };

/**
 * Just enough of a Firestore CollectionReference: orderBy("v", "desc")
 * .limit(1).get(), and doc(id).create() failing with ALREADY_EXISTS on an
 * existing id. [beforeCreate] runs before each create, to let a test land a
 * client write in the gap.
 */
function fakeCollection(
  initial: Doc[],
  beforeCreate?: (id: string, attempt: number) => void,
) {
  const docs = new Map<string, Doc>(initial.map((d) => [String(d.v), d]));
  let creates = 0;
  const ref = {
    orderBy: () => ({
      limit: () => ({
        get: async () => {
          const sorted = [...docs.values()].sort((a, b) => b.v - a.v);
          return {
            empty: sorted.length === 0,
            docs: sorted.slice(0, 1).map((d) => ({ data: () => d })),
          };
        },
      }),
    }),
    doc: (id: string) => ({
      create: async (data: Doc) => {
        creates++;
        beforeCreate?.(id, creates);
        if (docs.has(id)) {
          throw Object.assign(new Error("exists"), { code: ALREADY_EXISTS });
        }
        docs.set(id, { p: data.p, v: data.v });
      },
    }),
  };
  return { ref: ref as never, docs, creates: () => creates };
}

const encode = (version: number) => `leave@${version}`;

describe("appendEventAtLatest", () => {
  test("writes at latest + 1", async () => {
    const c = fakeCollection([{ p: "a", v: 1 }, { p: "b", v: 2 }]);
    expect(await appendEventAtLatest(c.ref, "test", encode)).toBe(3);
    expect(c.docs.get("3")).toEqual({ p: "leave@3", v: 3 });
  });

  test("a client write that wins the version is kept; the event moves up", async () => {
    const c = fakeCollection([{ p: "a", v: 1 }, { p: "b", v: 2 }], (id, n) => {
      if (n === 1) c.docs.set(id, { p: "client-move", v: Number(id) });
    });
    expect(await appendEventAtLatest(c.ref, "test", encode)).toBe(4);
    expect(c.docs.get("3")).toEqual({ p: "client-move", v: 3 });
    // The payload carries its retried version.
    expect(c.docs.get("4")).toEqual({ p: "leave@4", v: 4 });
  });

  test("an empty collection is left alone", async () => {
    const c = fakeCollection([]);
    expect(await appendEventAtLatest(c.ref, "test", encode)).toBeNull();
    expect(c.creates()).toBe(0);
  });

  test("gives up after the attempt limit", async () => {
    const c = fakeCollection([{ p: "a", v: 1 }], (id) => {
      c.docs.set(id, { p: "client-move", v: Number(id) });
    });
    expect(await appendEventAtLatest(c.ref, "test", encode)).toBeNull();
    expect(c.creates()).toBe(APPEND_EVENT_ATTEMPTS);
  });

  test("other errors are not swallowed", async () => {
    const c = fakeCollection([{ p: "a", v: 1 }], () => {
      throw Object.assign(new Error("denied"), { code: 7 });
    });
    await expect(appendEventAtLatest(c.ref, "test", encode)).rejects.toThrow(
      "denied",
    );
  });
});
