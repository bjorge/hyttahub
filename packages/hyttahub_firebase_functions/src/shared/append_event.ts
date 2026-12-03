import * as logger from "firebase-functions/logger";
import { FieldValue } from "firebase-admin/firestore";
import { docPayload, docTimeStamp, docVersion } from "./collection_paths";

/** gRPC status code Firestore uses when create() finds the document. */
export const ALREADY_EXISTS = 6;
export const APPEND_EVENT_ATTEMPTS = 5;

/**
 * Appends an event at the collection's latest version + 1.
 *
 * Clients write to the same collections concurrently, so the version read
 * here may be taken by the time we write. create() (not set(), which would
 * silently overwrite a client's event: the Admin SDK bypasses the security
 * rules) fails with ALREADY_EXISTS; re-read and retry rather than dropping or
 * clobbering an event. Does nothing on an empty collection, as before.
 *
 * @return the version written, or null if none was.
 */
export async function appendEventAtLatest(
  ref: Pick<FirebaseFirestore.CollectionReference, "orderBy" | "doc">,
  label: string,
  encode: (version: number) => string,
): Promise<number | null> {
  for (let attempt = 1; attempt <= APPEND_EVENT_ATTEMPTS; attempt++) {
    const last = await ref.orderBy(docVersion, "desc").limit(1).get();
    let version = 1;
    if (!last.empty) {
      const lastVersion = last.docs[0].data()[docVersion];
      if (lastVersion && typeof lastVersion === "number") {
        version = lastVersion + 1;
      }
    }
    if (version <= 1) return null;

    try {
      await ref.doc(String(version)).create({
        [docPayload]: encode(version),
        [docVersion]: version,
        [docTimeStamp]: FieldValue.serverTimestamp(),
      });
      return version;
    } catch (error: unknown) {
      if ((error as { code?: number })?.code !== ALREADY_EXISTS) throw error;
      logger.warn(
        `${label} at version ${version} was taken (attempt ${attempt}/${APPEND_EVENT_ATTEMPTS}); retrying.`
      );
    }
  }
  logger.error(`Giving up on ${label} after ${APPEND_EVENT_ATTEMPTS} attempts.`);
  return null;
}
