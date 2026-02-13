const canUseLocalStorage = (): boolean =>
  typeof window !== 'undefined' && typeof localStorage !== 'undefined';

const normalizeLegacyKeys = (primaryKey: string, legacyKeys: string[]): string[] => {
  const seen = new Set<string>();
  const normalized: string[] = [];
  for (const key of legacyKeys) {
    if (!key || key === primaryKey || seen.has(key)) continue;
    seen.add(key);
    normalized.push(key);
  }
  return normalized;
};

export const getLocalStorageItemWithLegacy = (
  primaryKey: string,
  legacyKeys: string[] = []
): string | null => {
  if (!canUseLocalStorage()) return null;

  try {
    const existing = localStorage.getItem(primaryKey);
    if (existing !== null) {
      return existing;
    }

    const keys = normalizeLegacyKeys(primaryKey, legacyKeys);
    for (const legacyKey of keys) {
      const legacyValue = localStorage.getItem(legacyKey);
      if (legacyValue === null) continue;

      localStorage.setItem(primaryKey, legacyValue);
      for (const key of keys) {
        localStorage.removeItem(key);
      }
      return legacyValue;
    }
  } catch {
    return null;
  }

  return null;
};

export const migrateLegacyLocalStorageKey = (
  primaryKey: string,
  legacyKeys: string[] = []
): void => {
  void getLocalStorageItemWithLegacy(primaryKey, legacyKeys);
};

